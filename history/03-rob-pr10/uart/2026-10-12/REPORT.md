# ROB operand RAM optimization report

RTL regression, Linux boot simulation and full FPGA routing passed. At the time of this report the candidate had no board run. Architecture features, capacity and existing UART and Flash releases stayed intact.

## Changes and scope

An optional path in the pinned `GlobalROB.scala` writes two 64-bit operands to 16×128 1R1W synchronous RAM at allocation. The existing issue-pointer stage hides read latency. Control, dependencies, commit order and tracing remain intact. Existing pointers, backpressure and valid bits govern RAM access. Explicit BRAM binding replaces many operand FFs with two RAMB36s.

This profile retains CPU, Sv39, FP16/32/64, 8×8 Gemmini, 23 Ball instructions, a 16-entry ROB, bank and cache capacity and board interfaces. Previously removed Balls remain absent. The software ABI stays unchanged. Full model compiler support requires separate work.

## Matched area and timing comparison

Both UART designs used `xc7a100tcsg324-1`, Vivado 2024.1, a 25 MHz CPU and the original `board/build_board.tcl`, XDC, synthesis and placement settings. The baseline was `evidence/2026-10-11/BOARD_RESULT.json`. Flash results are excluded.

| Post-route metric | Registers | Synchronous RAM | Change |
|---|---:|---:|---:|
| Physical LUTs including LUT combining | 54,413 | 53,929 | −484 |
| FF | 35,600 | 33,943 | −1,657 |
| Occupied slices / 15,850 | 15,663 | 15,579 | −84 |
| Free slices | 187 | 271 | +84 |
| BRAM tile / 135 | 29 | 31 | +2 |
| DSP / 240 | 117 | 117 | 0 |
| WNS / WHS (ns) | +1.276 / +0.013 | +1.276 / +0.012 | Both pass |

TNS and THS were zero. All routable nets completed without errors. Bitstream generation finished in 1,396 seconds within the 3,600-second limit. DRC retained 360 warnings, mostly DSP pipeline recommendations, with no errors or critical findings. CDC retained three CDC-15 warnings from the clock converter IP without critical findings. DRC severity stayed unchanged.

Each of the 64 PEs still uses one DSP. Synthesis saved 429 LUTs and 1,655 FFs. Use post-route values for final comparisons. Slice occupancy of 98.29% leaves little room for additional operators.

Vivado grouped some `bankCols_*` configuration logic under the RAM hierarchy. Its approximately 1,721 LUTs therefore include control logic. Parallel commit and configuration networks were untouched and no potential savings from them are counted.

## Functional and performance checks

- RAM and register paths matched over 8,029 cycles with three random seeds and two mid-run resets. Full accepted commands provided an independent reference. Assertions covered full queues, backpressure and draining.
- Seven memory types including the new RAM matched original RTL and an independent scoreboard. AXI, SCU and UART/CRC loader checks passed.
- Unchanged binaries for CPU/Sv39/FPU/AMO/cache/IRQ, 13 Gemmini tests, OS/WS loops and unaligned or cross-page DMA took 709,434, 251,063, 684,219 and 1,914,839 cycles respectively. These matched the baseline for the tested workloads.
- The same standard payload booted OpenSBI/Linux and passed COW, page protection, floating-point context, timer and overall checks in 273,506,752 cycles, matching baseline. The intentional child SIGSEGV precedes `PASS VM_PAGE_PROTECTION`.
- Linux used an AXI memory model and actual UART RX waveforms. The physical DDR PHY was outside simulation.

## Reproduction and files

Follow [ROB_RAM.md](../docs/ROB_RAM.md) from the platform directory. The candidate requires `sbt -Dfpga.robOperandRam=true`. Both configurations were regenerated. Default core and memory digests matched the old release and the candidate matched the tested bytes. See `OPTIN_RESULT.json`.

`sources/` contains the experimental overlays, test commands and board Tcl/XDC. The initial snapshot defaulted to true. The integrated version requires explicit opt-in and separately verified identical output. `INPUT_MANIFEST.json` records initial inputs. `MANIFEST.json` covers this archive. `tests/` holds regression logs and `implementation/` contains utilization, timing, DRC/CDC and Vivado logs. Unrelated network or launcher errors are excluded.

`RESULT.json` records core, memory and bitstream digests. Large RTL, DCP and bitstream files stayed in the build directory. Only the UART candidate existed at this stage. Flash and physical board validation were pending. Earlier release results remain separate.
