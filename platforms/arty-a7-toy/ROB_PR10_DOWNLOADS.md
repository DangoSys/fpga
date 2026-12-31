# ROB/PR10 engineering preview downloads

**Digilent Arty A7-100T / XC7A100T-CSG324-1**. This build integrates BRAM-backed ROB operands and PR #10 fixes while keeping the CPU, Sv39, FP16/32/64, 8×8 Gemmini and existing interfaces. Implementation and RTL regression passed without a board attached at release. The [team follow-up](evidence/2026-10-13/team-return/README.md) reports hardware success with raw board logs pending. See the [full report](evidence/2026-10-13/rob-pr10-full/REPORT.md) for utilization, tests and MMIO limits.

The [GitHub preview](https://github.com/DangoSys/fpga/releases/tag/arty-a7-rob-pr10-2026-10-13) contains the files below. The 2026-10-12 UART and Flash assets remain unchanged.

| File | Contents and use |
|---|---|
| [UART bundle](https://github.com/DangoSys/fpga/releases/download/arty-a7-rob-pr10-2026-10-13/arty-a7-rob-pr10-uart.zip) | Bitstream, software, Tcl, board and generated RTL, original Chinese instructions and one-step loading and tests |
| [Sources](https://github.com/DangoSys/fpga/releases/download/arty-a7-rob-pr10-2026-10-13/arty-a7-rob-pr10-sources.zip) | Repository snapshot, generated RTL, original FPU baseline, software dependencies and configuration, licenses and evidence |
| [Bitstream](https://github.com/DangoSys/fpga/releases/download/arty-a7-rob-pr10-2026-10-13/toy_a7_rob_pr10_uart.bit) | Temporary JTAG programming. Load software into DDR separately. |
| [Programming Tcl](https://github.com/DangoSys/fpga/releases/download/arty-a7-rob-pr10-2026-10-13/program_arty.tcl) | Native error handling and DONE/EOS/CRC checks from any directory |
| [Implementation Tcl](https://github.com/DangoSys/fpga/releases/download/arty-a7-rob-pr10-2026-10-13/build_board.tcl) | Rebuild with the bundle’s `board/` and generated RTL. Requires the complete build inputs. |

Bitstream SHA256 is `9f6f684361c049527fda09818cc8aa464f1067b75f3762305a27c5c738295942`. Verify downloads with `SHA256SUMS.txt` and extracted files with `verify_bundle.py`. `RELEASE_MANIFEST.json` distinguishes the published source commit from the validation input commit. Later documentation or tests do not imply a rebuild.

## Run on Windows

From a checkout, use [run_hardware.ps1](HARDWARE_TEST.md) to fetch and verify the pinned release. For a manually extracted bundle, run `run_uart.ps1` with your port and paths.

```powershell
.\run_uart.ps1 -Port COM5 -Vivado 'D:\Xilinx\2025.1\Vivado\bin\vivado.bat'
```

The script uses the bundled bitstream digest, configures via JTAG, reads back all software from DDR and runs Linux/Gemmini tests. Logs go to a fresh `build/` directory. Hardware Manager suffices for programming. Rebuilding requires Artix-7 support. Reload after power loss. This UART bundle cannot replace the matched Flash MCS.
