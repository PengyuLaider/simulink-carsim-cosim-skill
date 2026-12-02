# 维护轴迹的 GitHub 首页与技术手册

这个仓库包含可安装的车辆建模 skill、GitHub 首页和支持离线使用的技术手册。

| 需要改哪里 | 文件 | 检查方法 |
|---|---|---|
| 首页介绍、安装命令和入口 | [README](README.md) 与[封面](docs/assets/overview.svg) | 从首页可进入两条路线，复制命令能生成 SLX |
| 在线及离线手册 | [展示页](docs/index.html) 和同目录下的 assets | 线上文档链接进入仓库，离线打开时链接指向解压内容 |
| 技能发现与调用 | [SKILL.md](skills/simulink-carsim-cosim/SKILL.md) 与 [openai.yaml](skills/simulink-carsim-cosim/agents/openai.yaml) | 只复制 skill 文件夹后仍能找到使用说明、脚本和图标 |
| 示例曲线 | [模型生成器](skills/simulink-carsim-cosim/scripts/vehicle_longitudinal_demo.m)、[运行数据](docs/assets/longitudinal-run.csv)与[曲线](docs/assets/longitudinal-response.svg) | 用模型输出重新核对时间轴、单位、峰值和停车段 |

## 更新一次示例

从仓库根目录运行示例，用 `writetable(r.Log,'docs/assets/longitudinal-run.csv')` 导出本次真实输出，再运行 `python tools/render_response.py` 用这份 CSV 重画曲线。示例参数或求解步长变化时，一并更新图注、首页数值和验证记录。六阶段手册、复制按钮与离线文档链接均使用本仓库内的静态资源。

## 发布位置

GitHub 首页读取默认分支的 README。技术手册使用 GitHub Pages 的 `main /docs` 发布源。核对主页和 CSV 可访问，再将公开地址填入仓库 About 的 Website。发布依据见 [GitHub Pages 文档](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)。

品牌采用「轴迹 AxleTrace」署名，正文标题为「Simulink × CarSim 车辆建模手册」。工程图使用深墨绿、米白与信号橙，速度图用实线和虚线同时区分实际值和指令。
