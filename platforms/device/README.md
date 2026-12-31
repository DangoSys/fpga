# Buckyball Device FPGA

This platform generates a board-independent `FpgaTop` from the default designs in `examples/designs`. The `thirdparty/buckyball` submodule pins [Buckyball at c4f9dbf](https://github.com/DangoSys/buckyball/tree/c4f9dbf188e685b4fdb0be697625f57d3d1a01b9).

| Target | Default configuration | Use for |
|---|---|---|
| `toy` | One Rocket core, virtual memory, FPU and eight Balls including 16×16 Gemmini and RedMulE | Rocket and Gemmini integration |
| `pebble` | One Pebble core and eleven Balls including 8×16 SMatMul | Evaluating upstream SMatMul and its data path |

This revision covers RTL generation and interface checks. The [Arty A7 release](../arty-a7-toy/README.md) remains available for hardware. Match the boot image, compiler target, instructions and memory map to each revision. The new defaults omit the A7-specific 8×8 configuration, ROB patch, UART loader and Flash image.

## Generate and check RTL

Use Linux with Git, Nix, Bash, Icarus Verilog and Verilator. From the FPGA repository root, prepare an isolated copy. Upstream bbdev requires a location under your home directory. Choose a new path without spaces.

```bash
git submodule update --init -- thirdparty/buckyball
work="$HOME/fpga-c4f9dbf"
bash platforms/device/prepare.sh "$work"
cd "$work"
nix build
(cd bbdev && nix develop -c true)
nix develop
python3 .fpga/run.py toy generate check
python3 .fpga/run.py pebble generate check
```

- `prepare.sh` checks the Git revision, applies the [interface patch](console.patch) to the copy, installs the local bbdev extension and initializes the dependencies needed for RTL generation. The original submodule stays clean. Use a fresh directory for each preparation.
- `generate` calls upstream `bbdev_verilator_verilog` with `<design>/devices/<design>/configs/<Design>DefaultConfig.toml`. bbdev produces `design.pb` and runs upstream Chisel generation.
- `check` tests the generated `SystemControl` with Icarus and checks the top level with Verilator. To compare configurations and source files, set `REFERENCE_ROOT` to the absolute path of an unpatched Buckyball checkout with RTL generated from the same commit and configuration.
- The local `bbdev_fpga_check` extension handles `check`, `rtl` and `synth`. Each action polls `bbdev_task_status` for up to one hour. On failure, inspect `bbdev/server.log` and `.fpga/build/<design>/`. Use a clean checkout for simulation and software development.

## Vivado

Select the actual part in the Nix environment of the prepared copy. This example uses Kintex UltraScale for elaboration. Set `VIVADO` to the absolute executable path if it is outside `PATH`.

```bash
export FPGA_PART=xcku115-flva1517-2-e
python3 .fpga/run.py toy rtl
export PERIOD_NS=10
python3 .fpga/run.py toy synth
```

Substitute `pebble` for `toy` to check the other design. `rtl` runs `synth_design -rtl` for elaboration only. `synth` runs out-of-context synthesis and writes utilization, hierarchy and timing reports plus a DCP. The example targets 10 ns. Neither command places, routes or generates a bitstream.

To run on another Vivado host, copy the entire RTL directory, including `filelist.f`, all `.sv`, `.v` and `.svh` files and subdirectories. The upstream output directory retains the name `BBSimHarness`. Select `FpgaTop` as the top module.

```bash
RTL="$PWD/examples/designs/toy/output/sims/device/toy/ToyDefaultConfig/arch/verilog/BBSimHarness"
vivado -mode batch -source .fpga/synth.tcl -tclargs "$RTL" "$FPGA_PART" "$HOME/toy-ooc" 10 synth
```

## Connect a board

The [patch](console.patch) reuses upstream `target.instantiate`, `DeviceTop`, Boot ROM, CPU and all Balls. It exposes an AXI4 master in place of simulated DRAM and routes the SCU DPI console and exit events to ports. Trace address checks remain active. FPGA builds disable trace callbacks. Do not import the old `dpi_stubs.sv`.

| Port | Board requirements |
|---|---|
| `clock`, `reset` | One clock and active-high synchronous reset. Hold reset until the clock is stable, DDR is calibrated and the program is loaded. |
| `ddr_*` | AXI4 with 44-bit addresses, 128-bit data and 4-bit IDs. The 512 MiB window starts at `0x80000000`. Range-check before subtracting the base for a relative-address controller. |
| `console_tx_*`, `console_rx_*` | Connect an 8-bit UART bridge or FIFO in each direction. Transfer on `valid && ready`. Keep RX data stable until accepted. |
| `console_exit_*` | Latch the 32-bit `bits` exit code externally during the single-cycle `valid` pulse. |

The SCU starts at `0x60000000` with a `0x40000`-byte stride per hart. Write the exit code at offset `0` and TX at `0x20000`. Read RX at `0x20004` and status at `0x20005`. Read or write the ready flag at `0x20006`. Status bits 6 and 5 indicate TX readiness and bit 0 indicates input. Empty reads return zero.

On reset the CPU enters the upstream Boot ROM at `0x10000`, checks the hart ID and jumps to `0x80000000`. Preload a compatible program there. The 64 MiB simulation model does not determine physical DDR capacity. Board integration still needs clock and reset logic, a DDR controller, image loading, a physical console and pin constraints. See [validation](VALIDATION.md).
