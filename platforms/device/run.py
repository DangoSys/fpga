"""Use the project's bbdev MCP server and wait for each trace to finish."""

import argparse
import asyncio
import json
import os
import sys
from pathlib import Path

from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client


async def call(session, tool, **kwargs):
    result = await session.call_tool(tool, kwargs)
    message = result.content[0].text
    if result.isError:
        raise RuntimeError(message)
    return json.loads(message)


async def run_task(session, device, action):
    if action == "generate":
        config = f"{device}/devices/{device}/configs/{device.title()}DefaultConfig.toml"
        result = await call(
            session, "bbdev_verilator_verilog", device=device, config=config
        )
    else:
        result = await call(session, "bbdev_fpga_check", device=device, action=action)
    if "trace_id" not in result:
        raise RuntimeError(result)
    trace = result["trace_id"]
    print(device, action, trace, flush=True)
    while result.get("processing"):
        await asyncio.sleep(10)
        result = await call(session, "bbdev_task_status", trace_id=trace)
    print(json.dumps(result, ensure_ascii=False), flush=True)
    if not result.get("success") or result.get("returncode") != 0:
        raise RuntimeError("see bbdev/server.log")


async def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("device", choices=("pebble", "toy"))
    parser.add_argument("actions", nargs="+", choices=("generate", "check", "rtl", "synth"))
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    if not (root / ".fpga" / "check.sh").is_file():
        parser.error("run the copy installed by prepare.sh")
    os.chdir(root)
    params = StdioServerParameters(
        command=sys.executable, args=["-u", "bbdev/mcp/__main__.py"], env=dict(os.environ)
    )
    async with stdio_client(params) as (reader, writer):
        async with ClientSession(reader, writer) as session:
            await session.initialize()
            for action in args.actions:
                await asyncio.wait_for(run_task(session, args.device, action), 3600)


if __name__ == "__main__":
    asyncio.run(main())
