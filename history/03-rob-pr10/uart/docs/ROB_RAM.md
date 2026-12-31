# ROB operand storage optimization

The Chisel overlay moves two 64-bit ROB operands to synchronous RAM while retaining CPU, Sv39, full FPU, 8×8 Gemmini, 23 Ball instructions, a 16-entry ROB, bank and cache capacities and board ports. The compute RTL remains Chisel-generated.

## Implementation

`useOperandRam` in `patches/framework/GlobalROB.scala` defaults to false. Enable it with `sbt -Dfpga.robOperandRam=true`. Unit tests select both paths directly. The 16×128 1R1W RAM writes on allocation and reads on issue-pointer selection. The pointer stage provides one read cycle. Backpressure repeats the same read. On pointer change the previous response enters the payload stage before the new response arrives next cycle. Control flags, dependencies and small MSET commit fields remain in registers.

Full register observation supports DPI trace and commit. FPGA synthesis with DPI disabled removes debug-only bits. Assertions prohibit same-address reads and writes. Reset clears valid bits and issue state while leaving RAM contents intact, preventing stale data from issuing.

`prepare_fpga_memories.py --block-memory robOperands_ext` explicitly selects BRAM for this RAM. Other shallow memories keep their existing mapping. `prepare_rob_candidate.py` checks architecture profile fields and existing memory dimensions against baseline before binding the new RAM.

## Functional validation

- RAM and register paths matched over 8,029 cycles including full queues, wraparound, backpressure and two mid-run resets. Accepted commands independently verified issue operands to detect shared errors.
- Seven memory types matched original Chisel RTL and an independent scoreboard over all depths, write masks, enables, defined dual-port behavior and output stability between cycles.
- Board AXI, SCU and CRC loader checks passed. Unchanged binaries matched all four baseline cycle counts.

| Workload | Baseline cycles | Candidate cycles |
|---|---:|---:|
| CPU/Sv39/FPU/AMO/cache/interrupt | 709,434 | 709,434 |
| Original 13 Gemmini tests | 251,063 | 251,063 |
| OS/WS tiled loops | 684,219 | 684,219 |
| Unaligned and cross-page DMA | 1,914,839 | 1,914,839 |

Generation and binding passed. Candidate core SHA256 is
`31e7e07f94d08208dbb564edf9546240df26ff834935bfb646b71b541d875fb9`.
Linux RTL boot, serial commands and five userspace checks passed in 273,506,752 cycles, matching the baseline. The 25 MHz UART implementation generated a bitstream. The [initial report](../2026-10-12/REPORT.md) retains implementation-stage status. Later board runs passed full image readback and two rounds of 15 Linux/Gemmini programs each. [PR #9](https://github.com/DangoSys/fpga/pull/9) binds the follow-up to the same candidate bitstream digest.

| Post-route resource | Matched UART baseline | ROB RAM candidate | Change |
|---|---:|---:|---:|
| Physical LUTs | 54,413 | 53,929 | −484 |
| FF | 35,600 | 33,943 | −1,657 |
| Occupied slices | 15,663 | 15,579 | −84 |
| BRAM tile | 29 | 31 | +2 |
| DSP | 117 | 117 | 0 |

Free slices increased from 187 to 271. Occupancy of 98.29% leaves little room to restore other Balls. WNS was +1.276 ns and WHS +0.012 ns with no routing errors or critical DRC/CDC findings. Ordinary warnings remain. DSP counts include all 64 PEs. The comparison uses UART throughout.

## Reproduce the candidate

Use an isolated Linux toolchain and the verified baseline `build/serial-bound/MEMORY_MANIFEST.json`. Never substitute the candidate manifest. Build agents follow AGENTS MCP rules. Direct isolated invocation was explicitly authorized for this historical run only.

```bash
bash scripts/elaborate_rob_candidate.sh
python3 tests/check_fpga_memories.py --original build/serial-reference/ToyLinuxChip.sv --bound build/serial-bound
bash scripts/build_test_programs.sh
python3 scripts/run_board_regression.py
VIVADO=/path/to/vivado python3 scripts/start_rob_board_build.py
bash software/build.sh
python3 scripts/check_board_linux.py
python3 scripts/verify_rob_evidence.py
```

Prepare `cpu-smoke`, `gemmini-tests`, `loop-stress` and `dma-beat64` through the original workflow. This run reused read-only baseline binaries and recorded their digests. Run `scripts/check_board_linux.py` on the same standard payload. Results go to `build/board-linux-final/`.

The launcher uses the original board Tcl, 25 MHz constraints and implementation strategy with a one-hour timeout. The default `elaborate.sh` still checks original digests with `verify_target.py --core`. Use the separate candidate entry point and `verify_rob_evidence.py --core`. Later temporary programming passed the regressions above. No Flash candidate was generated or verified and existing releases remain intact.
