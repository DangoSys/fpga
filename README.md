# FPGA

This repository adapts [Buckyball](https://github.com/DangoSys/buckyball) to FPGAs. Start new designs with [Device FPGA](platforms/device/README.md), which tracks upstream commit
[`c4f9dbf`](https://github.com/DangoSys/buckyball/tree/c4f9dbf188e685b4fdb0be697625f57d3d1a01b9).
To run on hardware now, use the published Arty A7-100T bundle. Each platform has its own RTL, software and validation results.

## Choose a platform

| Target | Workflow | Guide and status |
|---|---|---|
| Toy or Pebble | Generate `FpgaTop` from the upstream defaults and connect AXI4 and console peripherals | [Generation, checks and synthesis](platforms/device/README.md). No board bitstream yet. |
| A7 Toy/Linux over UART | Temporarily configure via JTAG, load via UART and run the Linux/Gemmini regression | [Platform](platforms/arty-a7-toy/README.md) · [Run on hardware](platforms/arty-a7-toy/HARDWARE_TEST.md) |
| A7 Flash recovery | Boot after power loss with the matching Flash bundle | [Versions and procedure](platforms/arty-a7-toy/FLASH_BOOT.md). The current UART bitstream is incompatible. |
| Kintex-7 `xc7k160tffg676-2` | Evaluate the new RTL on this part | [K7 synthesis](platforms/xc7k160t/README.md). Fit remains unverified. |

## Run the published A7 design

On Windows, open PowerShell in `platforms/arty-a7-toy` and substitute your serial port and Vivado path.

```powershell
python -m pip install -r host/requirements-hardware.txt
.\run_hardware.ps1 -Port COM5 -Vivado 'D:\Xilinx\2025.1\Vivado\bin\vivado.bat'
```

The script fetches the pinned bundle and runs its verifier. No hardware or Linux rebuild or server login is required. Use `-PrepareOnly` without a board. To rebuild the A7 design, extract `1f3d545` as specified in `UPSTREAM_MANIFEST.json`. Leave the new submodule in place. [PR #10](https://github.com/DangoSys/fpga/pull/10) covers hardware and interface integration. The directory changes were separate.

## Project history

The [archive](history/README.md) covers three stages, from the early A7 prototype to the full Toy/Linux UART and Flash systems and then ROB optimization and PR #10 fixes. Current sources, commands and evidence live under each platform. Compare results only for the matching boot path, bitstream and software revision.
