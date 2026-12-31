# ROB and PR #10 implementation and RTL validation

## Results and artifacts

This run combines **ROB operand BRAM with the PR #10 interface and programming fixes**. The branches merged at `61f4b02` and the actual build used `5d20e94`. Regenerated Chisel core and memory digests matched the tested ROB candidate (`31e7…fb9` and `d5a3…054`). Board sources include the new response fix. Implementation and RTL regression passed for this UART/JTAG **engineering preview**.

| Metric | Post-route result |
|---|---:|
| Physical LUTs / FFs | 53,929 / 33,943 |
| Slice | 15,579 / 15,850 (98.29%) |
| BRAM tile / DSP | 31 / 117 |
| WNS / WHS | +1.276 ns / +0.012 ns |
| TNS / THS and routing errors | 0 / 0 and 0 |
| Error/Critical DRC, Critical CDC | 0, 0 |
| Other DRC findings | 360, retained in full |

Vivado 2024.1 used the original 25 MHz constraint, synthesis and routing strategies and DRC severity levels. Implementation took 1,415.052 seconds with a 3,600-second timeout and a 15-second termination grace period. Other long stages had a one-hour limit with shorter compiler and simulation subprocess limits. Compare utilization, cycles and warnings separately for UART and Flash.

Bitstream SHA256 is `9f6f684361c049527fda09818cc8aa464f1067b75f3762305a27c5c738295942`. The standard Linux/Gemmini image is 25,797,640 bytes with SHA256
`e2282b5a7ddf1aa01579919aa92df483ed79e739bf5d39530e07532e164118b0`.
See the [downloads](../../../ROB_PR10_DOWNLOADS.md).

## Functional checks

- Cycle comparisons covered ROB RAM against registers. Seven memory types were checked across their full depth and masks against Chisel modules and an independent scoreboard.
- Original, LUT and DSP PEs matched cycle by cycle. The quantizer passed formal verification. All three FMA precisions matched the original pipeline. Rounding shifts, FPU RF, concurrent group queries, SubROB streaming rows and routing passed.
- Full-chip tests with the actual CPU RTL covered CPU instructions, 13 original Gemmini tests, OS/WS tiled loops, unaligned and cross-page DMA, two 64-case rounding and shift boundary sets and 1,536 H/S/D vectors. An independent FMA baseline comparison also passed.
- With board AXI/SCU RTL, CPU, Gemmini, loop and DMA took 709,434, 251,063, 684,219 and 1,914,839 cycles respectively, matching the earlier ROB baseline under identical conditions.
- UART RTL loaded and read back 110,592 bytes before checking RUN and executing the original CPU program in 61,853,990 cycles. DDR was never preloaded and CPU release was never forced.
- The new standard image booted OpenSBI/Linux, accepted UART commands and passed COW, page protection, FP64 process context, timer and system checks in 340,774,843 cycles. Its larger image precludes a direct comparison with the earlier ROB Linux RTL run.
- Xilinx AXI Clock Converter IP simulation passed 90 read beats, varying sizes, concurrency, backpressure and boundaries. Four interface groups, 20 Tcl cases, ten normal and optimized Python image checks, failure-state checks and RTL negative controls passed again.

## MMIO behavior and limits

CPU-issued illegal MMIO reads and writes delivered full SLVERR responses to the CPU AXI input. The old platform failed the negative control as expected. The test saw **zero synchronous traps**. Rocket's nonblocking cache does not guarantee synchronous access faults for peripheral bus errors. The two-bit response fix therefore has limited scope. Linux page protection operates separately. The cache and bus assertions stayed unchanged.

No board was available for this preview. This run provides no hardware, DDR PHY or Flash cold-boot qualification. Earlier results remain specific to their builds. The Xilinx FIFO model omits physical synchronization delay. Static CDC and IP simulation still require hardware follow-up. Full inference, sustained DDR stress and environmental stability remain unverified.

## Reproduction and evidence

`RESULT.json` records digests, scope, resources and time. `INPUTS.json` and `sources/` identify inputs. `implementation/` holds the implementation logs. `tests/` includes successful regressions and meaningful negative controls. The Linux/Gemmini archive holds software sources and build records. Download the large generated RTL and bitstream separately. Regenerate Linux `payload.hex` from the pinned binary.

`run-fullcheck.sh` lists the commands in execution order. `toolchain.sh` records installed tool paths. Match those versions and supply your own read-only inputs with `--repository` and `--baseline-core`. Enable RAM explicitly using `scripts/elaborate_rob_candidate.sh`. The default still uses registers.
