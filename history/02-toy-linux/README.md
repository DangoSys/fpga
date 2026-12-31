# Stage 02 — Full Toy/Linux and validation

This stage added a CPU with Sv39 and FP16/32/64, 8×8 Gemmini and DDR. It covers UART and Flash boot, standard rootfs packaging and Linux/Gemmini software validation.

| Path | Workflow and artifacts | Records |
|---|---|---|
| UART baseline | Temporary JTAG configuration and host loading into DDR, bitstream `ccc33c51…dffde1` | [Implementation](uart/2026-10-11/BOARD_REPORT.md), [results](uart/2026-10-11/BOARD_RESULT.json), [first board run](uart/2026-10-12/README.md) |
| UART software and operators | Standard rootfs, approximately 25.8 MB image `e2282b5a…118b0`, 15 programs | [Board report](uart/linux-gemmini/2026-10-12/REPORT.md), [inputs and logs](uart/linux-gemmini/2026-10-12/README.md) |
| Persistent Flash | Boot ROM decompresses Flash into DDR, bitstream `78d2e703…23c18` | [Cold boot](flash/2026-10-12/README.md), [results](flash/2026-10-12/FLASH_RESULT.json) |

**UART baseline** used 54,413 LUTs, 35,600 FFs, 15,663 slices (98.82%), 29 BRAMs, 117 DSPs and 56 IOBs with 7.567 ns core WNS. **Flash** used 53,944 LUTs, 35,645 FFs, 15,618 slices (98.54%), 31 BRAMs, 117 DSPs and 62 IOBs with 7.537 ns core WNS. Use UART as the baseline for later UART builds.

UART testing began with readback of the 17.4 MB image, Linux boot and five system checks. The 15-program suite added 13 original Gemmini tests, 16 matrix comparisons, a watchdog and a final shell check. Timings include DMA, configuration, tiling and CPU accumulation. They do not isolate MAC latency or measure whole models. Flash separately passed programming, readback and a physical power cycle with the original system image.

See the [UART](uart/docs/VALIDATION.md), [software](uart/docs/GEMMINI_LINUX.md) and [Flash](flash/docs/FLASH_BOOT.md) snapshots. [Stage 03](../03-rob-pr10/README.md) optimized hardware while retaining the software ABI. The [platform Flash guide](../../platforms/arty-a7-toy/FLASH_BOOT.md) explains recovery with the older release.
