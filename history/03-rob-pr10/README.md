# Stage 03 — ROB optimization and PR #10 fixes

This stage moved ROB operand storage to BRAM and integrated AXI and Tcl fixes while retaining the CPU, virtual memory, FPU, 8×8 Gemmini and software ABI. **Current sources live in [platforms/arty-a7-toy](../../platforms/arty-a7-toy/README.md)**. This archive holds intermediate builds, reviews and checks.

| Directory | Changes and status | Records |
|---|---|---|
| `uart/` | Two 64-bit operands in a 16×128 1R1W BRAM. Bitstream `dec8dcae…8ee5c` predates PR #10. | [Report](uart/2026-10-12/REPORT.md), [results](uart/2026-10-12/RESULT.json) |
| `fixes/review/` | Two-bit AXI SLVERR, explicit Python checks and native Tcl exceptions. Offline checks only. | [Review](fixes/review/2026-10-12/RESULT.json) |
| `fixes/selfcheck/` | Failure status, BVALID backpressure and fault injection. No new bitstream at this point. | [Checks](fixes/selfcheck/2026-10-13/REPORT.md) |

Compared with stage 02 UART, the ROB change saved **484 LUTs, 1,657 FFs and 84 slices**, adding **2 BRAM tiles** with unchanged DSP use. Slice occupancy reached 98.29%. Registers remain the default. The release explicitly enables BRAM. Two later hardware runs appear in [PR #9](https://github.com/DangoSys/fpga/pull/9). [Integration inputs](uart/integration-inputs/MANIFEST.json) are separate from pre-change `sources/`. See the [design snapshot](uart/docs/ROB_RAM.md).

The [integrated report](../../platforms/arty-a7-toy/evidence/2026-10-13/rob-pr10-full/REPORT.md) covers regeneration, implementation and RTL regression for `9f6f6843…95942`. Later team results remain separate from earlier qualifications. Flash cold boot is unverified for this build. Propagating MMIO SLVERR does not guarantee synchronous exceptions through a nonblocking cache.
