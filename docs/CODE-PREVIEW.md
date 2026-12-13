# Offline developer guide / 离线开发指南

[English overview](../README.md) · [中文首页](../README.zh-CN.md) · [Publication notice / 发布说明](../PUBLICATION-NOTICE.md)

Build a standalone panel with a synthetic host in the [KITE workshop](BUILD-YOUR-OWN.md). See the [engineering notes](ENGINEERING.md) for the development build.

用[面板教程](BUILD-YOUR-OWN.zh-CN.md)构建独立面板并接入模拟宿主。完整开发版的模块分工与验收过程见[工程笔记](ENGINEERING.zh-CN.md)。

## Run / 运行

Use Python 3.9+ and the Lua 5.1 runtime in `lupa==2.8`. Run these commands from the repository root. Only dependency installation needs network access if the package is not cached.

使用 Python 3.9 及以上版本和 `lupa==2.8` 内置的 Lua 5.1。在仓库根目录执行下列命令。依赖安装完成后可断网运行，无需 DCS 或 SDK。

```sh
python -m pip install -r requirements-dev.txt
python tools/check_preview.py --report
```

Open `preview.html` in a browser with JavaScript enabled. Each run with `--report` replaces the local page. Omit the flag for console checks only. The two examples use separate datasets.

用启用 JavaScript 的浏览器打开 `preview.html`。带 `--report` 运行会重新生成本地页面，省略该参数只运行控制台检查。页面上方的回放和下方的飞机示例使用两组独立数据。

| Output / 输出 | Meaning / 含义 |
| --- | --- |
| `PROVENANCE_OK=8` | Original bytes match the manifest / 8 份原文件的字节与清单一致 |
| `DEVELOPER_CHECKS=10` | Original example checks passed / 原示例检查通过 |
| `FRAME_CHECKS=17` | Snapshot, invalid input and isolation checks passed / 快照、无效输入与状态隔离检查通过 |
| `PREVIEW_CHECKS_PASSED` | All requested checks completed / 本次检查全部完成 |

To run one example independently / 单独运行某个示例

```sh
python tools/run_example.py frame_replay.lua
python tools/run_example.py custom_aircraft.lua
```

## Lua entry point / Lua 入口

The [entry point](../src/sensor_api.lua) loads [snapshot processing](../src/ewms/client_sensor_fusion.lua), its [utility module](../src/ea_management/util.lua) and the [planner](../src/ewms/client_auto_tasks.lua). It needs the repository root as the working directory for the paths below. Use trusted Lua files only. The runner executes code directly.

[入口文件](../src/sensor_api.lua)加载快照处理、工具函数和计划生成模块。以下路径相对于仓库根目录。运行器直接执行 Lua 代码，请只运行可信文件。

```lua
local api = assert(loadfile('src/sensor_api.lua'))('src/')
local frame = {tracks = {{targetId = 'ROW_A', time = 1}}}
local view = api.fuse(frame, 1, 'DEMO')
assert(view.tracks.ROW_A.distanceStatus == 'UNKNOWN')
assert(view.tracks.ROW_A.distance == nil)
assert(#api.plan(view) == 0)
local later = api.fuse(frame, 4, 'DEMO')
assert(later.tracks.ROW_A == nil)
```

| Call / 调用 | Input and return value / 输入与返回值 |
| --- | --- |
| `api.fuse(frame, now, ownId)` | A table, a finite numeric time and a nonempty string ID. Returns a new snapshot. / 传入表、有限数值时间和非空字符串标识，返回一份新快照。 |
| `view.tracks[id]` | Look up a row by string key. A missing row is `nil`. / 用字符串键查找记录，记录不存在时返回 `nil`。 |
| `api.plan(view)` | Returns a Lua array of plans. Use `#` to count entries. / 返回计划数组，可用 `#` 统计条数。 |

Supply dense Lua arrays for input lists. Keep each row's original timestamp when replaying it. `now` and `time` use the same clock in seconds. The [five-frame example](../examples/frame_replay.lua) labels a missing row `ABSENT` in the UI. The API itself returns `nil` for that key. A present row with an unknown value must not be displayed as zero.

输入列表使用从 1 开始的连续数组。回放旧记录时保留原时间戳，`now` 与 `time` 使用同一时钟，单位为秒。[五帧示例](../examples/frame_replay.lua)用 `ABSENT` 表示缺失记录，这是界面标签，接口本身对该键返回 `nil`。记录存在时，未知数值应保留为空，避免显示成零。

The [custom aircraft example](../examples/custom_aircraft.lua) supplies its own unavailable backend. The result field `effects` belongs to that example. The public API exposes only `fuse` and `plan`.

[自定义飞机示例](../examples/custom_aircraft.lua)自行提供了始终不可用的模拟后台。返回值中的 `effects` 由示例生成，公开 API 只导出 `fuse` 和 `plan`。

```text
CUSTOM_AIRCRAFT tasks=3 range=20000 backend=UNAVAILABLE applied=0
CUSTOM_AIRCRAFT stale_tasks=0
```

## Troubleshooting / 常见问题

- **`No module named lupa`** — Install dependencies with the same Python interpreter that runs the checks. / 用执行检查的同一个 Python 解释器安装依赖。
- **`SHA-256 mismatch`** — Inspect local edits and `git ls-files --eol`. Older Windows checkouts may have converted LF to CRLF. Compare against a fresh checkout before modifying any files. / 先检查本地改动和换行符。旧版 Windows 工作副本可能把 LF 改成 CRLF，可用全新检出的副本对比。
- **`UNAVAILABLE`** — Expected for both ticks. There is no simulator connection to configure. / 两帧都应显示该状态，无需配置游戏连接。

[Source provenance](../SOURCE_PROVENANCE.json) covers the eight copied files. The new replay, report and extra checks are preview tools outside that original set. A matching digest verifies bytes only. It cannot establish authorship, redistribution rights, DCS compatibility or gameplay effects.

[来源清单](../SOURCE_PROVENANCE.json)记录了 8 份复制文件。新增回放、报告与额外检查属于预览工具，未计入原文件清单。哈希一致仅说明字节一致，无法证明著作权、再分发授权、DCS 兼容性或游戏效果。
