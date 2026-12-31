# Arty A7-100T Toy/Linux platform

The current **UART build with BRAM-backed ROB operands and PR #10 fixes** targets `xc7a100tcsg324-1`. Release `arty-a7-rob-pr10-2026-10-13` belongs to [stage 03](../../history/03-rob-pr10/README.md). The early A7 prototype without Linux and previous Toy builds are in [history](../../history/README.md).

## Run on hardware

On Windows, install 64-bit Python 3.10+, Vivado Hardware Manager and the FTDI driver. Run these commands here.

```powershell
python -m pip install -r host/requirements-hardware.txt
.\run_hardware.ps1 -Port COM5 -Vivado 'D:\Xilinx\2025.1\Vivado\bin\vivado.bat'
```

Substitute your actual port and path. Connect PROG/UART USB and set SW0=0. The runner verifies the pinned release, configures the FPGA temporarily, reads back the full DDR image, boots Linux and runs 15 programs within one hour. Use `-PrepareOnly` without a board. The [hardware guide](HARDWARE_TEST.md) covers setup, local ZIPs and logs.

## Boot options

| Path | Artifacts | Validation |
|---|---|---|
| Current UART | ROB/PR10 bitstream and standard Linux/Gemmini image. [Downloads](ROB_PR10_DOWNLOADS.md) | Implementation and RTL passed. A teammate reported board success. Raw logs are pending. |
| Legacy Flash recovery | Stage 02 Flash bitstream, MCS and original image. [Procedure](FLASH_BOOT.md) | Programming and power cycling passed for that build only. |

Match the Boot ROM, bitstream and image. UART leaves Flash untouched and cannot replace the old MCS. The release retains `physical_hardware_tested=false` as recorded at publication. The [team report](evidence/2026-10-13/team-return/README.md) is separate.

## System and source layout

- RV64 CPU, M/S/U modes, PMP, Sv39, 8 KiB instruction and data caches, shared FP16/32/64 FMA.
- 8×8 Gemmini OS/WS, 64 PE DSPs, 64 KiB SRAM and 23 opcodes.
- 256 MiB DDR3L. CPU 25 MHz, MIG UI 83.33 MHz, CLINT 500 kHz, UART 1 Mbps.
- Official Rev E MIG settings. The physical PCB revision is unknown. Other Balls, L2, BTB and debug are excluded.

`src/` and `patches/` define the Chisel configuration and overlays. `rtl/` adapts memories. `board/` contains DDR, clock, pins and Tcl. `boot/` retains Flash support. `software/`, `host/` and `tests/` cover images, host tools and validation. `evidence/` holds current results. `scripts/history_paths.py` resolves earlier records by stage.

## Rebuild and develop

Use Linux/Nix, JDK 17, sbt, Scala 2.13.16, Chisel 6.7.0, firtool 1.62.1, an RV64 toolchain, Verilator/Icarus and Vivado 2024.1 with Artix-7 support. To generate the BRAM candidate, run these commands.

```bash
bash scripts/elaborate_rob_candidate.sh --repository ../../thirdparty/buckyball
bash scripts/build_test_programs.sh
timeout --signal=TERM --kill-after=15s 3600s python3 scripts/run_board_regression.py
python3 scripts/start_rob_board_build.py
```

Omit `--repository` to fetch pinned inputs. The standard `elaborate.sh` and `start_board_build.py` use the register ROB and Flash baseline. Only the candidate commands explicitly enable BRAM. Accept a fresh `RUN.json` only with `COMPLETED`, exit code 0, a bitstream and passing implementation checks. Recompute digests and revalidate after rebuilding. See [Linux/Gemmini](software/GEMMINI_LINUX.md), [ROB](ROB_RAM.md), [coverage](VALIDATION.md) and [interface notes](REVIEW_FIXES.md).
