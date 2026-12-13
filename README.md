# DCS-EW-Core · Public preview

[简体中文](README.zh-CN.md) · [Lua API and examples](docs/CODE-PREVIEW.md) · [Publication scope](PUBLICATION-NOTICE.md)

**An offline look at the Lua support code behind the EA-18G project for DCS.** Replay five synthetic snapshots, inspect the output of the planning API and see what happens when the input expires. The example runs without DCS.

> This repository contains selected source files. The aircraft MOD, simulator adapters and perception-effect backend remain outside the preview. There is no installable aircraft here.

## Build a display for your own aircraft project

Start with the **[KITE workshop](docs/BUILD-YOUR-OWN.md)**. Build a standalone Lua panel, change its profile and connect a synthetic host. The exercise covers page turns, power loss, session changes and redraws. The [engineering notes](docs/ENGINEERING.md) explain how the development project handled cockpit surfaces, input readback, game resources, multiplayer state and dependencies that cannot be bundled.

```sh
python -m pip install -r requirements-dev.txt
python tools/build_panel.py
python tools/run_example.py panel_demo.lua
```

The builder runs [17 panel checks](tests/panel.lua) before writing `build/panel.lua`. This local artifact contains just the panel and its profile. The [publication notice](PUBLICATION-NOTICE.md) still applies.

## Run the preview

From the repository root, use Python 3.9+ with the pinned Lupa dependency.

```sh
python -m pip install -r requirements-dev.txt
python tools/check_preview.py --report
```

Open **`preview.html`** locally. Choose **1 s** to see a row with an unknown value, **4 s** to see it disappear and **5 s** to see it return. The page is self-contained and uses the Lua output from your run.

| Example | What to look for |
| --- | --- |
| [Frame replay](examples/frame_replay.lua) | A missing value (`UNKNOWN`) and a missing row (`ABSENT`) have distinct meanings. |
| [Custom aircraft](examples/custom_aircraft.lua) | Three plans on the first tick, zero on the stale tick. Both show `UNAVAILABLE` and zero applied effects. |

The checker verifies [eight original files](SOURCE_PROVENANCE.json) and runs [10 original](tests/developer.lua) and [17 additional](tests/frames.lua) checks. See the [developer guide](docs/CODE-PREVIEW.md) for the Lua entry point, expected output and troubleshooting.

## Why the full project exists

A behavior script can prescribe a particular action. The full project explores what happens when the simulator receives different information and its own systems decide the outcome. EA-18G is the first aircraft application of the separated core. The public modules cover input processing and planning. They stop before game execution.

<details>
<summary>Compare the two approaches in the full project diagram</summary>

![Conceptual comparison of behavior scripting and perception-layer simulation](docs/architecture-en.svg)

</details>

### A historical DCS observation

In the R118 development trial, a red R-77 lost its lock on the player, acquired a red F-15C and generated a native HIT event while electronic attack was active. The scenario review found no script prescribing that retarget or friendly hit.

The project team attributes this interaction to the perception-layer effect. The record establishes the event sequence, but lacks an independent measurement isolating the cause of that individual retarget. The offline examples cannot reproduce R118 or establish a success rate. This observation describes DCS gameplay only.

## Project boundaries

| Area | Status |
| --- | --- |
| Public preview | Lua 5.1 support modules, two replay examples, a panel workshop, regression tests and a local report |
| Full development build | Aircraft displays, runtime integration and simulator effects developed separately. Compatibility with DCS versions, multiplayer and integrity checks cannot be inferred from these tests. |
| Aircraft distribution | Aircraft assets, flight model, CJS content, official DCS files, native binaries, captures and logs are excluded. |

Further publication depends on provenance, redistribution and sensitive-content review. No release date or final source license has been set. See the [publication notice](PUBLICATION-NOTICE.md).
