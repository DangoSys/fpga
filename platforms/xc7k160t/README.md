# Kintex-7 synthesis

This entry point selects `xc7k160tffg676-2` and follows the [Device FPGA workflow](../device/README.md). Generate Toy or Pebble RTL first, then run these commands here. Set `RTL` to the directory containing `FpgaTop.sv` and `filelist.f`.

```bash
vivado -mode batch -source build.tcl -tclargs "$RTL" "$HOME/k7-rtl" 10 rtl
vivado -mode batch -source build.tcl -tclargs "$RTL" "$HOME/k7-synth" 10 synth
```

The synthesis target is 10 ns. Device fit, timing, DDR and pin assignments remain unverified. No bitstream is available. The [P2E archive](../../history/legacy-k7-p2e/README.md) contains the earlier `DigitalTop` script and simulation stubs.
