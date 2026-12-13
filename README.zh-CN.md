# DCS-EW-Core · 公开预览

[English](README.md) · [Lua 接口与示例](docs/CODE-PREVIEW.md) · [发布范围](PUBLICATION-NOTICE.md)

**这里可以离线运行 DCS EA-18G 项目中的部分 Lua 支撑代码。** 用五帧模拟数据观察一条记录如何出现、过期和恢复，再看输入过期后，计划列表发生了什么变化。运行示例无需安装 DCS。

> 本仓库只提供选定的源码。飞机 MOD、游戏适配器和感知效果后台仍未公开，仓库内没有可安装的飞机包。

## 给自己的飞机项目做一个显示页

从 **[KITE 动手教程](docs/BUILD-YOUR-OWN.zh-CN.md)** 开始，构建单文件 Lua 面板，修改机型配置，再接入模拟宿主。练习覆盖翻页、断电、换座和重绘。[完整工程实现笔记](docs/ENGINEERING.zh-CN.md)介绍座舱渲染、输入回读、游戏资源、多人状态，以及无法随包提供的依赖怎样用自有实现替代。

```sh
python -m pip install -r requirements-dev.txt
python tools/build_panel.py
python tools/run_example.py panel_demo.lua
```

构建器先运行 [17 项面板检查](tests/panel.lua)，通过后生成 `build/panel.lua`。该文件只包含面板和配置，仍适用[发布范围说明](PUBLICATION-NOTICE.md)。

## 运行预览

在仓库根目录使用 Python 3.9 或更高版本，执行以下命令。

```sh
python -m pip install -r requirements-dev.txt
python tools/check_preview.py --report
```

双击打开生成的 **`preview.html`**。选择 **1 秒**，记录存在但数值未知。切到 **4 秒**，记录已过期。再看 **5 秒**，新数据让记录重新出现。页面使用本次 Lua 运行结果，生成后可离线打开。

| 示例 | 可以观察到什么 |
| --- | --- |
| [逐帧回放](examples/frame_replay.lua) | 区分字段未知（`UNKNOWN`）与整条记录缺失（`ABSENT`）。 |
| [自定义飞机](examples/custom_aircraft.lua) | 首帧有 3 条计划，输入过期后降为 0。两帧的后台都显示 `UNAVAILABLE`，实际执行数均为 0。 |

检查程序会校验 [8 份原始文件](SOURCE_PROVENANCE.json)，运行[原有 10 项检查](tests/developer.lua)和[新增 17 项检查](tests/frames.lua)。Lua 调用方法、预期输出和常见问题见[开发者指南](docs/CODE-PREVIEW.md)。

## 完整项目在研究什么

行为脚本可以预先指定一个动作。完整项目探索另一种机制，改变仿真系统收到的信息，让 DCS 原有逻辑决定后续行为。EA-18G 是核心分离后的首个飞机应用。公开模块负责处理输入和生成计划，到此为止，执行环节留在完整开发版中。

<details>
<summary>展开查看完整项目的两种机制对照图</summary>

![行为脚本与感知层仿真的概念对照](docs/architecture-zh.svg)

</details>

### 开发版中观察到的一次游戏交互

R118 试验中，电子攻击启用期间，红方 R-77 对玩家飞机丢锁，随后转向红方 F-15C，DCS 记录了原生 HIT 事件。场景复核未发现指定这次转锁或友军误击的脚本。

项目组将这次交互归因于感知层效果。现有记录可以确认事件顺序，但缺少独立测量来单独确定这次转锁的原因。公开示例无法复现 R118，也不能据此推算成功率。这里描述的仅是 DCS 游戏行为。

## 各部分进展

| 范围 | 状态 |
| --- | --- |
| 公开预览 | Lua 5.1 支撑模块、两个回放示例、面板构建教程、回归测试和本地报告 |
| 完整开发版 | 座舱显示、运行时集成与游戏内效果单独开发。离线检查不能证明 DCS 版本兼容、多人联机或完整性检测结果。 |
| 飞机分发 | 本仓库不含飞机资产、飞模、CJS 内容、DCS 官方文件、原生二进制、录屏或原始日志。 |

后续文件须完成来源、再分发授权和敏感内容审查。发布日期与最终源码许可证均未确定，详见[发布范围说明](PUBLICATION-NOTICE.md)。
