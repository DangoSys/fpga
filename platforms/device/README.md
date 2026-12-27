# Buckyball Device FPGA

本目录跟随 [Buckyball `c4f9dbf`](https://github.com/DangoSys/buckyball/tree/c4f9dbf188e685b4fdb0be697625f57d3d1a01b9)，从 `examples/designs` 的默认配置生成板卡无关的 `FpgaTop`。上游版本由根目录 `thirdparty/buckyball` 的 Git 子模块锁定。

| 目标 | 展开后的主要配置 | 选择建议 |
|---|---|---|
| `toy` | 单核 Rocket、虚拟内存、FPU、Gemmini 16×16、RedMulE 等 8 个 Ball | 延续 Rocket / Gemmini 的系统集成 |
| `pebble` | 单核 Pebble、SMatMul 8×16 等 11 个 Ball | 评估学长的 SMatMul 及配套数据通路 |

本轮完成 RTL 生成及接口检查。可直接烧录的旧版仍见 [Arty A7](../arty-a7-toy/README.md)。新旧版的启动镜像、编译器目标、指令和内存布局需要分别匹配。旧 A7 的 8×8 配置、ROB 补丁、UART 加载器和 Flash 镜像均未套用到新版。

## 生成与检查

在 Linux 上使用 Git、Nix、Bash、Icarus Verilog 和 Verilator。先从 FPGA 仓库根目录创建独立副本。上游 bbdev 要求目录位于当前用户主目录下，请选择不存在且路径不含空格的目录。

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

- `prepare.sh` 核对 Git 版本，在新副本应用 [接口补丁](console.patch)，安装本目录的 bbdev 扩展，只初始化两套设计生成 RTL 所需的依赖。原子模块保持干净。重做时另选新目录。
- `generate` 调用上游 `bbdev_verilator_verilog`，使用 `<设计>/devices/<设计>/configs/<设计名>DefaultConfig.toml`。bbdev 根据配置生成 `design.pb` 并调用原 Chisel 生成流程。
- `check` 用 Icarus 测试实际生成的 `SystemControl`，用 Verilator 检查整个顶层。若另有同提交、同配置、未打补丁且已生成 RTL 的 Buckyball 副本，设置 `REFERENCE_ROOT` 为其绝对路径，可同时核对两份配置与源文件差异。
- `check`、`rtl`、`synth` 由本目录增加的 `bbdev_fpga_check` 运行。每个动作通过 `bbdev_task_status` 轮询，等待上限一小时。失败时看 `bbdev/server.log` 和 `.fpga/build/<设计>/`。补丁副本仅用于 FPGA 生成，原仿真与软件开发请用干净副本。

## Vivado 入口

在上述副本的 Nix 环境中指定实际器件。下例使用 Kintex UltraScale 作 RTL 展开检查。工具不在 PATH 时，把 `VIVADO` 设为可执行文件的绝对路径。

```bash
export FPGA_PART=xcku115-flva1517-2-e
python3 .fpga/run.py toy rtl
export PERIOD_NS=10
python3 .fpga/run.py toy synth
```

将 `toy` 换成 `pebble` 可检查另一设计。`rtl` 调用 `synth_design -rtl`，只做设计展开。`synth` 做独立综合，输出资源、层次、时序报告和 DCP。10 ns 是示例综合目标。两者都不执行布局布线或生成位流。

也可以将整个 RTL 目录复制到 Vivado 主机。保留 `filelist.f`、全部 `.sv`、`.v`、`.svh` 和子目录。上游产物目录仍叫 `BBSimHarness`，顶层为 `FpgaTop`。

```bash
RTL="$PWD/examples/designs/toy/output/sims/device/toy/ToyDefaultConfig/arch/verilog/BBSimHarness"
vivado -mode batch -source .fpga/synth.tcl -tclargs "$RTL" "$FPGA_PART" "$HOME/toy-ooc" 10 synth
```

## 板级接入

[补丁](console.patch) 复用上游 `target.instantiate`、`DeviceTop`、Boot ROM、处理器和全部 Ball。只将仿真 DRAM 换为外部 AXI4 主接口，将 SCU 的 DPI 串口与退出事件引出，保留 Trace 地址检查。原始追踪回调在 FPGA 上禁用。不要导入旧 `dpi_stubs.sv`。

| 端口 | 板级逻辑需提供的连接 |
|---|---|
| `clock`、`reset` | 单时钟、高有效同步复位。等待时钟稳定、DDR 校准及程序加载完成再释放复位 |
| `ddr_*` | AXI4 地址 44 位、数据 128 位、ID 4 位。物理窗口从 `0x80000000` 起共 512 MiB。若控制器使用相对地址，先检查范围再减去基址 |
| `console_tx_*`、`console_rx_*` | 每方向 8 位，`valid && ready` 时传输。外接 UART 或 FIFO。RX 数据在被取走前须保持稳定 |
| `console_exit_*` | `valid` 单周期有效，`bits` 为 32 位退出码，需要外部锁存 |

SCU 从 `0x60000000` 开始，每个 hart 占 `0x40000` 字节。偏移 `0` 写退出码，`0x20000` 写 TX，`0x20004` 读 RX，`0x20005` 读状态，`0x20006` 读写就绪标记。状态位 6 和 5 表示发送端可接收，位 0 表示有输入。空读返回零。

复位后 CPU 从 `0x10000` 开始执行上游 Boot ROM，检查 hart ID 后跳往 `0x80000000`。板级加载器须预先写好匹配的程序。上游 64 MiB 仿真内存模型不决定实际 DDR 容量。选板后还需实现时钟与复位、DDR 控制器、镜像加载、物理串口及引脚约束。详见[验证记录](VALIDATION.md)。
