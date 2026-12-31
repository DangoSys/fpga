# Stage 01 — Early A7 prototype

The original `platforms/arty-a7/` design first appeared in `1e6e406`. [project/](project/README.md) holds the superseded prototype and its validation records.

- Arty A7-100T, RV64IMAC, 4 KiB cache, 50 MHz.
- 128 KiB BRAM for programs and data, 115200 baud UART, 8×16 SMatMul, MatAdd and ReLU.
- No Linux, virtual memory, FPU or Toy DDR subsystem.
- See the [validation notes](project/VALIDATION.md) for simulation, synthesis and hardware coverage.

The prototype ran independently on A7. [Stage 02](../02-toy-linux/README.md) added the full software system. For current work see [Toy/Linux](../../platforms/arty-a7-toy/README.md). To use the original command paths, run `git checkout 1e6e406` in a separate worktree.
