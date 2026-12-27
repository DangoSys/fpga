from motia import ApiRequest, ApiResponse, FlowContext, api

config = {
    "name": "fpga-check-api",
    "description": "Check generated FPGA RTL",
    "flows": ["fpga"],
    "triggers": [api("POST", "/fpga/check")],
    "enqueues": ["fpga.check"],
}


async def handler(request: ApiRequest, ctx: FlowContext) -> ApiResponse:
    body = request.body or {}
    device = body.get("device")
    action = body.get("action")
    if device not in ("toy", "pebble") or action not in ("check", "rtl", "synth"):
        return ApiResponse(status=400, body={"error": "invalid device or action"})
    await ctx.enqueue({
        "topic": "fpga.check",
        "data": {"device": device, "action": action, "_trace_id": ctx.trace_id},
    })
    return ApiResponse(status=202, body={"trace_id": ctx.trace_id})
