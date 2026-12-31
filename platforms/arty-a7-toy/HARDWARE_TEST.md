# Run the board regression from this repository

Target **Digilent Arty A7-100T / XC7A100T-CSG324-1**. The runner downloads the approximately 9.7 MB ROB/PR10 UART preview pinned in `HARDWARE_RELEASE.json`, verifies the ZIP, manifest, bitstream and software, then invokes the original `host/check_linux_gemmini.py` and programming Tcl. No rebuild, submodule checkout or server login is required. Implementation and RTL checks passed. A teammate [reported hardware success](evidence/2026-10-13/team-return/README.md). Raw board logs are pending. See [history](../../history/README.md) for earlier versions.

## First-time setup

Use Windows, 64-bit Python 3.10+, Vivado Hardware Manager and Digilent/FTDI drivers. Downloading and programming do not require Artix-7 synthesis support. Start in the repository root.

```powershell
cd platforms/arty-a7-toy
python -m pip install -r host/requirements-hardware.txt
```

Connect **PROG/UART USB**, set **SW0=0** and close other serial clients. In Device Manager, find the FT2232 **UART B** USB Serial Port and replace `COM5` below. The driver must supply `C:\Windows\System32\ftd2xx.dll`. The default is 1,000,000 baud, 8N1. DDR uses official Rev E settings. The physical PCB revision remains unconfirmed. This procedure targets only the listed board.

## Load and verify

```powershell
.\run_hardware.ps1 -Port COM5 -Vivado 'D:\Xilinx\2025.1\Vivado\bin\vivado.bat'
```

If Python is outside PATH, add `-Python 'D:\python\python.exe'`. You can invoke the script by absolute path from any directory. Quote paths containing spaces. The runner checks the driver, port and Vivado path, configures the FPGA, loads approximately 25.8 MB into DDR, reads it all back, boots Linux and runs 15 programs. Coverage includes five Linux system checks, 13 original Gemmini tests and 16 OS/WS matrix comparisons. DDR transfer and readback take several minutes with progress output. The overall timeout is one hour.

Require `PASS_LINUX_AND_GEMMINI_HARDWARE`, all 15 exit codes equal to zero, the expected readback length and matching bitstream and image digests. Failures and timeouts return nonzero. The runner rejects stale results and distinguishes preparation from board success.

## Prepare without a board or use a local ZIP

To prepare files without connecting hardware, run the following command.

```powershell
.\run_hardware.ps1 -PrepareOnly
```

Preparation returns `PREPARED_NOT_HARDWARE_TESTED` without accessing the serial port or invoking Vivado. If automatic download fails, get `arty-a7-rob-pr10-uart.zip` from the [pinned release](https://github.com/DangoSys/fpga/releases/tag/arty-a7-rob-pr10-2026-10-13). Leave it compressed and run the command below.

```powershell
.\run_hardware.ps1 -PrepareOnly -BundleZip 'D:\Downloads\arty-a7-rob-pr10-uart.zip'
# With a board, supply the same ZIP or use the earlier command to reuse the verified cache.
```

The runner rechecks `build/hardware-release/<tag>/` on every use and stops on a digest mismatch. Leave cached sources, manifests and images untouched. Update the pinned release and revalidate when switching versions.

## Share the run logs

Each `build/hardware-entry/<timestamp-id>/RUN.json` records the release, digests, status and path to the verifier's `RESULT.json`. Programming logs, Linux UART output and program exit codes live in `build/hardware-release/<tag>/bundle/build/hardware-gemmini-<date-id>/`. Share this run directory and its entry record. Earlier logs remain intact.

The procedure changes FPGA SRAM and DDR temporarily. **It leaves Flash untouched.** Rerun after power loss. The Flash cold-boot procedure uses separate artifacts. See the [full report](evidence/2026-10-13/rob-pr10-full/REPORT.md) for coverage and MMIO exception limits.
