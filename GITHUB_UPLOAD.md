# 维护轴迹的 GitHub 首页与技术手册

新的内容从一项可复用的建模决定开始。先在来源材料里弄清做法，再用一般性的变量和条件解释它。车型参数、工程文件和运行结果由各自的项目维护。

| 位置 | 维护内容 | 复核 |
|---|---|---|
| [建模方法正文](skills/simulink-carsim-cosim/references/vehicle-model-framework.md) | 怎么选元件，信号怎么接，什么条件下适用 | 换一种车型或实现，读者能否依据这条方法重新做判断 |
| [Skill 入口](skills/simulink-carsim-cosim/SKILL.md) 与 [调用信息](skills/simulink-carsim-cosim/agents/openai.yaml) | 区分学习方法、搭建指定模型、联仿三种任务 | “学这种搭法”的调用应以方法说明结束 |
| [GitHub 首页](README.md) 与 [展示页](docs/index.html) | 用少量可核对的例子解释方法，链接到同一份手册 | 线上链接指向仓库，离线链接指向解压内容 |

GitHub Pages 从默认分支 `main` 的 `/docs` 发布。品牌署名为「轴迹 AxleTrace」，正文标题为「Simulink × CarSim 车辆建模手册」。更新内容后复查公开页面、章节导航和使用提示。[GitHub Pages 文档](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)
