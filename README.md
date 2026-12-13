# DCS-EW-Core · Non-scripted electronic warfare in DCS

[简体中文](README.zh-CN.md) · [Backend design](docs/BACKEND.md) · [Source and evidence](docs/CODE-PREVIEW.md) · [Publication notice](PUBLICATION-NOTICE.md)

> [!NOTE]
> **This repository is a public preview.** It currently includes selected backend source files, examples and offline tests. The complete runnable EW core is not included.
>
> We are preparing the remaining source files, interface documentation and tests. For each item, we check its origin and redistribution rights and conduct a safety review to remove sensitive or potentially harmful material. **We will publish cleared material in stages.** No release date has been set. See the [publication notice](PUBLICATION-NOTICE.md).

**Non-scripted refers to the outcome.** The development build still uses Lua to organize requests. A separate effect adapter acts on information consumed by the simulator. DCS retains control of subsequent behavior. An identical request can accompany different results, including no observable change.

## Start with the project regressions

Follow [one offline trace](examples/backend_trace.lua), the [three implementation walkthroughs](docs/BACKEND.md) and the [original project cases](tests/project_backend.lua). The trace runs the project modules on synthetic data without DCS.

| Engineering question | Source | Reproducible result |
| --- | --- | --- |
| What if an ID already contains a colon? | [Task identity](src/ewms/task_identity.lua) | Byte lengths distinguish `a:b + c` from `a + b:c`. |
| How do 264 rows fit into 256 slots? | [Snapshot selection](src/ewms/snapshot_selection.lua) | All four current rows survive and eight history rows are omitted. |
| Can an expired request still be decoded? | [One-way intent codec](src/ewms/client_intent_protocol.lua) | The same bytes decode while valid and return `nil` at expiry. |

Run from the repository root with Python and Lupa's Lua 5.1 runtime.

```sh
python -m pip install -r requirements-dev.txt
python tools/run_example.py backend_trace.lua
python tools/check_preview.py
```

## From request to game event

| Stage | Responsibility | Public material |
| --- | --- | --- |
| Request generation | Turn a frame into a snapshot and produce plans | [Lua entry point](src/sensor_api.lua) and [planner](src/ewms/client_auto_tasks.lua) |
| Request ownership | The host manages mission, session and aircraft lifetimes, including expiry and withdrawal | [Implementation notes](docs/BACKEND.md) |
| Simulation effect | The native adapter connects to game perception while preserving downstream DCS processing | Architecture only. The native adapter is excluded. |
| Observation | Record game events independently and check the scenario for prescribed outcomes | Historical R118 case below |

The separate planning example stops at [`backend:submit`](examples/custom_aircraft.lua). The example receives three plans on its first tick and returns `UNAVAILABLE` with `applied=0`. Neither a plan count nor a change in a local snapshot establishes that DCS consumed different information.

**[Read the backend design and implementation boundaries →](docs/BACKEND.md)**

![Prescribed actions and perception-layer architecture](docs/architecture-en.svg)

## What R118 established

During a development trial with electronic attack active, a red R-77 lost its lock on the player, acquired a red F-15C and generated a native DCS HIT event. Scenario review found no script prescribing that retarget or friendly hit. The project interprets the sequence as emergent behavior under the perception-layer effect.

The record establishes the sequence. It lacks an independent measurement isolating the cause of that individual retarget. A HIT does not establish a kill or a general success rate. The public code cannot reproduce that game event.

This repository covers DCS backend architecture and software evidence only. Native implementations, official and third-party files, raw captures and credentials are excluded. Final source licensing remains pending.
