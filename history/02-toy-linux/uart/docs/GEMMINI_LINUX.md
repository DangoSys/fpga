# Reproduce Linux hardware validation on 8×8 Gemmini

The standard image workflow cross-compiles Linux workloads, installs executables under `/root` in rootfs and creates `fw_payload.bin`. Use the existing board loader. Neither a separate ELF transfer protocol nor an SD card is required.

The [2026-10-12 archive](../linux-gemmini/2026-10-12/README.md) contains a source index, compiler inputs, Tcl, two full regressions, DDR and Linux boot excerpts, timing and digests. Replace local paths and serial port numbers throughout.

## Coverage

- The original 13 Gemmini tests change only `DIM=16` to `8`. The ISA, comparison logic and original reference sources stay intact.
- `gemmini_linux_check-linux` alternates OS and WS for two rounds on 8×8×8, 16×16×16, M13/N11/K17 tails and M8/N24/K8. All 16 cases compare every element to an independent CPU reference.
- Software splits larger matrices into 8×8 tiles and zero-pads tails. The CPU accumulates across K tiles. This leaves hardware CISC cross-K accumulation unverified.
- Accelerator times include tiling, transfer, configuration, synchronization and CPU accumulation. Small matrices may run slower. Host simulation time cannot measure FPGA performance.
- The original `bb_dma_touch_mvout` writes output buffers before DMA to handle Linux zero pages and COW. Each new test sets a 60-second alarm. Enforce a separate host timeout.

## Prepare and build

`prepare_gemmini_linux.py` verifies reference digests and 8×8, 64-bit bank settings and generates parameters, 23 instruction definitions and CMake inputs. It prepares sources only. Agents must use `bbdev_*` MCP and poll task status. If unavailable, restore access or obtain explicit authorization for a direct build in that run.

### Manual build in isolated Linux/Nix

Install Python 3.12+, CMake 3.22+, Make, curl, flex, bison, bc, OpenSSL development libraries and an RV64 Linux GNU toolchain with static libc/libm. This run used GCC 15.3.0, Binutils 2.46, `rv64gc/lp64d` and `-O2 -static`. Set `RV64_LINUX_SDK` to the toolchain root with `riscv64-unknown-linux-gnu-*` in `bin/`. From a clean platform directory, compile, install, build rootfs/Linux and repackage OpenSBI.

```bash
timeout --signal=TERM --kill-after=10s 3600s python3 -u software/build_gemmini_image.py --cache-base "$PWD/build/empty-cache" --sdk "$RV64_LINUX_SDK"
```

An empty cache works. Preparation fetches pinned dependencies. Outputs are `build/board-software/fw_payload.bin` and `build/LINUX_GEMMINI_BUILD.json`. For preparation or separate cross-compilation use the steps below.

```bash
python3 software/prepare_gemmini_linux.py
cmake -S build/linux-gemmini -B build/linux-gemmini-build \
  -DCMAKE_C_COMPILER=riscv64-unknown-linux-gnu-gcc
cmake --build build/linux-gemmini-build -j8
cmake --install build/linux-gemmini-build \
  --prefix "$PWD/build/software/bb-tests/output/workloads"
# Rebuild the Linux Image and fw_payload.bin with these files via the existing bbkernel flow.
```

This historical run had explicit permission to invoke CMake/bbkernel in an isolated server directory while MCP was unavailable. The shared checkout stayed untouched. `scripts/remote_linux_gemmini.py --ssh-helper <private-config>` uses a one-hour timeout without recording credentials. `software/build_gemmini_image.py` reuses pinned dependencies, checks all 15 programs in rootfs and repackages OpenSBI for the validated 500 kHz CLINT. Override `--sdk` and `--cache-base` on other hosts.

Provide `connect(client)` in a private module outside Git. It receives a Paramiko `SSHClient` and connects through an SSH agent, environment variables or interactive credentials. The archived uploader retains the same interface and build and transfer logic. Use the build record from your run. Toolchain and build times may change the image digest.

`host/check_linux_gemmini.py` verifies image and bitstream digests, programs volatile FPGA SRAM and uses the original UART loader. It checks every payload byte before releasing the CPU. Windows uses FTDI D2XX UART B with temporary 2 ms latency restored on close. The UART adapter leaves EEPROM and JTAG A untouched. BusyBox lacks `timeout`, so ash `sleep`, `kill` and `wait` implement a 90-second watchdog. The runner cancels and reaps it on completion. The host waits 120 seconds per command and one hour overall. Each run saves separate raw logs, exit codes and results.

The host used Python 3.10.11, pyserial 3.5, paramiko 5.0.0, Vivado 2025.1 and FTDI D2XX DLL 2.12.36.20. Close other serial clients, replace paths and run from the Windows platform directory.

```powershell
$env:PYTHONUTF8 = '1'
python -m pip install -r host/requirements-gemmini.txt
$bit = 'D:\implementation\toy_a7.bit'
$payload = 'D:\software\fw_payload.bin'
$record = 'D:\software\LINUX_GEMMINI_BUILD.json'
$sha = (Get-FileHash -LiteralPath $bit -Algorithm SHA256).Hash.ToLower()
python host/check_linux_gemmini.py --payload $payload --build-result $record --bitstream $bit --expected-bit-sha256 $sha --vivado 'D:\Xilinx\2025.1\Vivado\bin\vivado.bat' --port COM5
```

This archived runner defaults to UART bitstream `ccc33c51…dffde1`. To rebuild, use Linux Vivado 2024.1 with Artix-7 support. Follow the [platform guide](../../../../platforms/arty-a7-toy/README.md#rebuild-and-develop) using `scripts/elaborate.sh` and `scripts/start_board_build.py` without `--flash`. Poll `RUN.json` for `COMPLETED`, exit 0, `bitstream_generated=true` and passing implementation checks. For a new bitstream supply `--expected-bit-sha256`, save implementation results and repeat hardware qualification. Never supply a Flash bitstream.

Connect PROG/UART USB and close other serial clients. Temporary programming precedes full DDR readback, Linux boot, five system checks, 16 matrix cases and 13 Gemmini tests. Inspect `build/hardware-gemmini-<date>-<id>/`. Check failures and timeouts separately. LEDs, exit code 0 or a successful build alone cannot establish full coverage.

When full readback and Linux boot already succeeded, use `--loaded-run <previous-run-directory>` to resume after correcting a test entry point. The runner verifies prior loading records and executes `sha256sum` for all 15 programs under Linux. Missing or mismatched files stop execution. Reload after reset or power loss.

Independently verify raw serial logs, all 15 exit codes, original success markers and 16 matrix results.

```bash
python scripts/verify_linux_gemmini.py --build-record <LINUX_GEMMINI_BUILD.json> --hardware-result <RESULT.json> --output <PERFORMANCE.json>
```

Use `RESULT.json` from the hardware run. A `CPU/accelerator` ratio below one means the accelerator path took longer. Retain small cases and software overhead. For rebuilt bitstreams supply `--expected-bit-sha256 <verified-digest>`.

To check the watchdog separately, use an idle booted Linux shell without reprogramming.

```powershell
python host/check_watchdog.py --port COM5
```

Check normal exit 0, failure 1 and a one-second timeout on `sleep 5` yielding 137. Verify watcher cleanup. Records go to `build/watchdog-<date>-<id>/`. The archived `sources/` identify the executed version. Later wrappers add dated directories, a bitstream digest option and a portable watchdog entry point without changing historical outcomes.

Build results alone cannot qualify hardware. The first run loaded the new software temporarily and kept Flash available for recovery. Verify Linux/Gemmini before updating persistent images. Full models remain unverified. See the [LeNet source review](../../../../platforms/arty-a7-toy/software/MODEL_COMPATIBILITY.md).
