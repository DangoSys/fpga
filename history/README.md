# FPGA development history

Each stage groups a hardware design with its validation and interface fixes. Start new work in [Device FPGA](../platforms/device/README.md) or reproduce board tests on [A7 Toy/Linux](../platforms/arty-a7-toy/README.md). The [legacy K7 P2E example](legacy-k7-p2e/README.md) follows the separate `DigitalTop` flow at `b42a30d`. Its script lacks board constraints and cannot produce a board-ready image.

| Stage | Design | Contents | Status |
|---|---|---|---|
| [01 A7 prototype](01-arty-a7-prototype/README.md) | Reduced CPU, BRAM and 8×16 SMatMul | `project/` and tests | Superseded. No Linux, VM or FPU. |
| [02 Full Toy/Linux](02-toy-linux/README.md) | CPU, Sv39, FPU, 8×8 Gemmini and DDR | `uart/` baseline and software checks, `flash/` persistence and cold boot | UART superseded. Flash remains a recovery option. |
| [03 ROB and PR #10](03-rob-pr10/README.md) | Memory optimization and interface fixes with the same system features | `uart/` intermediate build and `fixes/` review and checks | Current code lives under platforms. |

```mermaid
flowchart LR
  A[01 A7 prototype] --> B[02 Full Toy/Linux]
  B --> U[UART baseline and software checks]
  B --> F[Flash and cold boot]
  U --> C[03 ROB BRAM and PR 10]
  C --> N[Current UART integration]
```

## Current entry points

- UART uses the stage 03 release `arty-a7-rob-pr10-2026-10-13` via [run_hardware.ps1](../platforms/arty-a7-toy/run_hardware.ps1).
- Flash uses the stage 02 artifacts with the retained `boot/` sources and build, programming and observation tools. See the [Flash guide](../platforms/arty-a7-toy/FLASH_BOOT.md).
- For Kintex-7, see [platforms/xc7k160t](../platforms/xc7k160t/README.md).

## Read the archive

Read the stage README before choosing a boot path or test run. Reports describe the layout and status at the time of the run. Use the corresponding commit or release to rebuild an old project. Keep UART and Flash PPA baselines separate.

[INDEX.json](INDEX.json) lists categories and paths. [MOVED_FILES.json](MOVED_FILES.json) records digests at relocation. English translations include reports, explanatory metadata and messages in source snapshots. Archive checksums cover the files as displayed here. [TRANSLATION.json](TRANSLATION.json) records the previous digests. See [the original revision](https://github.com/DangoSys/fpga/tree/5cc61eb560e018cb876ebb8b35be9259d29d9c7f) for the exact pre-translation files. Raw logs and measured values are unchanged. Translation does not qualify a new build.
