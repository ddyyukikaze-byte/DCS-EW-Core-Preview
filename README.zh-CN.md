# DCS-EW-Core · 非脚本式电子战后端

[English](README.md) · [后端实现详解](docs/BACKEND.zh-CN.md) · [源码与证据范围](docs/CODE-PREVIEW.md) · [发布说明](PUBLICATION-NOTICE.md)

> [!NOTE]
> **本仓库目前是公开预览版。** 现已提供部分后端源码、示例和离线测试，尚不包含完整可运行的电子战核心。
>
> 我们仍在整理其余源码、接口文档和测试，逐项核对来源与再分发授权，并进行安全审查，排除敏感或可能带来风险的内容。**通过审查且获准发布的内容将分批公开**，暂未确定具体发布日期。详见[发布说明](PUBLICATION-NOTICE.md)。

**“非脚本式”指最终行为没有被预先写进任务脚本。** 完整开发版仍使用 Lua 组织请求。实际效果通过独立适配层作用于游戏内部消费的感知信息，后续状态如何演化由 DCS 原有系统决定。同一请求可以伴随不同结果，也可能观察不到变化。

## 从真实回归用例读代码

建议先看[一次离线执行](examples/backend_trace.lua)，再读[三个算法的实现说明](docs/BACKEND.zh-CN.md)和[项目原有测试](tests/project_backend.lua)。示例直接调用工程模块，使用合成数据，不需要 DCS。

| 工程问题 | 源码 | 可复核的行为 |
| --- | --- | --- |
| 标识本身含冒号，拼接后如何区分 | [任务标识](src/ewms/task_identity.lua) | 每个字段带字节长度，区分 `a:b + c` 和 `a + b:c` |
| 264 条记录只能保留 256 条 | [快照筛选](src/ewms/snapshot_selection.lua) | 保留全部 4 条当前记录，省略 8 条历史记录 |
| 过期请求是否仍被读入 | [单向请求编解码](src/ewms/client_intent_protocol.lua) | 同一份数据在有效期内可解码，到期时返回 `nil` |

在仓库根目录复核，使用 Python 和 Lupa 内置的 Lua 5.1。

```sh
python -m pip install -r requirements-dev.txt
python tools/run_example.py backend_trace.lua
python tools/check_preview.py
```

## 从请求到游戏事件

| 阶段 | 负责什么 | 公开情况 |
| --- | --- | --- |
| 生成请求 | 将一帧输入整理成快照，再生成计划 | [Lua 入口](src/sensor_api.lua)和[计划模块](src/ewms/client_auto_tasks.lua)可读 |
| 确认请求归属 | 宿主管理任务、会话与机体生命周期，处理过期和撤销 | [实现说明](docs/BACKEND.zh-CN.md) |
| 作用于仿真 | 原生效果适配层连接游戏感知路径，保留 DCS 原有的后续处理 | 公开架构，未发布原生适配器 |
| 观察结果 | 从游戏事件记录后续交互，独立核对是否有脚本指定结果 | 下文的 R118 历史案例 |

另一个示例的分界在 [`backend:submit`](examples/custom_aircraft.lua)。公开示例首帧收到 3 条计划，返回 `UNAVAILABLE`、`applied=0`。计划统计和本地快照变化都无法证明 DCS 收到过新的感知输入。

**[深入阅读后端设计与实现边界 →](docs/BACKEND.zh-CN.md)**

![预设行为与感知层架构对照](docs/architecture-zh.svg)

## R118 记录了什么

完整开发版的一次 DCS 试验中，电子攻击启用期间，红方 R-77 对玩家丢锁，随后转向红方 F-15C，游戏记录了原生 HIT。场景复核没有发现预先指定该次转锁或误击的脚本。项目组将这次交互解释为感知层效果下的涌现行为。

记录可以确认事件顺序。缺少独立测量来单独确定该次转锁的原因，HIT 也不代表击毁或普遍成功率。现有公开代码无法复现这次游戏事件。

本仓库只讨论 DCS 游戏后端的架构和软件证据。原生实现、官方及第三方文件、原始捕获和凭据均未发布。最终源码许可尚未确定。
