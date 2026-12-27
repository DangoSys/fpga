# FPGA

将 [Buckyball](https://github.com/DangoSys/buckyball) 适配到 FPGA。
新版开发入口是 [Device FPGA](platforms/device/README.md)，基于上游
[`c4f9dbf`](https://github.com/DangoSys/buckyball/tree/c4f9dbf188e685b4fdb0be697625f57d3d1a01b9)。
需要直接上板时，仍使用原 Arty A7-100T 发布包。两个版本的 RTL、程序和验收结果独立维护。

## 当前平台

| 目标 | 使用方式 | 说明 |
|---|---|---|
| 新版 Toy / Pebble | 原生默认配置生成 `FpgaTop`，通过 AXI4 和控制台对接板级外设 | [生成、检查与综合](platforms/device/README.md)，尚无板级位流 |
| 当前 Toy/Linux UART | 临时 JTAG、UART 加载与 Linux/Gemmini 回归 | [平台](platforms/arty-a7-toy/README.md)、[直接运行](platforms/arty-a7-toy/HARDWARE_TEST.md) |
| 旧 Flash 恢复方案 | 对应 Flash 组合掉电启动 | [版本与流程](platforms/arty-a7-toy/FLASH_BOOT.md)，不能套用当前 UART 位流 |
| Kintex-7 `xc7k160tffg676-2` | 指定器件评估新版 RTL | [K7 综合入口](platforms/xc7k160t/README.md)，未验证容量 |

## 使用已发布的 A7 工程

Windows 进入 `platforms/arty-a7-toy`，替换真实串口和 Vivado 路径：

```powershell
python -m pip install -r host/requirements-hardware.txt
.\run_hardware.ps1 -Port COM5 -Vivado 'D:\Xilinx\2025.1\Vivado\bin\vivado.bat'
```

自动取固定发布包并复用原验证器，无需重建硬件/Linux 或登录服务器；无板可用 `-PrepareOnly`。
重建 A7 时仍按平台的 `UPSTREAM_MANIFEST.json` 提取 `1f3d545`，无需回退新版子模块。
硬件/接口集成来自 [PR #10](https://github.com/DangoSys/fpga/pull/10)，目录整理单独提交。

## 阶段与历史

[history/](history/README.md)按三大阶段整理：**①早期 A7 原型 → ②完整 Toy/Linux
（UART/Flash 与对应验证）→ ③ROB 优化与 PR10 修复**。
旧工程、旧说明和旧证据分类归档；当前源码、运行入口和当前证据保留在平台目录。
报告绑定各自的位流/软件，不能混用不同启动路线、版本的 PPA 与验收结论。
