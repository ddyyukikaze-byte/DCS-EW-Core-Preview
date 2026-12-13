# How DCS retains control of the outcome

[简体中文](BACKEND.zh-CN.md) · [Overview](../README.md) · [Public call graph](CODE-PREVIEW.md)

The request producer describes intent for the current frame. The effect adapter acts on information consumed by the game. DCS advances the simulation. An independent record establishes what happened. The names below describe responsibilities, not callable DCS APIs.

## 1. Two different consumers

| Data | Consumer | Direct consequence of a change |
| --- | --- | --- |
| [Public Lua snapshot](../src/ewms/client_sensor_fusion.lua) | The project's planner | Which requests can be produced |
| Game perception information in the development build | Existing DCS simulation systems | Information available for the next simulation update |
| Event record | Offline review | Which conclusions a developer can substantiate |

Expiring a row in the public example changes a local snapshot and its plans. That operation writes nothing to DCS. The second row is the critical distinction. A change must reach information consumed by the simulator before it can influence downstream behavior through this path.

```text
Public code
  synthetic data → fuse → plan → submit → UNAVAILABLE

Development architecture
  request producer → host validation → native effect adapter
                                              ↓
                                 information available to DCS
                                              ↓
                                   existing simulation update
                                              ↓
                                   native events → review
```

## 2. Lifetime of a request

These responsibilities come from development records across different builds. The single-process and separated paths do not constitute one end-to-end multiplayer acceptance run.

1. **Produce a plan.** The [entry module](../src/sensor_api.lua) separates snapshot processing from planning. Each [example tick](../examples/custom_aircraft.lua) builds a snapshot before calling `plan`. A plan is a candidate request. The public entry point omits the full project's power, game resource and thermal management.
2. **Establish ownership.** The host distinguishes mission, aircraft instance and connection. A reconnect can preserve the same aircraft's history. A respawn creates a new instance even when the name is reused. These distinctions prevent both resets on reconnect and inherited requests after respawn.
3. **Update or withdraw.** Requests expire. A later frame may refresh a current request. Old requests must not persist indefinitely after updates stop. During a connection change, the host resolves the old binding before accepting the new one. An unconfirmed withdrawal remains uncertain. An empty local list cannot establish remote cleanup.
4. **Hand off execution.** A single-process build hands off locally. A separated build delegates execution to the host. Receipt, acceptance and an actual effect are different events in both paths. The development design keeps private execution statistics separate from information available to the requesting side.
5. **Leave downstream behavior to DCS.** The adapter acts on game perception inputs. Existing systems advance with their current world state, history and available information. The request does not prescribe the next game event.
6. **Review independently.** Compare request records, execution evidence and native events. Preserve gaps where a layer lacks independent evidence. Never infer an execution receipt from the eventual outcome.

For example, a request count falling from three to zero establishes only that the local example stopped producing plans. Confirming withdrawal in the development build requires evidence from the executor. Attributing a specific game event requires a further link.

## 3. What an unscripted result means in code

The following notation describes data dependencies. It is independent of the simulator's internal function signatures. Let `S` denote prior game state, `I` the information actually consumed on a frame and `F` the existing update function.

```text
baseline    S₁ = F(S₀, I₀)
variant     S₂ = F(S₀, I₁)
```

The same function consumes both inputs. Even if the inputs differ, the two resulting states can agree on the metric of interest. Directly scheduling the final event would bypass that question. The presence of Lua, scenario scripts or initial conditions alone says little about whether a particular outcome was prescribed.

The [minimal counterexample](../examples/backend_boundary.lua) uses abstract tokens with no physical meaning. Both runs substitute B for A. The same consumer counts total and distinct tokens.

| Prior history | Baseline A | Variant B | Distinct count |
| --- | --- | --- | --- |
| A | A, A | A, B | 1 → 2 |
| A, B | A, B, A | A, B, B | 2 → 2 |

The same input change has different consequences. [Independent checks](../tests/backend_boundary.lua) also cover a reversed difference, identical inputs and unchanged history. This is a software counterexample only. It implements no EW effect or simulated DCS interface.

## 4. Reviewing R118

| Evidence | Supported observation | Limit |
| --- | --- | --- |
| Scenario review | No instruction found prescribing this retarget or friendly hit | The mission could still contain scripts |
| Native sequence | Original target lost, target changed, then HIT recorded | HIT alone does not establish a kill |
| Development context | Electronic attack was active | Concurrent activity alone cannot isolate a cause |
| Individual attribution | Independent linkage was incomplete for this event | The later HIT cannot supply the missing link |

The sequence can be reported separately from the team's causal interpretation. A universal explanation would require evidence beyond this historical case.

## 5. Where the code stops

The public `backend:submit` only counts the array and returns unavailable. The [source manifest](../SOURCE_PROVENANCE.json) contains no native effect adapter. These notes document ownership, execution boundaries and evidence. Internal game integration, proprietary interfaces and effect algorithms are excluded. The public source cannot build a working DCS effect backend on its own.
