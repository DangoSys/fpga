from motia import FlowContext, queue
from utils.event_common import check_result, get_origin_trace_id
from utils.path import get_buckyball_path
from utils.stream_run import stream_run_logger_async

config = {
    "name": "fpga-check",
    "description": "Check generated FPGA RTL",
    "flows": ["fpga"],
    "triggers": [queue("fpga.check")],
    "enqueues": [],
}


async def handler(input_data: dict, ctx: FlowContext) -> None:
    tid = get_origin_trace_id(input_data, ctx)
    device, action = input_data.get("device"), input_data.get("action")
    code = 1
    try:
        if device not in ("toy", "pebble") or action not in ("check", "rtl", "synth"):
            raise ValueError("invalid device or action")
        result = await stream_run_logger_async(
            cmd=f"timeout -k 15 3600 bash .fpga/check.sh {device} {action}",
            cwd=get_buckyball_path(),
            logger=ctx.logger,
            stdout_prefix="fpga",
            stderr_prefix="fpga",
        )
        code = result.returncode
    except Exception as error:
        ctx.logger.error(str(error))
    await check_result(
        ctx, code, continue_run=False,
        extra_fields={"task": "fpga", "device": device, "action": action},
        trace_id=tid,
    )
