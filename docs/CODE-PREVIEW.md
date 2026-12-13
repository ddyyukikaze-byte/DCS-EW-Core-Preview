# Source and evidence / 源码与证据范围

[Backend design](BACKEND.md) · [后端实现详解](BACKEND.zh-CN.md) · [Publication notice / 发布说明](../PUBLICATION-NOTICE.md)

## What came from the project / 哪些是工程原件

| Public file / 公开文件 | Origin and changes / 来源与改动 |
| --- | --- |
| [task_identity.lua](../src/ewms/task_identity.lua) | Unchanged project module. / 任务标识模块，保留原始字节。 |
| [client_intent_protocol.lua](../src/ewms/client_intent_protocol.lua) | Unchanged project module. / 单向请求编解码器，保留原始字节。 |
| [snapshot_selection.lua](../src/ewms/snapshot_selection.lua) | Helpers and `M.select` from `src/ewms/es_public_codec.lua` lines 3–4 and 22–37. Standalone header, constants table and module return. / 原文件第 3–4、22–37 行的辅助函数与筛选函数原样提取，单独封装模块头、常量表和返回语句。 |
| [project_backend.lua](../tests/project_backend.lua) | Selected project assertions with a local loader and synthetic data. / 原有回归断言，加上公开版加载器和模拟数据。 |
| [backend_trace.lua](../examples/backend_trace.lua) · [backend_contracts.lua](../tests/backend_contracts.lua) | New offline trace and supplementary assertions. / 为公开版新增的执行示例和补充断言。 |

The first two modules match the original project creation patches and the reviewed source copies byte for byte. The selector is limited to the functions traced to their original project changes. The [manifest](../SOURCE_PROVENANCE.json) records hashes for ten unchanged files and one extraction. For the extraction, `excerpt_sha256` covers the two original ranges concatenated in order, including LF line endings.

前两个模块已与项目首次创建补丁、审阅副本逐字节比对。第三个模块只保留能逐行追溯到项目变更记录的函数。[来源清单](../SOURCE_PROVENANCE.json)记录 10 份未改动文件和 1 份提取文件的哈希。提取片段的 `excerpt_sha256` 按原文件顺序拼接两段内容计算，包含 LF 换行。

## Regression lineage / 测试来源

| Original suite / 原始测试 | What runs here / 公开版实际执行内容 |
| --- | --- |
| `tests/ewms/test_acceptance.lua` | The original delimiter collision case. / 原有分隔符冲突用例。 |
| `tests/synthetic.lua` from the source review / 源码审阅套件 | Local round trip, expiry, trailing fields, duplicates and lifetime bound. / 本地往返、到期、尾随字段、重复记录和有效期上限。 |
| `tests/ewms/test_public_transport.lua` | Original 264-row fixture and capacity assertions. Calls the extracted selector directly, omitting I/O and transport integration. / 原有 264 条记录的输入和容量断言，直接调用筛选函数，不包含传输集成或文件读写。 |

The [checker](../tools/check_preview.py) verifies 11 manifest entries before running 61 Lua checks. [CI](../.github/workflows/preview.yml) uses Lua 5.1 through Lupa on Windows and Linux.

[检查程序](../tools/check_preview.py)先核验 11 项清单，再运行 61 项 Lua 检查。[自动检查](../.github/workflows/preview.yml)在 Windows 和 Linux 上通过 Lupa 使用 Lua 5.1。

| Test group / 测试组 | Checks / 项数 |
| --- | ---: |
| [Public API / 公开入口](../tests/developer.lua) | 10 |
| [Input snapshots / 输入快照](../tests/frames.lua) | 17 |
| [Project cases / 工程回归用例](../tests/project_backend.lua) | 12 |
| [Supplementary contracts / 补充接口检查](../tests/backend_contracts.lua) | 22 |

## Execution boundary / 执行边界

The [backend trace](../examples/backend_trace.lua) exercises the three data modules independently. The separate [aircraft example](../examples/custom_aircraft.lua) calls `fuse → plan → submit` and still reports `UNAVAILABLE`. No test sends messages, loads a game binary or verifies an applied DCS effect.

[后端示例](../examples/backend_trace.lua)独立调用三个数据模块。[飞机示例](../examples/custom_aircraft.lua)走另一条 `fuse → plan → submit` 路径，仍返回 `UNAVAILABLE`。测试不向外发消息、不加载游戏二进制，也不验证 DCS 游戏内效果。

Source history and hashes establish the scope of the comparison. They confer no additional license. / 变更记录和哈希用于说明比对范围，不授予额外许可。
