# Linux/Gemmini hardware test archive

The [report](REPORT.md) covers scope and timing. The [reproduction guide](../../docs/GEMMINI_LINUX.md) covers image builds, FPGA bitstream sources, host dependencies, hardware commands and offline verification. The archive excludes troubleshooting unrelated to board behavior.

| Path | Contents and provenance |
|---|---|
| `build/` | Full software build log, pinned dependencies and settings, rootfs installation checks and image digest |
| `generated-inputs/` | The 14 compiled Gemmini C programs, parameters, 23 opcode definitions and CMake inputs |
| `load/` | Full DDR write and readback progress, original Linux boot prefix and derived stage records |
| `hardware/` | Final serial regression, 15 digests and exit codes, 16 timings, JTAG logs and final shell checks |
| `first-pass/` | Earlier successful operator logs, results and timings for repeatability |
| `watchdog/` | Normal exit, nonzero exit, deliberate timeout and watcher cleanup. Exit 137 was expected. |
| `sources/` | Build and test scripts, new C tests, UART loader, `program.tcl` and `board/program_arty.tcl` |

The platform's `tests/reference/` contains the 13 original C sources and ISA/DMA library pinned by `tests/REFERENCE_MANIFEST.json` to Buckyball `1f3d545`. The Linux check is `software/linux_system_check.c`. `build/INPUT_MANIFEST.json` identifies 47 sources and 18 generated inputs. The only size change in generated reference C was `#define DIM 16` to `8`.

This run reused the verified UART bitstream without synthesis or routing. See the [implementation archive](../../2026-10-11/) for reports and Tcl, and `sources/` for the programming Tcl. Portable wrappers later added dated names, a digest option and a watchdog interface. The archived uploader uses the public external `connect(client)` SSH interface, so the uploader differs from the executed copy. Build and upload loops and compiler inputs stayed unchanged. Only the recorded digests carry the historical hardware results. Revalidate regenerated artifacts.

The Linux build used GCC 15.3.0 and Binutils 2.46. The host used Python 3.10.11, pyserial 3.5, paramiko 5.0.0, Vivado 2025.1 and D2XX DLL 2.12.36.20. The Arty A7-100T ran a 25 MHz CPU, 500 kHz CLINT and 1 Mbps 8N1 UART. The physical PCB revision remains unknown. Official E.0 MIG settings worked on the board.

`MANIFEST.json` records digests and types. Regression logs are complete. Load and boot logs retain selected prefixes and stage JSON files summarize them. Offline verification checks these relationships. Stage summaries apply only to their own stage. No Flash writes, full models, full DDR scan, comprehensive FPU tests or long-term power measurements were included.
