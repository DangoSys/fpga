# Toy 8×8 Gemmini tiling and WS bias fixes

2026-10-11. Arty A7-100T, `xc7a100tcsg324-1`.
Previously failing tiled and nonzero WS bias tests passed with the original programs, reference algorithms, comparisons and binaries. The CPU, Sv39, FP16/32/64, 8×8 DSP array, RF LUTRAM, shared FMA and retained instructions stayed unchanged.

## Causes and changes

- Concurrent MVIN and MVOUT shared a group query. The storer overwrote the loader address and both sampled the same reply. A received C's four groups instead of one, overwriting input rows and reading beyond the matrix. Handshakes and round-robin arbitration now preserve two-stage address and reply ownership. Only configuration queries serialize. DMA transfers can overlap.
- WS loops always preloaded A and treated B as bias. The accepted CONFIG now latches the mode. WS preloads B and `zero_op2` clears the partial sum for unbiased loops. OS behavior stays unchanged.
- The mesh ignored nonzero WS bias on `d`. Route bias through `b` and set `d=0`.
- Separate SubROB enqueue and retirement assignments overwrote `rowCount`. One occupancy update now holds the count on simultaneous events. Enqueuing while the final row retires continues execution without premature parent completion.

All changes use Chisel overlays and regenerated RTL. The 336 exported Buckyball files remain intact.

## Regression and negative controls

| Check | Final result |
|---|---|
| Original Gemmini C tests | 13/13 PASS, 245,517 cycles |
| 40 OS/WS tiled rounds, M8/N32/K8 | All 10,240 INT32 values matched, 652,682 cycles |
| 64 nonzero bias and shift cases | 4,096 matches, 979,581 cycles |
| 64 zero-bias shift boundaries | 4,096 matches, 978,208 cycles |
| CPU/MMU/FPU/cache/AMO/interrupts | PASS, 639,544 cycles |
| Unaligned and cross-page DMA with guards | PASS, 1,879,410 cycles |
| SubROB stream, empty rows and backpressure | 40 rows, 39 instructions, 269 cycles, PASS |
| Group arbitration | Two rounds of 256 requests, two clients, shared/private, stalls and reset, PASS |
| Rounding unit | 402,866 comparisons at 20/32 bits, PASS |
| RAM, actual routing and RF differential checks | PASS |

The old WS-round baseline failed OS round 1 and bias case 4 using the same binaries. The query-only fix passed OS round 1 but failed WS round 2. The mode fix passed all 40 rounds. The original SubROB lost rows during streaming. The corrected version passed. No expectations, cases or binaries changed. An earlier tiled PASS based on an inverted comparison remains withdrawn.

Shared FMA sources stayed unchanged. CPU floating-point tests ran again. The earlier 250,819 FMA unit comparisons serve as historical evidence only.

The tiling stress test used M8/N32/K8, shift=0 and no loop bias. Arbitrary loop sizes, cross-K accumulation, loop bias and tails need separate tests beyond the original 13 and 64-case suites.

## Matched Vivado OOC comparison

Vivado 2024.1 used a 20 ns clock, 2 ns I/O delay and 0.2 ns uncertainty with the previous part, constraints and synthesis options.

| Resource | WS-round baseline | Current | A7-100T capacity |
|---|---:|---:|---:|
| Physical LUTs | 56,076 | 56,084 | 63,400 |
| FF | 29,295 | 29,306 | 126,800 |
| BRAM tile | 29 | 29 | 135 |
| DSP | 121 | 121 | 240 |

LUT use rose by eight. All 64 PEs still use one DSP each. The 26,547 LUT6 primitives are a subset of physical LUTs. Adding the standalone MIG estimate of 5,052 LUTs gives 61,136 total and 2,264 spare before board integration and routing overhead.
50 MHz WNS -5.057 ns. 25 MHz WNS +14.943 ns / TNS 0.000 ns,
WHS was -0.028 ns and THS -3.584 ns with 217 failing hold endpoints. This core candidate passed the listed tests. Placement, routing, MIG integration, bitstream generation, programming, power measurement and Linux boot remained pending.

## Reproduction and evidence

The isolated server directory was `/home/yys/codex-builds/toy-a7-gemmini-correct-20261010` with a working copy of the same name on drive D.

```bash
source scripts/toolchain.sh
bash scripts/run_trial.sh
python3 scripts/summarize_gemmini_correct.py
```

`build/serial-bound` holds the shared regression and synthesis RTL. `build/query-fixed-control` preserves the intermediate failure. `RESULT.json`, the source audit, logs, synthesis DCP and `evidence/SHA256.json` record provenance. No PR or programming occurred. Core SHA256 is `4c6aacf64660bbbf14b1114e8d5e4439d6a4e1427aaf1f681c6a4f618f2d2779`.
DCP SHA256 `11b8d76e0e4a3201b9cdeea9347c382e8e406a5862bc13e7d1e45b4738b57306`.
