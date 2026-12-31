# Current ROB storage configuration

The UART release explicitly enables BRAM for ROB operands and preserves the CPU, Sv39, FPU, 8×8 Gemmini and software ABI. Chisel defaults to registers for the baseline and equivalence checks.

Generate the candidate with `bash scripts/elaborate_rob_candidate.sh` and implement it with `python3 scripts/start_rob_board_build.py`. The timeout is one hour per run. `elaborate.sh` and `start_board_build.py` select registers. Compared with the UART baseline, the candidate saves 484 LUTs, 1,657 FFs and 84 slices, adds two BRAM tiles and keeps DSP use unchanged. Only 271 slices remain.

The [stage 03](../../history/03-rob-pr10/README.md) candidate `dec8dcae…8ee5c` predates PR #10. See the [snapshot](../../history/03-rob-pr10/uart/docs/ROB_RAM.md). For `9f6f6843…95942` use the [pinned release](ROB_PR10_DOWNLOADS.md) and [board runner](HARDWARE_TEST.md). The [report](evidence/2026-10-13/rob-pr10-full/REPORT.md) covers regeneration, implementation and RTL regression. Flash cold boot remains unqualified for ROB/PR10.
