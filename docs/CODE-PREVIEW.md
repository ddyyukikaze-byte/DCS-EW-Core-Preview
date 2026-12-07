# Selected source preview / 部分源码预览

These are selected Lua support components from the separated EW package, published with a synthetic aircraft example and offline checks. They are inspectable source, not the actual perception-effect backend and not an installer. Game-specific task identifiers and distances are gameplay rules, not real EW parameters.

以下是从已分离电子战包选出的 Lua 支撑组件，附模拟飞机示例和离线检查。它们提供可检查源码，不包含实际感知效果后台，也不是安装包。任务编号和距离是游戏规则，不代表现实电子战参数。

| File | Purpose / 用途 |
|---|---|
| `src/ewms/client_sensor_fusion.lua` | Processes explicitly associated, timestamped observations; rejects stale inputs / 处理已关联且带时间戳的观测，拒绝过期输入 |
| `src/ewms/client_auto_tasks.lua` | Produces game task plans from supplied state / 从输入状态生成游戏任务计划 |
| `src/ea_management/util.lua` | Standalone utility dependency / 独立工具依赖 |
| `src/sensor_api.lua` | Thin entry for the two supporting modules / 两个支撑模块的简单入口 |
| `examples/custom_aircraft.lua` | Synthetic provider and deliberately unavailable backend / 模拟输入与明确不可用的后台 |
| `tests/developer.lua` | Ten software checks / 十项软件检查 |

From the repository root / 在仓库根目录运行：

```sh
python -m pip install -r requirements-dev.txt
python tools/check_preview.py
python tools/run_example.py custom_aircraft.lua
```

Requires Python 3.9+ and separately installed `lupa==2.8` (its embedded Lua 5.1 runtime). Lupa is an external development dependency; its source or binaries are not bundled. No DCS installation or SDK is required.

需要 Python 3.9+ 和单独安装的 `lupa==2.8`（内含 Lua 5.1 运行时）。Lupa 为外部开发依赖，本仓库不打包其源码或二进制；无需 DCS 或 SDK。

Expected output includes `DEVELOPER_CHECKS=10`, `PREVIEW_CHECKS_PASSED`, `tasks=3 range=20000 backend=UNAVAILABLE applied=0` and `stale_tasks=0`. Checks cover associated measurements, represented support requests, stale-state withdrawal and the absence of fabricated effect receipts. They do not validate DCS perception effects, multiplayer operation or integrity checks.

预期输出包含上述标记。检查覆盖关联观测、支援请求、过期状态撤回和不伪造效果回执；不证明 DCS 感知效果、多人运行或完整性检测通过。

Selected copied files retain their original bytes; see [provenance](../SOURCE_PROVENANCE.json) for SHA-256 hashes. Review found no exact match against the previously recorded CJS/official reference hashes and no identified native calls or credentials in this selection. These checks are not independent proof of authorship. Final source licensing remains pending; no open-source license has been selected.

所选复制文件保持原始字节，SHA-256 见来源清单。本次选取未命中既有 CJS/官方文件参考哈希，未识别出原生调用或凭据；这些检查不构成独立的著作权证明。最终源码许可证仍待确定，尚未选定开源许可证。
