# Validation scope

The [release record](HARDWARE_RELEASE.json) pins the digests and commits for `arty-a7-rob-pr10-2026-10-13`, UART bitstream `9f6f6843…95942` with ROB BRAM and PR #10.

The [report](evidence/2026-10-13/rob-pr10-full/REPORT.md) and [machine-readable results](evidence/2026-10-13/rob-pr10-full/RESULT.json) cover this build.

- Vivado implementation used 53,929 LUTs, 33,943 FFs, 15,579 slices, 31 BRAM tiles and 117 DSPs.
- WNS +1.276 ns and WHS +0.012 ns. TNS, THS and routing errors were zero. No critical DRC or CDC findings. Other warnings remain in the logs.
- Tests covered the ROB, memories, compute units, CPU-driven Gemmini/FPU/DMA, UART loading, five Linux checks and actual CDC IP.
- Slice use reached 98.29%, with only 271 free. Spare BRAM and DSP capacity alone cannot guarantee room for major features.

The [team PPA report](evidence/2026-10-13/team-return/README.md) reports a board pass. It did not include raw machine results or programming and serial logs. The release retains its original status. Flash cold boot, full models and long-term DDR and environmental stability remain unverified. AXI MMIO SLVERR does not guarantee synchronous faults through the nonblocking cache. Page protection operates separately. Frequency estimates do not establish a tested overclock. Temperature and voltage alone do not measure power.

Compare against [stage 02 UART](../../history/02-toy-linux/README.md) with 54,413 LUTs, 35,600 FFs, 15,663 slices, 29 BRAMs and 117 DSPs. Flash used a different implementation. See the [earlier synthesis and board notes](../../history/02-toy-linux/uart/docs/VALIDATION.md).
