# Linux/Gemmini software and validation

The standard bbkernel/rootfs workflow places RV64 programs under `/root` and packages `fw_payload.bin`. The matching UART or Flash configuration loads it into DDR without a separate ELF upload protocol or SD card. The [board runner](../HARDWARE_TEST.md) uses the standard 25.8 MB image with 15 programs covering five Linux checks, 13 original Gemmini tests and 16 OS/WS matrix comparisons. Timing includes tiling, DMA, configuration, synchronization and CPU accumulation.

The [full Toy/Linux stage](../../../history/02-toy-linux/README.md) contains the [original procedure](../../../history/02-toy-linux/uart/docs/GEMMINI_LINUX.md) and hardware records. The software ABI persists across builds. Hardware qualification remains revision-specific.

## Rebuild the software

The preparation script checks the current profile and adapts DIM=8 and bank parameters while retaining the pinned reference ISA and comparison logic. Use an isolated Linux/Nix environment with the RV64 Linux GNU toolchain and kernel build dependencies.

```bash
python3 software/prepare_gemmini_linux.py
timeout --signal=TERM --kill-after=10s 3600s python3 -u software/build_gemmini_image.py --cache-base "$PWD/build/empty-cache" --sdk "$RV64_LINUX_SDK"
```

Outputs are `build/board-software/fw_payload.bin` and `build/LINUX_GEMMINI_BUILD.json`. A rebuild can change digests. Revalidate against its own record. Agents follow the workspace MCP workflow or explicit authorization for the current run. Published bundles require no rebuild.

From the platform directory, supply the matching bitstream digest for offline verification.

```bash
python3 scripts/verify_linux_gemmini.py --build-record <LINUX_GEMMINI_BUILD.json> --hardware-result <RESULT.json> --expected-bit-sha256 <bitstream-sha256>
```

The default digest targets the current UART release. Supply the old digest for historical logs. Use `host/check_watchdog.py` for the watchdog. See [model compatibility](MODEL_COMPATIBILITY.md) for limits. Full models remain unverified.
