# 从空面板到自己的飞机页面

[English](BUILD-YOUR-OWN.md) · [中文首页](../README.zh-CN.md) · [完整工程实现笔记](ENGINEERING.zh-CN.md)

本练习制作一架虚构飞机 KITE 的两行信息页。构建产物是一个可单独加载的 Lua 5.1 文件。它接收一帧数据，给出屏幕上应有的文字，以及这一帧需要改写的字段。它没有座舱模型、DCS 注册入口或游戏效果接口。

## 1. 构建并运行

在仓库根目录使用 Python 3.9 或更高版本。构建器先检查 8 份原文件，再用 Lua 5.1 测试面板，通过后才写入 `build/panel.lua`。重复构建会替换这份生成文件。

```sh
python -m pip install -r requirements-dev.txt
python tools/check_preview.py
python tools/build_panel.py
python tools/run_example.py panel_demo.lua
```

看到 `PANEL_CHECKS=17` 和 `PANEL_BUILT=build/panel.lua` 后，对照[示例输入](../examples/panel_demo.lua)看输出。最后一列统计发生变化的字段数。它不测量帧率或实际绘制耗时。

```text
t=1.0 KITE 1/2 | A  UNKNOWN | writes=4
t=1.1 KITE 2/2 | C  UNKNOWN | writes=3
t=1.2 KITE 2/2 | C  UNKNOWN | writes=0
t=1.3   |  | writes=3
t=1.4 KITE 1/2 | A  UNKNOWN | writes=4
t=4.0 KITE 1/1 |  | writes=3
t=0.0 KITE 1/1 |  | writes=4
```

输入顺序是 C、A、B。按字符串标识排序后，第一页显示 A、B，第二页只有 C。翻页时需要更新页码、第一行和第二行，其中第二行必须写入空字符串。若跳过空字符串，B 会残留在 C 下方。按键继续按住时，没有新的按下动作，所以画面不再变化。

## 2. 换成自己的配置

在本地新建 `build/my-panel.json`。先把每页行数改成 3，观察页数变化。

```json
{"title": "FINCH", "rows": 3}
```

```sh
python tools/build_panel.py --profile build/my-panel.json
python tools/run_example.py panel_demo.lua
```

现在首行应显示 `FINCH 1/1` 和 `writes=5`，下一帧翻页仍是 `1/1`、`writes=0`。标题允许 1 至 16 个大写英文字母、数字、空格、下划线或连字符，首字符须为字母或数字。行数为 1 至 8 的整数。配置错误会中止构建，先前的产物仍在，请检查退出状态。

| 你要改什么 | 对应文件 |
| --- | --- |
| 标题、行数 | [默认配置](../workshop/kite.json)或自己的 JSON |
| 按键、翻页、断电、行格式 | [面板逻辑](../workshop/panel.lua) |
| 输入序列、时钟、重生 | [模拟宿主](../examples/panel_demo.lua) |
| 期望行为 | [回归测试](../tests/panel.lua) |
| 生成单文件 | [构建器](../tools/build_panel.py) |

## 3. 自己写宿主

先用默认配置重新构建。在仓库根目录运行下列 Lua 5.1 片段，或者把它放入本地 `examples/my_panel.lua`，再执行 `python tools/run_example.py my_panel.lua`。这个最小宿主只依赖生成的面板，无需加载预览核心。

```lua
local create = assert(loadfile('build/panel.lua'))()
local update = create()
local screen = {}
local function draw(now, power, view)
    local fields, changes = update({
        session = 'flight-1', now = now, powered = power, nextPage = false
    }, view)
    for name, value in pairs(changes) do screen[name] = value end
    return fields
end
local view = {tracks = {A = {distanceStatus = 'UNKNOWN'}}}
assert(draw(0, true, view).line1 == 'A  UNKNOWN')
draw(1, false, nil)
assert(screen.line1 == '' and screen.title == '')
```

- **输入**。每块独立显示面调用一次 `create()`，把返回的函数保留到后续帧。每帧传入非空字符串 `session`、非负有限秒数 `now`、布尔值 `powered` 和 `nextPage`。切换座位或重生时换一个会话标识。时间倒退会重绘，暂停时相同时间不会自动清屏。
- **数据**。通电时提供 `view.tracks`，以字符串 ID 为键，每行有字符串 `distanceStatus`。空表表示没有记录。断电时可传 `nil`。接入公开 Lua 模块时，用 [api.fuse 的返回值](CODE-PREVIEW.md)替代手写的 `view`，每帧仅计算一次。面板本身不计算数据是否过期。
- **输出**。`fields` 是本帧全部字段，`changes` 只含发生变化的字段。键为 `title`、`page` 和 `line1` 至 `lineN`。缺少键表示保留原值，空字符串表示清除。写入失败或屏幕重建时，用完整的 `fields` 重新同步。
- **分工**。数据提供器负责生成快照，页面负责排版，宿主负责写入自有显示面。计划列表可以单独统计，页面切换不应触发后台动作。不要把 `UNKNOWN` 改成零或用上一帧补齐缺失数据。

## 4. 从离线验证过渡到自己的工程

先把示例里的 `screen` 换成自己的文字控件表，保持字段名不变。用固定样例验证字体、换页、熄屏和恢复。再逐一换成自己有权使用的输入与显示接口。记录每次更换前后的字段和画面，出现差异就能定位在哪一层。最后再分别测左、右两块屏幕和新会话。

默认构建只组合面板逻辑与配置，不捆绑原始核心、模型、纹理、SDK 或第三方文件。生成文件也受[发布范围说明](../PUBLICATION-NOTICE.md)约束。公开仓库没有授予通用再分发许可。可用这里的输入输出约定及测试思路独立设计自己的实现。
