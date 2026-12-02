# ![轴迹 AxleTrace · Simulink × CarSim 车辆建模手册](docs/assets/overview.svg)

从一张 Simulink 图、一组方程或一份已有模型里，读出可以带到下一次建模的做法。轴迹关注工程师怎样选元件、怎样连接反馈，以及怎样验证一次化简。车型、标定和工况取自手上的目标任务。

**[在线技术手册 ↗](https://pengyulaider.github.io/simulink-carsim-cosim-skill/)**　·　[建模方法正文](skills/simulink-carsim-cosim/references/vehicle-model-framework.md)　·　[Skill 入口](skills/simulink-carsim-cosim/SKILL.md)

## 从一个信号开始学

拿到参考模型，可以先追一个**挡位信号**。找到状态机的输出后，沿线看它去了仪表、传动比选择器，还是两者都去了。再从传动比追到电机转速和轮端转矩。顺着这两条支路走一遍，就能判断一次换挡有没有参与动力学计算。[信号追踪与传动复核](skills/simulink-carsim-cosim/references/vehicle-model-framework.md#blocks)

| 想学的搭法 | 从哪里看 | 学完能做什么 |
|---|---|---|
| 从参考图认出物理链 | 选一个输出，往回找实际源端口、单位、开关和积分状态 | 说清车速由谁给出，区分目标值、实际反馈与显示值 |
| 把方程放进原生块 | 区分代数运算、积分、标定和带历史的状态转换 | 说明为何选 Gain、Integrator、Lookup Table 或 Stateflow，并指出读者从哪里改参数 |
| 保留布局、缩短长线 | 识别人工分区、配色与测点，核对 Goto/From 的作用域及接收端 | 整理后仍能从任一输入追到原来的源端口 |
| 判断一次修改是否等价 | 固定工况、初态、时间轴，比较连续输出及离散切换时刻 | 分别验收纯改线与物理纠错，解释哪些条件下结果应该改变 |

## 怎么使用这个 skill

将仓库中的整个 `skills/simulink-carsim-cosim/` 文件夹复制到目标项目的 `.agents/skills/` 下。[安装目录内容](skills/simulink-carsim-cosim/SKILL.md)

**学习一种搭法**时，可以这样提问。

```text
使用 $simulink-carsim-cosim，读这份参考模型。请选一个实际输出，
沿线讲清元件为什么这样选、上下游怎么接、换到另一辆车时要重新确定什么，
最后给出能核对这项做法的办法。
```

**应用到自己的模型**时，指出目标和改动范围。例如，请保留当前分区、颜色和测点，只整理跨区长线，并对齐同一工况的信号验收。[化简与验收](skills/simulink-carsim-cosim/references/vehicle-model-framework.md#simplify)

## 按任务深入

- 看不清标定怎么进模型，先读原生查表、断点和数据有效域的选取方法。[元件与信号](skills/simulink-carsim-cosim/references/vehicle-model-framework.md#blocks)
- 目标工程使用 CarSim 时，从该工程的原生接口查单位、坐标、采样与实际反馈。[建模与接口](skills/simulink-carsim-cosim/references/modeling-and-interface.md)
- 用户点 Run 的结果与预期不符时，从同一个入口查命令、状态和日志。[调试与回归](skills/simulink-carsim-cosim/references/debugging-and-validation.md)
- 需要移交实际模型时，核对依赖、入口和同版本复算。[交付方法](skills/simulink-carsim-cosim/references/packaging.md)

[验证记录](VERIFICATION.md) · [一手资料](skills/simulink-carsim-cosim/references/sources.md) · [MIT 许可证](LICENSE)
