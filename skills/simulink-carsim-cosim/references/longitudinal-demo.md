# 跑通第一个纵向车辆模型

这个例子在水平路面上从静止出发，加速跟踪 12 m/s，再制动至接近零速。驾驶员根据目标与实际速度差给出轮端力。车身积分得到的速度回到驾驶员。模型由 MATLAB 和 Simulink 的原生块组成，参数是为教学选取的示例值。

## 运行

从克隆或解压后的仓库根目录执行下列 MATLAB 命令。如果当前目录就是已安装的 skill 文件夹，第一行改为 `addpath(fullfile(pwd,'scripts'))`。

```matlab
addpath(fullfile(pwd,'skills','simulink-carsim-cosim','scripts'))
r = vehicle_longitudinal_demo(tempname);
disp(r.ModelFile)
head(r.Log)
plot(r.Log.time_s,r.Log.reference_mps,'--',r.Log.time_s,r.Log.speed_mps)
xlabel('Time (s)'), ylabel('Speed (m/s)'), legend('Reference','Vehicle')
```

`r.ModelFile` 是生成的 `axletrace_longitudinal.slx` 的完整路径，`r.Log` 是本次仿真直接记录的表。要长期保留模型，可将 `tempname` 换成你选定的新目录。生成器会保护已经存在的同名模型和当前会话里的同名编辑工作。

用 Simulink 打开这个 SLX，展开 **Driver**、**Road loads** 或 **Vehicle body** 可以查看方程。模型工作区保存 `p` 和完整指令 `speedCommand`。按工具栏 **Run** 或在 MATLAB 调用 `sim` 都能重算。以下命令从保存的模型单独运行，无需再调用生成器。

```matlab
load_system(r.ModelFile)
[~,mdl] = fileparts(r.ModelFile);
out = sim(mdl);
disp(out.speed_mps.Data(end))
```

## 模型里有什么

| 子系统 | 原生块表达的关系 |
|---|---|
| Driver | `Fdrive = sat(kp·(vref−v), −4500, 3500)`，单位 N。驱动与制动力均在轮端 |
| Road loads | `Froll = m·g·Crr·sat(v/vSmooth,−1,1)`，`Faero = 0.5·rho·CdA·v·abs(v)`。停车附近的平滑过渡使平路零速滚阻为零 |
| Vehicle body | `dv/dt = (Fdrive−Froll−Faero)/m`，从零积分得到实际速度。顶层局部标签 `vehicle_speed_mps` 将该速度送回驾驶员和道路负载 |

基准取质量 1500 kg、滚阻系数 0.012、空气密度 1.225 kg/m³、风阻面积积 0.65 m²、平滑速度 0.2 m/s 和比例增益 900 N/(m/s)。采用固定步长 0.05 s 的 ode4 求解器和零阶保持指令。模型在 3 s 将目标从 0 切到 12 m/s，18 s 将目标切回 0，到 30 s 结束。

## 自己做一次物理复核

- 在 `r.Log` 中比较 `reference_mps`、`speed_mps`、`drive_N` 与 `road_N`。用 `rolling_N` 和 `aero_N` 分别读取滚阻与气阻。3 s 之前车速、驱动力与两项阻力都应为零。制动开始时驱动力应为负。本例末速按绝对值小于 0.05 m/s 验收，近零区速度渐近衰减。匀速阶段需要正的轮端力抵消路阻，纯比例控制因此保留少量稳态误差。
- 在模型工作区将 `p.mass` 加倍，再从模型运行。保持牵引力上限时，5 s 的车速应低于基准值。另存自己的修改版，方便再次比较。
- 在同一工况上只调整长线，按时间戳逐点比较原版与整理版。若要改物理公式，先列出预期受影响的速度区间，再检查其他区间。

示例用于平路纵向跟速。轮胎滑移、坡道驻车、侧向运动、电池 SOC 和原生 CarSim 求解器需在相应任务中单独建模与验证。
