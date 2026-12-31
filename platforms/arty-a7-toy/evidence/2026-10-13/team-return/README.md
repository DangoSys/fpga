# Team hardware and PPA report, 2026-10-13

The [translated report](PPA_REPORT_PR10.md) covers ROB/PR10 bitstream `9f6f6843…95942`. The team reports a 25,797,640-byte DDR readback, Linux boot, 15 programs and Gemmini comparisons passing without Flash writes. The submission omitted raw machine results, programming and serial logs and XADC samples. Record it as a team-reported pass pending independent verification. Retain the original release status `physical_hardware_tested=false`.

## Corrections for citations

- Overall current utilization agrees with the implementation record.
- The report mixes baselines. UART used 98.82% of slices, core WNS 7.567 ns and 56 IOBs. Flash used 98.54%, 7.537 ns and 62 IOBs. See [stage 02](../../../../../history/02-toy-linux/README.md).
- Against UART, utilization fell by 484 LUTs, 1,657 FFs and 84 slices. BRAM rose by two tiles and IOBs went from 56 to 60. The Gemmini hierarchy comparison also used Flash. Align baselines before comparing.
- 31.85 MHz is an estimate. The design ran at 25 MHz. The D-cache slack change cannot be attributed directly to the ROB.
- Temperature and voltage alone cannot establish wattage or a reduction in power.

The report and corrections remain separate. Archive the original logs when available. No rerun is required solely to add them.
