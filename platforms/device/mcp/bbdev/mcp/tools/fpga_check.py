from common import fmt, submit


def register(mcp):
    @mcp.tool()
    def bbdev_fpga_check(device: str, action: str = "check") -> str:
        """Check generated FPGA RTL, or run Vivado for the configured part."""
        return fmt(submit("/fpga/check", {"device": device, "action": action}))
