# 默认设备迁移核验

2026-12-27，基于 FPGA `6311747` 和 Buckyball `c4f9dbf188e685b4fdb0be697625f57d3d1a01b9`。在 Linux 隔离目录分别对原始上游和应用 [console.patch](console.patch) 的版本调用 bbdev。目标为默认单核配置。未更改 TOML、处理器、计算 Ball 或编译器源码。

| 检查 | PebbleDefaultConfig | ToyDefaultConfig |
|---|---:|---:|
| 两次 Chisel 生成 | 通过 | 通过 |
| 原版 → FPGA 的 `filelist.f` 条目数 | 209 → 203 | 265 → 259 |
| SHA-256 一致的 RTL 及头文件 | 197 | 256 |
| `design.pb` 原版与 FPGA 对比 | 一致 | 一致 |
| Icarus SCU 仿真 | 通过 | 通过 |
| Verilator 5.050 顶层检查 | 0 错误，0 警告 | 0 错误，325 警告 |
| Vivado 2024.1 RTL 展开 | 0 错误，0 严重警告 | 0 错误，0 严重警告 |

[差异清单与摘要 · Pebble](evidence/c4f9dbf/pebble.json) 和 [差异清单与摘要 · Toy](evidence/c4f9dbf/toy.json) 由 [compare.py](compare.py) 生成。两组均新增 `FpgaTop`，移除 7 个仿真文件，变化集中在设备外设连线、系统控制、Trace 和外部模块声明。Toy 的三个头文件也参与比对。用相同默认配置复核时可运行以下命令。

```bash
# CLEAN 和 FPGA 均为上游构建目录的根路径，两个目录内分别生成过默认配置
for chip in pebble toy; do
  dir="examples/designs/$chip/output/sims/device/$chip/${chip^}DefaultConfig"
  python3 "$FPGA/.fpga/compare.py" "$chip" "$CLEAN/$dir" "$FPGA/$dir"
done
```

## 验证边界

- [控制台测试](tb_console.sv) 直接实例化生成的 `SystemControl`，覆盖 TX 背压、RX 有效/空读、状态快照、响应停顿、退出事件、就绪标记隔离、非法访问与复位。未运行 CPU 指令级或板级回归。
- Toy 的 Verilator 警告全部位于上游 `RedmuleNative.sv`，包括 34 项多驱动提示、1 项组合环路提示和位宽警告。Vivado 也报告部分 RedMulE 调度信号缺少驱动。两套生成保留了上游 Chisel W004 动态索引警告。需结合功能仿真和实际综合判断影响。
- Vivado 使用 `xcku115-flva1517-2-e` 与 `synth_design -rtl -mode out_of_context`。仅允许已知且纯输入的追踪与 Trap 观察模块在展开阶段为空。正式综合不豁免黑盒。尚未完成器件映射、资源评估、时序、布局布线、DDR 接入或 Linux 启动。
- 本次使用缓存的 Buckyball Nix 环境、依赖快照和独立 Mill 锁。隔离副本内为使用缓存调整了 bbdev 的 Nix 启动参数与锁路径，未写入通用补丁。未从空缓存完整重装工具链。检测命令见[使用说明](README.md)。

## 复核任务

| bbdev 任务 | Pebble | Toy |
|---|---|---|
| 上游原版生成 | `5ad8b58a73cc46d2c2e62417f4becfde` | `9c7d49cc0d8e797e1a7b9e81eded711e` |
| FPGA 生成 | `b63b8643dbc3719ea5ee747b0c19a5a9` | `1e3c9defb3b08057b8b3c356aa497a64` |
| 源码比对、SCU 与 Verilator | `98636da863667eb7589e6b43abf6312c` | `84064435db0ac20d54dc3f6f5b7e1c32` |
| Vivado RTL 展开 | `6b4fe988d8c50e09720e368caec7a8de` | `9ee98678fb59bc44592bd9e13283d84a` |
