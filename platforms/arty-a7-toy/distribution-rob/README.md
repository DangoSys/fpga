# Arty A7-100T ROB and PR #10 bundle

This UART/JTAG engineering preview targets **XC7A100T-CSG324-1** with a 25 MHz CPU and 1 Mbps UART. It retains RV64, Sv39, FP16/32/64 and 8×8 Gemmini, enables ROB operand BRAM and fixes AXI write error responses. MIG uses official E.0 settings. The PCB revision is unknown.

The bitstream passed synthesis, placement, routing, timing, DRC/CDC and RTL regression. Software uses the previously verified standard Linux/Gemmini image. **No board was connected during this run. Hardware and cold boot were unverified at release.** See `VALIDATION_RESULT.json` and `MANIFEST.json` for measurements, coverage, commits and digests.

Illegal MMIO produced a full SLVERR at the CPU AXI input. The nonblocking cache raised no synchronous access fault in this case. Physical bus-error handling remains limited. Linux virtual memory page protection uses a separate path. Full models, extended DDR stress and environmental stability remain outside scope.

## Load and test on Windows

Install Python, run `pip install pyserial==3.5` and install Vivado Hardware Manager and Digilent/FTDI drivers. Connect PROG/UART USB, set SW0=0 and select USB UART channel B.

```powershell
.\run_uart.ps1 -Port COM5 -Vivado 'D:\Xilinx\2025.1\Vivado\bin\vivado.bat'
```

Replace the port and Vivado path. The runner verifies the bundle, temporarily programs via JTAG, reads back DDR in full, boots Linux and runs 15 programs covering five Linux checks, 13 Gemmini tests and 16 matrix comparisons. Progress and logs go to `build/`. Transfers take several minutes and tests have timeouts. After startup use the same serial port at 1,000,000 baud, 8N1 for Linux.

## Program only the bitstream or use Linux

```bash
python3 verify_bundle.py
vivado -mode batch -source board/program_arty.tcl -tclargs toy_a7_uart.bit
python3 host/load.py --port /dev/ttyUSB1 fw_payload.bin
```

On Windows use `vivado.bat`. A `.bit` file configures the FPGA logic. Load `fw_payload.bin` into DDR to boot Linux. Flash stays intact. Power loss clears the SRAM configuration and DDR software. Repeat the procedure on power-up. Keep the MCS from the separate Flash release paired with its own artifacts.

## Rebuild the bitstream

The bundle includes generated Chisel RTL, board sources, XDC, official MIG inputs and the Tcl used for this build. Use Vivado 2024.1 with Artix-7 support.

```bash
timeout --signal=TERM --kill-after=15s 3600s vivado -mode batch \
  -source board/build_board.tcl -tclargs build/rebuild
```

Check timing and DRC again and compute a new bitstream digest. For Chisel changes regenerate via `scripts/elaborate_rob_candidate.sh` in the sources bundle. The default build uses register-based ROB storage. The sources bundle includes full validation and software dependencies. See `LICENSE` and `notices/`.
