# Validation of the default device configurations

On 2026-12-27, bbdev ran in isolated Linux directories with FPGA `6311747` and Buckyball `c4f9dbf188e685b4fdb0be697625f57d3d1a01b9`. We compared upstream with [console.patch](console.patch) using the default single-core configurations. The TOML files, processors, compute Balls and compiler sources stayed unchanged.

| Check | PebbleDefaultConfig | ToyDefaultConfig |
|---|---:|---:|
| Chisel generation in both trees | Pass | Pass |
| `filelist.f` entries, upstream → FPGA | 209 → 203 | 265 → 259 |
| RTL and header files with matching SHA-256 | 197 | 256 |
| `design.pb` comparison | Identical | Identical |
| Icarus SCU simulation | Pass | Pass |
| Verilator 5.050 top-level lint | 0 errors, 0 warnings | 0 errors, 325 warnings |
| Vivado 2024.1 RTL elaboration | 0 errors, 0 critical warnings | 0 errors, 0 critical warnings |

[compare.py](compare.py) generated the [Pebble](evidence/c4f9dbf/pebble.json) and [Toy](evidence/c4f9dbf/toy.json) file differences and digests. Both add `FpgaTop` and remove seven simulation files. Changes cover peripheral wiring, system control, Trace and external module declarations. The Toy comparison includes three headers. Repeat the comparison with the same defaults.

```bash
# CLEAN and FPGA point to upstream build roots with the default configurations already generated.
for chip in pebble toy; do
  dir="examples/designs/$chip/output/sims/device/$chip/${chip^}DefaultConfig"
  python3 "$FPGA/.fpga/compare.py" "$chip" "$CLEAN/$dir" "$FPGA/$dir"
done
```

## Validation limits

- The [console test](tb_console.sv) instantiates the generated `SystemControl`. It covers TX backpressure, valid and empty RX reads, status snapshots, stalled responses, exit events, ready-flag isolation, illegal accesses and reset. CPU instruction and board regressions remain pending.
- All Toy Verilator warnings come from upstream `RedmuleNative.sv`, including 34 multiple-driver warnings, one combinational loop and width warnings. Vivado also reported undriven RedMulE scheduling signals. Both designs retain upstream Chisel W004 dynamic-index warnings. Functional simulation and synthesis are needed to assess impact.
- Vivado ran `synth_design -rtl -mode out_of_context` on `xcku115-flva1517-2-e`. Elaboration allows only known input-only Trace and Trap observers to remain empty. Synthesis permits no black boxes. Mapping, utilization, timing, placement, routing, DDR integration and Linux boot remain unverified.
- These runs used a cached Buckyball Nix environment, dependency snapshots and separate Mill locks. Cache-specific bbdev Nix arguments and lock paths stayed in the isolated copies. A clean toolchain installation remains untested. See the [commands](README.md).

## Run identifiers

| bbdev task | Pebble | Toy |
|---|---|---|
| Upstream generation | `5ad8b58a73cc46d2c2e62417f4becfde` | `9c7d49cc0d8e797e1a7b9e81eded711e` |
| FPGA generation | `b63b8643dbc3719ea5ee747b0c19a5a9` | `1e3c9defb3b08057b8b3c356aa497a64` |
| Source comparison, SCU and Verilator | `98636da863667eb7589e6b43abf6312c` | `84064435db0ac20d54dc3f6f5b7e1c32` |
| Vivado RTL elaboration | `6b4fe988d8c50e09720e368caec7a8de` | `9ee98678fb59bc44592bd9e13283d84a` |
