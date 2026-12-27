# Kintex-7 综合入口

此入口将器件固定为 `xc7k160tffg676-2`，其余流程共用 [Device FPGA](../device/README.md)。
先按该指南生成新版 Toy 或 Pebble 的 RTL，然后从本目录运行以下命令。
`RTL` 指向含有 `FpgaTop.sv` 和 `filelist.f` 的目录。

```bash
vivado -mode batch -source build.tcl -tclargs "$RTL" "$HOME/k7-rtl" 10 rtl
vivado -mode batch -source build.tcl -tclargs "$RTL" "$HOME/k7-synth" 10 synth
```

10 ns 仅用作综合目标。尚未验证 K7 容量、时序、DDR 或引脚，也没有生成位流。
早期 `DigitalTop` 脚本和仿真桩见 [P2E 归档](../../history/legacy-k7-p2e/README.md)。
