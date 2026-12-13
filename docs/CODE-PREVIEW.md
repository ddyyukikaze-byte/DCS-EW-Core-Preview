# Source and evidence / 源码与证据范围

[Backend design](BACKEND.md) · [后端实现详解](BACKEND.zh-CN.md) · [Publication notice / 发布说明](../PUBLICATION-NOTICE.md)

## Public call graph / 公开代码调用关系

```text
examples/custom_aircraft.lua  tick(now)
  sensors:read(now)           synthetic input
  api.fuse(...)               src/ewms/client_sensor_fusion.lua
  api.plan(...)               src/ewms/client_auto_tasks.lua
  backend:submit(tasks)       local stub → UNAVAILABLE
```

[`src/sensor_api.lua`](../src/sensor_api.lua) exports two functions. [`fuse`](../src/ewms/client_sensor_fusion.lua) returns an in-process snapshot. [`plan`](../src/ewms/client_auto_tasks.lua) produces a Lua array. The [example](../examples/custom_aircraft.lua) owns both the provider and the stub. No native function is invoked by this path.

[入口](../src/sensor_api.lua)只导出两个函数。`fuse` 返回进程内快照，`plan` 返回 Lua 数组。数据源和模拟后台都定义在[示例文件](../examples/custom_aircraft.lua)内。这条调用链没有调用任何原生效果函数。

| Snapshot / 快照 | Planned / 计划 | Requested / 提交给示例 | Status / 状态 | Applied / 执行 |
| --- | ---: | ---: | --- | ---: |
| First / 首帧 | 3 | 3 | `UNAVAILABLE` | 0 |
| Stale / 过期 | 0 | 0 | `UNAVAILABLE` | 0 |

## What the checks establish / 离线检查能证明什么

| Evidence / 证据 | Scope / 范围 |
| --- | --- |
| [Source manifest](../SOURCE_PROVENANCE.json) | SHA-256 of eight original files. Byte identity alone cannot establish authorship. / 8 份原始文件的字节一致性，不能单独证明权属。 |
| [Developer checks](../tests/developer.lua) | Ten assertions on the public entry point and synthetic example. / 10 项公开接口与模拟示例检查。 |
| [Snapshot checks](../tests/frames.lua) | Seventeen assertions on input validation, expiry and state isolation. / 17 项输入、过期与状态隔离检查。 |
| [Boundary checks](../tests/backend_boundary.lua) | Ten assertions on the abstract counterexample and the unavailable stub. / 10 项抽象对照与后台占位检查。 |

[CI](../.github/workflows/preview.yml) runs [the checker](../tools/check_preview.py) with Lua 5.1 through the pinned Lupa dependency on Windows and Linux. The tests have no game connection. They cannot establish an applied DCS effect, multiplayer behavior or causation in R118.

[自动检查](../.github/workflows/preview.yml)在 Windows 和 Linux 上通过固定版本的 Lupa 运行 Lua 5.1。测试不连接游戏，无法证明 DCS 效果已经施加、多人联机可用或 R118 的单次因果关系。
