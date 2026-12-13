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

## 3. Three backend implementations you can run

The [offline trace](../examples/backend_trace.lua) calls three modules independently. A snapshot row cannot stand in for an authorized request. Connecting the three directly would omit the development build's management layer.

### When a delimiter is part of an identifier

The [identity module](../src/ewms/task_identity.lua) encodes two fields in `scope` and appends a function identifier in `effect`. Each string is encoded as its byte length, a colon and its raw bytes. Lua 5.1 counts string bytes with `#`. An empty string becomes `0:` and a missing field becomes `-`.

Joining either regression input with colons alone produces `a:b:c:EA01`. The module produces two different keys.

```text
KEY_1=3:a:b1:c4:EA01
KEY_2=1:a3:b:c4:EA01
```

The first key begins with three bytes for `a:b`, then one for `c`. The second begins with one for `a`, then three for `b:c`. Additional tests cover multibyte strings and missing fields. A key establishes identity only.

### Fitting a snapshot into a fixed capacity

The [selector](../src/ewms/snapshot_selection.lua) takes a dense array and a limit. It validates keys, field types and ID uniqueness. It then partitions the array by the supplied `valid` flag while preserving order within each group. The producer determines validity upstream.

The [project regression](../tests/project_backend.lua) puts four current records after 260 history records. Taking the first 256 entries would lose all four current rows. Instead, rows 261–264 come first, followed by rows 1–252. Rows 253–260 are omitted.

```text
INPUT=264 KEPT=256 OMITTED=8 FIRST=history:261
```

If current rows alone exceed the limit, selection fails explicitly. The input array is left intact. Row references are shared, so consumers should treat them as read-only. The two passes take expected O(n) time and O(n) extra space.

### When the same request expires

The [intent codec](../src/ewms/client_intent_protocol.lua) serializes an explicit set of fields including session, generation, sequence, time and a request list. It carries no local billing, thermal state or result fields. Duplicate entries and trailing fields are rejected.

The [source-review test](../tests/project_backend.lua) encodes once and reads the same bytes at two times. One record decodes before expiry. At the exact expiry time the decoder returns `nil`.

```text
DECODED=1 AT_EXPIRY=nil
```

The decoder checks data and time. It keeps no previous sequence number and does not authenticate the sender. Successful decoding, host acceptance and an actual simulation change each require separate evidence. The public modules supply no receipt for the latter two.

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
