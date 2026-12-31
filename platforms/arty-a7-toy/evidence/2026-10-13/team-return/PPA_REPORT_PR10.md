# Arty A7-100T PR #10 PPA report for ROB BRAM and AXI fixes

> English translation of the [team submission](https://github.com/DangoSys/fpga/blob/5cc61eb560e018cb876ebb8b35be9259d29d9c7f/platforms/arty-a7-toy/evidence/2026-10-13/team-return/PPA_REPORT_PR10.md). The original comparisons mix UART and Flash baselines. Read the [corrections](README.md) before quoting these figures or attributing timing changes.

- Date — 2026-10-13
- Engineering preview `arty-a7-rob-pr10-2026-10-13`
- Bitstream `toy_a7_rob_pr10_uart.bit` (`toy_a7_uart.bit` in the bundle), SHA256 `9f6f6843…95942`
- Device `xc7a100tcsg324-1`, profile `ROB_OPERAND_BRAM_WITH_PR10_FIXES`
- Vivado 2024.1 (lin64), 1,415 seconds for implementation with a 3,600-second timeout
- Validation inputs `5d20e94e`, published sources `9eaa676`
- **First reported hardware run**, PASS. At release `physical_hardware_tested=false`.

## 1. Performance

### 1.1 Post-route timing from `evidence/2026-10-13/rob-pr10-full/implementation`

| Metric | Value |
|---|---|
| WNS / TNS | +1.276 ns / 0 |
| WHS / THS | +0.012 ns / 0 |
| WPWS | +0.187 ns |
| Routing errors | 0 |
| Critical DRC / CDC | 0 / 0 (360 ordinary DRC warnings similar to baseline) |
| Outcome | All user constraints met |

| Clock domain | Period | WNS | Notes |
|---|---|---|---|
| core_raw (CPU/Gemmini) | 40 ns (25 MHz) | +8.604 ns | 1.07 ns above the cited +7.537 ns baseline |
| clk_pll_i (MIG UI) | 12 ns (83.3 MHz) | +2.959 ns | 14,674 endpoints |
| ref_raw (IDELAYCTRL) | 5 ns | +1.756 ns | |

**Estimated core_raw Fmax** is 1/(40−8.604) ns ≈ **31.85 MHz**, about 27% above 25 MHz. The critical path runs from `dcache/s2_tag_match_way_reg[1]` to `cores_0/mem_reg_wdata_reg[6]`, a D-cache tag match to MEM write-data bypass like the earlier path. Routing dominates delay. The report observed roughly 1 ns more slack after the ROB change.

### 1.2 Hardware measurements with `host/check_linux_gemmini.py`

Reading back all 25,797,640 DDR bytes took **810.2 seconds**. The Linux timer measured 103,194,000 ns (about 103 ms).

The 16 matrix cases alternated OS and WS over two rounds. Times are in ns.

| M/N/K | Mode | Round 1 CPU / accelerator | Round 2 CPU / accelerator |
|---|---|---:|---:|
| 8/8/8 | OS | 654 k / 2,698 k | 2,390 k / 884 k |
| 8/8/8 | WS | 602 k / 852 k | 618 k / 2,778 k |
| 16/16/16 | OS | 5,482 k / 7,554 k | 5,486 k / 7,306 k |
| 16/16/16 | WS | 7,322 k / 7,732 k | 5,570 k / 7,278 k |
| 13/11/17 | OS | 4,136 k / 10,246 k | 5,604 k / 8,550 k |
| 13/11/17 | WS | 3,892 k / 13,126 k | 3,878 k / 8,596 k |
| 8/24/8 | OS | 3,356 k / 3,584 k | 3,280 k / 1,708 k |
| 8/24/8 | WS | 1,570 k / 3,758 k | 6,784 k / 3,708 k |

`k` denotes a thousand ns, or one microsecond. Accelerator times include tiling, DMA, configuration, synchronization and CPU accumulation across K tiles.

Observations
- All 16 cases matched the CPU reference element by element. All 15 programs returned zero.
- Linux scheduling contributed to large variations, such as 2,698 k versus 884 k for OS 8/8/8 on the accelerator.
- These small matrices showed no systematic end-to-end change from baseline. Moving ROB operands to BRAM preserves the Gemmini MAC path and DMA and configuration overhead.
- The theoretical INT8 peak is 8×8 MACs × 25 MHz = 1.6 GMAC/s. End-to-end utilization remains far below peak.

## 2. Area

| Resource | PR10 | Available | Utilization | Baseline | Change |
|---|---:|---:|---:|---:|
| Slice | 15,579 | 15,850 | **98.29%** | 15,663 | −84 |
| LUT | 53,929 | 63,400 | 85.06% | 54,413 | −484 |
| FF | 33,943 | 126,800 | 26.77% | 35,600 | **−1,657** |
| BRAM tile | 31 | 135 | 22.96% | 29 | +2 |
| DSP | 117 | 240 | 48.75% | 117 | 0 |
| Bonded IOB | 60 | 210 | 28.57% | 62 | −2 |

Hierarchy breakdown by LUT, FF, RAMB36 and DSP

| Module | LUT | FF | RAMB36 | DSP | LUT share |
|---|---:|---:|---:|---:|---:|
| toy_a7_top (total) | 53,929 | 33,943 | 27 | 117 | 100% |
| ├ Gemmini (accelerators_0) | 22,610 | 15,033 | 18 | 95 | 41.9% |
| ├ FPU (fpuOpts_0) | 7,790 | 2,618 | 0 | 9 | 14.4% |
| ├ Rocket core (cores_0) | 5,905 | 1,895 | 0 | 13 | 10.9% |
| ├ DDR3 MIG (ddr_controller) | 4,569 | 4,081 | 0 | 0 | 8.5% |
| ├ D$ (dcache) | 2,954 | 3,330 | 9 | 0 | 5.5% |
| ├ Frontend/I$ | 2,041 | 2,221 | 0 (8×RAMB18) | 0 | 3.8% |
| └ PTW | 678 | 567 | 0 | 0 | 1.3% |

Frontend also uses eight RAMB18s. BBTile totals 42,551 LUTs, 25,879 FFs, 27 RAMB36s and 117 DSPs.

Observations
- **Gemmini ROB operands moved to BRAM.** The report compares 23,115 → 22,610 LUTs (−505), 16,689 → 15,033 FFs (−1,656) and 16 → 18 RAMB36s (+2) for two 64-bit operands in 16×128 1R1W BRAM. This accounts for nearly all of the reported 1,657 FF reduction.
- **Slice occupancy remains 98.29%** with free slices rising from 187 to 271. Packing limits expansion despite LUT use near 85%. The report suggests reducing the FPU or mapping more LUT-based logic to BRAM or DSPs.
- BRAM and DSP utilization of 22.96% and 48.75% leaves capacity.

## 3. Power

### 3.1 Ten idle XADC samples via JTAG after configuration

| Parameter | PR10 | Baseline bitstream | Notes |
|---|---|---|---|
| Junction temperature | 51.3–51.7 °C | 51.4–51.7 °C | Nearly identical |
| VCCINT | 1.007 V | 1.006 V | Normal |
| VCCAUX | 1.806 V | 1.806 V | Normal |
| VCCBRAM | 1.006 V | 1.006 V | Normal |

### 3.2 Interpretation and limits

- **No wattage was measured.** Neither build logs nor release files include `report_power`. The routed DCP was unpublished and XADC provided no current reading. The baseline has the same limitation.
- Idle junction temperature was about 51.5 °C for both builds. The report found no measurable thermal difference and suggested any static or dynamic power changes could be below XADC temperature resolution. The readings cannot establish a change in power.
- Suggested follow-up includes `report_power` in the build, a USB 5 V meter during configured idle, Linux idle and Gemmini regression, or a current-sensing channel connected to XADC.

## 4. Comparison with the cited 2026-10-12 `toy_a7_uart.bit` baseline

| Metric | Baseline | PR10 | Change |
|---|---|---|---|
| core_raw WNS | +7.537 ns | +8.604 ns | +1.07 ns |
| Estimated Fmax | ~30.8 MHz | ~31.85 MHz | +1 MHz |
| LUT | 54,413 | 53,929 | −484 |
| FF | 35,600 | 33,943 | −1,657 |
| Slice | 15,663 (98.54%) | 15,579 (98.29%) | −84 |
| BRAM tile | 29 | 31 | +2 |
| DSP | 117 | 117 | 0 |
| Idle junction temperature | ~51.6 °C | ~51.5 °C | No change |

The report associates two extra BRAM tiles with about 1,657 fewer FFs and observes roughly 1 ns more slack. DSP use, functionality and software paths remained unchanged. It attributes no measurable area cost to the `bresp` fix in `toy_a7_platform.sv`. Slice occupancy remains the main limit on new features. See the [baseline corrections](README.md).

## 5. Reported hardware verification

| Check | Result |
|---|---|
| JTAG and DONE/EOS/CRC | PASS via the corrected `program_arty.tcl` |
| Board loader response | DDR=256 MiB, CPU=25 MHz |
| Full DDR readback | 25,797,640 bytes, 810.2 s |
| Linux boot | OpenSBI 1.9 → Linux 6.6.0 → BusyBox |
| System checks | COW / page protection / FP64 / timer PASS |
| Gemmini | 16 cases and 13 original tests, all 15 programs returned 0 |
| Watchdog | true/false/timeout = 0/1/137, watcher reaped |
| Final shell | PASS, MemTotal 245,888 KiB, serial latency restored to 16 ms |

Final result `PASS_LINUX_AND_GEMMINI_HARDWARE` with `flash_written=false`. Flash programming and cold boot were outside this run.
