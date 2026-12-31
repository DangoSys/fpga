# Toy 8×8 implementation on Arty A7-100T

2026-10-11, Vivado 2024.1, `xc7a100tcsg324-1`.

**Placement, routing, timing, CDC checks, bitstream generation and Linux userspace checks in board RTL passed.** Hardware DDR calibration and Linux boot remained untested. The physical PCB revision was unknown. MIG used official Digilent E.0 settings.

## Retained features and board interfaces

The validated Chisel Toy core retains RV64, M/S/U, PMP, Sv39, shared FP16/32/64 FMA, instruction and data caches, 8×8 Gemmini, 64 DSP PEs, 64 KiB accelerator SRAM and 23 opcodes. Core RTL SHA256 remained `4c6aacf64660bbbf14b1114e8d5e4439d6a4e1427aaf1f681c6a4f618f2d2779`. No further core features were removed.

Board integration adds the official 256 MiB DDR3L MIG, Xilinx AXI Clock Converter, a narrow-to-full-width DDR adapter, SCU console, CRC serial loader and readback, clocks, reset and pin constraints. The 100 MHz oscillator supplies the 25 MHz core, 166.67 MHz MIG input and 200 MHz reference. MIG UI runs at 83.33 MHz, CLINT at 500 kHz and UART at 1 Mbps, 8N1.

DDR spans `0x80000000..0x8fffffff`. SCU EXIT is `0x60000000` and TX/RX/STATUS are `0x60020000/04/05`. UART RX has a 256-byte FIFO. OpenSBI uses the actual timer frequency and CPU DTB attributes. The Linux/BusyBox image, virtual memory and FPU remain intact.

## Post-route measurements

| Metric | Post-route | A7-100T capacity |
|---|---:|---:|
| Physical slice LUTs | 54,413 | 63,400 |
| Occupied slices | 15,663 | 15,850 |
| FF | 35,600 | 126,800 |
| BRAM tile | 29 | 135 |
| DSP | 117 | 240 |
| WNS / TNS | +1.276 ns / 0 | |
| WHS / THS | +0.013 ns / 0 | |

There were 8,987 free LUTs (14.18%) and zero failing setup or hold endpoints. Slice use reached 98.82% with only 187 free and 1,256 control sets. Packing limits expansion. The 20,797 LUT6 primitives form a subset of physical slice LUTs, which include smaller functions and RAM. All 95,231 routable nets completed with zero errors. Board min/max timing includes the actual MMCM, MIG and CDC. Core OOC timing alone cannot cover these paths. All ten bus skew constraints passed with 10.844 ns minimum slack.

`AreaOptimized_high`, `resource_sharing on` and `ExploreArea` kept the input RTL intact. The final build uses the full reset fix and excludes two later packing experiments. Equivalent-driver merging saved slices on the old reset netlist. On the corrected synthesis checkpoint it reduced LUTs from 54,413 to 53,976 but increased slices from 15,663 to 15,778 (99.55%). The 15,663-slice build retained more headroom. Low-fanout enable remapping also increased LUTs. The experimental bitstream and measurements remain comparison data only. Direct INFO response generation restored LUTRAM inference for the 256-byte staging RAM. An earlier default strategy used 64,077 LUTs and failed placement. Its logs and checkpoint remain separate.

## CDC, constraints and warnings

No critical CDC issues remained. Synchronizing the button and registering MIG reset in the reference clock domain resolved two CDC-10 findings for combinational logic before synchronizers. No waivers or severity reductions were used. Implementation removed two unused internal MIG reset chains still visible after synthesis. Historical analysis in `evidence/synth-cdc-review` is outside release gating. CDC-15 warnings reflect RAM read enables in the Xilinx AXI asynchronous FIFO. Actual IP regression, cross-domain max delays and bus skew passed. Functional models omit metastability.

Checks found zero unconstrained internal endpoints, missing clocks or combinational loops. Only asynchronous BTN/UART inputs, LED/UART outputs and MIG-managed DDR RESET_N lack synchronous I/O delays, each with a targeted exception. DDR data, address, control and internal CPU paths retain timing checks. DRC reported no errors or critical warnings. Remaining methodology warnings cover DSP pipelining, mixed MIG PLL buffers, MIG reset LUTs, possible D-cache SDQ collisions, missing synchronizer attributes and control sets.

## Functional evidence

| Original binary through board AXI/SCU | Result | Cycles |
|---|---|---:|
| cpu | PASS | 709,434 |
| gemmini | PASS | 251,063 |
| loop | PASS | 684,219 |
| dma | PASS | 1,914,839 |

CPU programs and expected results stayed unchanged. AXI, SCU and CRC loader unit regressions and 90 read beats through Xilinx CDC IP covered 8–128-bit accesses, INCR/FIXED bursts, masks, concurrent traffic, stalls, IDs and rejection of illegal addresses and 4 KiB crossings. The SCU test buffered and read back 200 bytes.

The serial boot test used UART pin signals to load and read back all 110,592 bytes of the original CPU program. It rejected invalid CRC/RUN requests and released the CPU only on valid RUN. The original CPU oracle passed without DDR preload or forced startup.

Linux RTL simulation booted OpenSBI, Linux 6.6 and BusyBox. UART RX delivered `/root/linux_system_check-linux`. COW, page protection, FP64 process context, timer and overall checks passed in 273,506,752 core cycles with zero UART overflow or framing errors. An earlier monitor missed one final character and timed out after PASS. Its log remains archived. The corrected monitor passed on rerun. A stalled AXI memory model replaced the DDR PHY. The Linux bench released the CPU directly and the loader ran separately. No post-route functional simulation or power measurement was performed. See `GEMMINI_CORRECT_REPORT.md` for tail and cross-K coverage limits.

## Artifacts, timeout and use

`build/board-20261011-132657` contains `toy_a7.bit` and `routed.dcp`. The Vivado process group completed in 1406.2 seconds within the 3,600-second timeout and 15-second TERM-to-KILL grace period. All 368 downloads matched remote SHA256 digests. See `BOARD_RESULT.json`.
bitstream SHA256 `ccc33c511e613561fb9dd1e9c847bd3b84037da1d078c44cd3de197d55dffde1`.

Load `build/board-software/fw_payload.bin`, 17,409,032 bytes, SHA256 `eb2ee34cc1a744498ac63b4e3fae425d4bb06be422ae6d41bd1ead696201134f`. Confirm physical DDR and board revision compatibility first. The original `board/README.md` covers loading, LEDs and reproduction. This run neither programmed hardware nor opened a PR.
