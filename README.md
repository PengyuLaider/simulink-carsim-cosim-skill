# ![轴迹 AxleTrace · Simulink × CarSim 车辆建模手册](docs/assets/overview.svg)

用 MATLAB 和 Simulink 搭建可编辑的车辆模型，从一段纵向跟速工况检查轮端力、路阻与实际车速。需要更完整的车辆动力学时，通过原生接口将控制器接到 CarSim。

**[在线技术手册 ↗](https://pengyulaider.github.io/simulink-carsim-cosim-skill/)**　·　[运行第一个模型](skills/simulink-carsim-cosim/references/longitudinal-demo.md)　·　[安装与调用](#安装与调用)　·　[验证记录](VERIFICATION.md)

## 先选建模路线

| 手里的问题 | 在模型里怎么做 | 从这里开始 |
|---|---|---|
| 已有速度工况，想算阻力、轮端需求或能耗 | 把车速作为输入，保留原始时间轴，沿车轮、电机、电池核对力、功率和能量 | [整车建模框架](skills/simulink-carsim-cosim/references/vehicle-model-framework.md) |
| 想看车辆能否跟上驾驶员的指令 | 从实际轮端力积分得到车速，再反馈给驾驶员。自带示例可直接生成 SLX | [纵向跟速示例](skills/simulink-carsim-cosim/references/longitudinal-demo.md) |
| 要验证 CarSim 中的制动、转向或轨迹控制 | 让原生车辆求解器提供状态，先用有界输入核对通道、单位、方向和时间戳，再闭环 | [原生接口手册](skills/simulink-carsim-cosim/references/modeling-and-interface.md) |
| 模型已经能跑，想减少长线和交付文件 | 保留已有分区与配色，把等价改线、物理纠错分开验收，再从新目录复跑 | [化简与交接](skills/simulink-carsim-cosim/references/vehicle-model-framework.md#simplify) |

## 跑一次纵向跟速

在仓库根目录执行这两行。这个例子只需 MATLAB 和 Simulink。

```matlab
addpath(fullfile(pwd,'skills','simulink-carsim-cosim','scripts'))
r = vehicle_longitudinal_demo(tempname);
```

`r.ModelFile` 指向新生成的 **axletrace_longitudinal.slx**。打开模型、双击 **Road loads** 就能看到滚阻和气阻方程。**Vehicle body** 将净轮端力除以质量并积分得到车速。**Driver** 用实际车速闭合反馈。参数和工况保存在模型工作区，单独打开生成的 SLX 也能运行。

![R2024b 原生 Simulink 仿真。虚线为目标速度，实线为实际速度，3 秒加速，18 秒起制动。](docs/assets/longitudinal-response.svg)

本次 R2024b 仿真记录了 601 个采样点。目标在 3 s 升至 12 m/s，实际峰值为 11.739 m/s。比例驾驶员需要保留少量速度差来产生抵消路阻的驱动力。18 s 后开始制动，到 30 s 车速为 0.000268 m/s。[原始信号 CSV](docs/assets/longitudinal-run.csv) · [模型方程、单位与参数](skills/simulink-carsim-cosim/references/longitudinal-demo.md)

## 安装与调用

把 [simulink-carsim-cosim](skills/simulink-carsim-cosim/SKILL.md) 所在的**整个文件夹**复制到项目里的 `.agents/skills/`。安装后应能看到 `.agents/skills/simulink-carsim-cosim/SKILL.md` 及同级的 `references/`、`scripts/`、`assets/` 和 `agents/`。

```text
使用 $simulink-carsim-cosim，帮我整理已有整车模型。保留配色和完整工况，
用原生块展开关键方程。先比较改线前后的实际车速和轮端力，
再单独修正停车滚阻，最后给我一个能从新目录启动的版本。
```

对接 CarSim 时，提供本机可运行的厂商示例或项目入口，以及采用的车型和导入导出配置。车辆数据和求解器由使用者的合法安装提供。此包的纵向示例使用 Simulink 原生车身模型。

## 调试与复核

- 遇到“点 Run 却只读了旧结果”，从原入口核对仿真停止时间、工况标识及车辆反馈。[故障复现与同版本回归](skills/simulink-carsim-cosim/references/debugging-and-validation.md)
- 要盘点模型，`model_inventory.m` 可以读取已加载、已停止的模型及可解析的 S-Function 信息。[清点工具](skills/simulink-carsim-cosim/scripts/model_inventory.m)
- 要换电脑运行，`fingerprint.py` 可以核对选定源码和数据是否发生增删改。[迁移与交付](skills/simulink-carsim-cosim/references/packaging.md)
- 要复验这个仓库，运行 `python -m unittest discover -s tests -v`。在 MATLAB 中运行 `addpath('tests'); run_matlab_helper_test; run_vehicle_demo_test`。[验证记录与范围](VERIFICATION.md)

轴迹 AxleTrace 是独立的开源工程手册。仓库原创代码与文档采用 [MIT 许可证](LICENSE)。MATLAB、Simulink、CarSim 及第三方车辆数据按各自许可使用。[一手资料](skills/simulink-carsim-cosim/references/sources.md)
