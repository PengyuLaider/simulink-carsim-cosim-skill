# 建模方法手册的验证

## 2026-12-02 · 方法学习与应用

| 核查对象 | 实际检查与结果 |
|---|---|
| 学习类请求 | 独立试用者收到一段关于二维查表和车速反馈线的描述，给出了选块依据、断点与越界检查、Goto/From 寻源步骤，并指出需要原图确认的细节。试用只读取方法文档 |
| 安装完整性 | 在临时目录单独复制 skill 后，核对了文档链接、通用工具、图标和调用名。官方格式校验通过 |
| 网页与仓库 | 在线与离线模式的无浏览器 DOM 检查通过，涵盖章节直达、键盘切换、复制提问和手动复制回退。另用离线排版工具检查了 1366、390、320 px 宽度 |
| 通用工具及包内资源 | Python 的 23 项指纹和资源测试全部通过 |

Python 3.10 或更新版本可从仓库根目录运行以下测试。

```text
python -m unittest discover -s tests -v
```

如需检查只读的 Simulink 模型清点工具，可在 MATLAB 中从仓库根目录运行 `addpath('tests'); run_matlab_helper_test`。该测试使用隔离的临时模型检查读取行为。具体车型的性能与 CarSim 接口按各自目标工程验证。

[建模方法正文](skills/simulink-carsim-cosim/references/vehicle-model-framework.md) · [原生接口检查方法](skills/simulink-carsim-cosim/references/modeling-and-interface.md)
