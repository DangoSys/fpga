# Toy 8×8 Linux/Gemmini hardware validation

## Outcome and target

On 2026-10-12, all 15 Linux programs returned zero on Arty A7-100T (`xc7a100tcsg324-1`). Five system checks, 13 original Gemmini tests and 16 new matrix comparisons passed in both runs. The PCB revision remained unknown. Full-chip qualification and whole-model inference remain outside scope.

The verified UART bitstream used a 25 MHz CPU, 500 kHz CLINT, 256 MiB DDR, 8×8 Gemmini and 64-bit banks. RTL, pins, timing constraints and Flash remained unchanged. Bitstream SHA256 was `ccc33c511e613561fb9dd1e9c847bd3b84037da1d078c44cd3de197d55dffde1`.

## Standard image build and load

The original CMake/bbkernel workflow cross-compiled workloads, installed them in `/root` and built the OpenSBI/Linux payload without separate ELF uploads. The isolated server build used Buckyball `1f3d54535bd5fb76d5fd2f6b05ed36e591cf3097` and the [recorded dependencies](build/LINUX_GEMMINI_BUILD.json). It completed in 143.825 seconds using GNU 15.3.0,
`rv64gc/lp64d`, `-O2 -static -Wall -Wextra -Werror`.

The 25,797,640-byte payload has SHA256
`e2282b5a7ddf1aa01579919aa92df483ed79e739bf5d39530e07532e164118b0`.
The 1 Mbps UART loader wrote chunks and verified full readback before releasing the CPU. Transfer and verification took 806.172 seconds. OpenSBI v1.9, Linux 6.6.0 and BusyBox then booted. Each run verified all 15 program SHA256 values on Linux. The final digest checks, program execution and serial logging together took 123.859 seconds.

## Function and timing

- COW, page protection, FP64 process context, timer and overall checks passed. The parent verified the expected child SIGSEGV for page protection. The final timer measured 104,200,000 ns.
- The original 13 tests changed only the size from 16 to 8 and retained references and ISA. Coverage includes OS/WS, RISC/CISC, transpose, shifts and 1×1 pointwise convolution.
- The 16 new tests alternated OS and WS over two rounds for M/N/K of 8/8/8, 16/16/16, 13/11/17 and 8/24/8. Each element matched an independent CPU INT32 reference. Tails used zero padding and the CPU accumulated across K tiles.

The table gives two-sample ranges in milliseconds for the final run. See [PERFORMANCE.json](hardware/PERFORMANCE.json) for all 16 samples. The CPU reference uses three nested loops. Accelerator timing includes tiling, DMA, configuration, synchronization and CPU accumulation across K.

| M/N/K | Mode | CPU | Accelerator end to end |
|---|---|---:|---:|
| 8/8/8 | OS | 0.608–0.636 | 2.762–2.862 |
| 8/8/8 | WS | 0.606–0.642 | 0.818–0.906 |
| 16/16/16 | OS | 5.502–5.532 | 7.240–7.654 |
| 16/16/16 | WS | 7.052–7.080 | 5.718–7.750 |
| 13/11/17 | OS | 4.084–4.104 | 8.738–8.794 |
| 13/11/17 | WS | 4.048–4.098 | 8.642–8.686 |
| 8/24/8 | OS | 3.294–3.314 | 3.766–3.840 |
| 8/24/8 | WS | 3.244–3.256 | 1.664–1.668 |

Most small matrices ran slower through the accelerator. Two samples with Linux scheduling effects cannot establish stable performance, MAC latency or whole-model speedup. Reuse banks and reduce per-tile transfers and configuration before measuring larger workloads. Further hardware cuts can wait.

## Timeout protection

No system or operator test timed out. Separate controls returned 0 for `true` and 1 for `false`. A one-second limit on `sleep 5` produced the expected SIGKILL/137. All three watchers were reaped. See `watchdog/` for logs and results. The longest final command used 177 bytes, within the 256-byte RX FIFO budget.

## Final board state and limits

The shell remained responsive with MemTotal 245,888 KiB and MemAvailable 225,972 KiB. Watchers exited and UART B latency returned to 16 ms on close. The new image resided only in DDR. After power loss the original Flash image boots again and the additional tests require reloading.

LeNet still needs a Toy target, lowering, quantization and asset packaging. This run cannot establish whole-model support, hardware CISC cross-K accumulation, arbitrary convolution or pooling, complete floating-point coverage, a full DDR scan, long-term stability or power. [MANIFEST.json](MANIFEST.json) identifies sources, logs and results. See the [guide](../../docs/GEMMINI_LINUX.md).

## Record types

Both operator regression logs retain the complete serial output. Load and boot logs contain original stage prefixes. `load/RESULT.json` and each `LOAD_RESULT.json` summarize those stages only. They cannot establish the full session exit status. `MANIFEST.json` records types and SHA256 values. See the [archive index](README.md) for build, regression, Tcl and source relationships and the guide for reproduction.
