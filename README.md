# DCS-EW-Core — Project Preview

**Perception-layer electronic warfare simulation for DCS.**

[简体中文](README.zh-CN.md) · [Publication scope](PUBLICATION-NOTICE.md)

> Source code, interface documentation and tests are still being organized, checked for redistribution rights and reviewed to remove sensitive or potentially dangerous information. Necessary files will be added in stages once those checks are complete. This preview contains selected Lua support components, a synthetic example, offline checks, project descriptions and conceptual diagrams; it is not a complete runnable EW core or an installable aircraft MOD. No source-code release date is committed.

## The main contribution

The full development project applies simulated electronic attack to the information processed by the game. Existing DCS systems then continue target selection, tracking, guidance and other behavior using the available information. This separation reduces dependence on writing a preset behavior response for every intended EW result.

A behavior-script example tells an AI which action to perform. The perception-layer design changes the information available to the simulator, leaving downstream behavior to its native systems. This is a conceptual comparison, not a claim that every community EW mod uses the same mechanism.

![Behavior-script and perception-layer EW comparison](docs/architecture-en.svg)

## Project and release status

- **Full development build:** perception-layer effects and native downstream interactions have been exercised in DCS. This does not establish correctness across all versions, targets or multiplayer configurations.
- **Architecture:** the EW core has been separated from its first aircraft application, EA-18G. Modular boundaries support separate maintenance; complete cross-aircraft integration is not being promised in this preview.
- **Supporting avionics:** RWR/ES information handling, sensor fusion and automated management support the aircraft workflow. Sensor fusion is not presented as unique to this project or its principal contribution.
- **This distribution:** selected Lua support modules, a synthetic example and offline checks are now available. See the [source preview and run instructions](docs/CODE-PREVIEW.md). The actual perception-effect backend is not included; additional files remain under review.

## Observed game interaction

During the continuous-electronic-attack R118 trial, a red R-77 lost lock on the player aircraft while electronic attack was enabled, acquired a red F-15C and produced a native HIT. Review of the scenario found no script prescribing that retarget or friendly hit. The project's in-game validation identifies this as emergent friendly fire caused by effective perception-layer electronic attack. The EW core changed the information available to the game; native DCS logic then produced the retargeting and friendly hit without a prescribed behavior script. This demonstrates the core's engineering value: enabling dynamic game interactions by acting on perception, rather than specifying the final behavior. This is a DCS observation, not a claim about real weapons.

## What will be added

After reviewing provenance, redistribution rights, and sensitive or potentially dangerous information, additional source files, interface explanations, synthetic-data examples, tests and compatibility notes will be added in stages. The objective is a developer entry point that explains what the released components do, how to run their examples and which game adapters remain unavailable. Publication of additional files remains pending review.

EA-18G is the first aircraft application. A downloadable MOD must wait for separation of CJS and other restricted content. No CJS assets, DCS official files, native game adapters, binaries, raw logs or gameplay recordings are included here. The final source-code license remains undecided.

All capabilities describe DCS gameplay simulation, not validated real electronic-warfare systems. See [publication scope and rights](PUBLICATION-NOTICE.md).
