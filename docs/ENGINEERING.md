# How the full project is divided and tested

[简体中文](ENGINEERING.zh-CN.md) · [Build a panel](BUILD-YOUR-OWN.md) · [Public API](CODE-PREVIEW.md)

These notes draw on separate EA-18G development builds. Project observations, public code and suggested exercises are identified below. The observations do not constitute a single end-to-end acceptance run. Excluded material includes third-party assets, project code still under review and host interfaces. Their publication conditions differ.

## 1. Follow one frame

**Public code.** Start at `tick` in the [aircraft example](../examples/custom_aircraft.lua). The provider supplies synthetic rows with their original timestamps. The [entry point](../src/sensor_api.lua) connects two modules. Build one snapshot per frame and let the display and planner consume it independently.

```text
provider → api.fuse → snapshot ┬→ panel → changed fields → display
                               └→ api.plan → plans → example backend UNAVAILABLE
```

**Development build.** Aircraft devices maintain power, game resources and page state. The execution component has a separate runtime and lifecycle. The perception-layer design leaves subsequent behavior to the game. Neither public function connects to that runtime. Changing an aircraft name or the example's return status cannot supply that connection.

**Exercise.** Replay identical inputs three times. First collect only snapshots, then add the page, then add plan counts. Record the row IDs on each tick. Turning a page should leave the snapshot identical to the first run. This catches accidental writes to a shared table.

## 2. From an original model to a readable screen

**Project observation.** An early DDI build had a direct drawing layer over a new offscreen texture. The debug list contained the new text, yet the player saw the old page. An opaque background hid the texture and its surface details. Removing the duplicate output made it possible to compare font weight and filtering.

**Implementation exercise.**

1. Start with a plane and material of your own. Define the visible rectangle, left and right screen IDs and pixel dimensions. Display four corner marks, a center cross and a line of letters and digits. Check for mirroring, stretching and cropping.
2. Render the page to one offscreen texture per final display surface. Put the base and custom pages under separate visibility parents. Restore the base page and clipping region on exit.
3. Create text and geometry once. Update fields by name. Compare static and bound text with the same font size, material, viewpoint and brightness. Resolve double drawing before tuning edges. Clearing all text before every refresh can introduce blank frames.
4. For a large area display (LAD), store a rectangle, clip and focus for each window. Reject outside clicks. For an inside point use `u = (x - left) / width` and `v = (y - top) / height`. Require positive dimensions and assign a shared edge to only one window.
5. Test the left and right windows, transitions, scaling and return. A scripted page change exercises dispatch. Physical mouse input also requires surface picking, coordinate conversion and focus. The older DDI, external LAD communication and in-cockpit touch input had separate acceptance criteria.

## 3. Commands, readback and power

**Project observation.** A successful input call, a device state change and a visible update may occur on different frames. A development build exercised power loss and recovery in separate phases. An installed device can remain present while its availability changes.

**Suggested implementation.** Give each aircraft a mapping of logical action, input type, readback source and widget. Read a maintained selector's current position. Advance a momentary button once on its rising edge. Drive the visible state from device readback. A mouse event alone does not confirm a device change.

| Phase | Record | Acceptance |
| --- | --- | --- |
| First load | Session, UI revision, full fields | No values inherited from a prior session |
| Press, hold, release | Input sequence, readback, page | At most one page turn per press |
| Power loss | Power source and visible fields | Old text disappears, configuration survives |
| Recovery | Current input and first repaint | Current content is redrawn |
| Respawn or seat change | New session and previous input | No inherited page or old response |

The [panel tests](../tests/panel.lua) cover the software subset. KITE uses a boolean to represent power. Testing it cannot establish aircraft electrical behavior.

## 4. Game resources and multiplayer ownership

**Development design.** The cockpit maintains game resource balances, thermal state and user choices. Keep installed capacity, available capacity and current use separate. This explains how a device can be installed yet unavailable. Account once per frame and share the result across windows. Rendering twice must not charge twice.

**Independent exercise.** Use a fictional screen refresh budget of three units. Window A requests two and B requests two. Process A first with all-or-nothing grants. Expect A to consume two, B to wait and one unit to remain. Draw A again and verify that one unit still remains. Test reversed ordering, exhaustion and recovery. These numbers illustrate bookkeeping only.

**Across processes.** The local page submits an intent. The host owns sessions and results. Match requests to replies with a session ID, increasing sequence and a small state enumeration. On reconnect start a fresh session and discard old replies. Simulate duplicated, reordered and missing replies and a seat change offline. Receipt confirms delivery only. Show unknown when the result is unavailable. Keep private diagnostics separate from display data.

## 5. Flight model, assets and packaging

**R14 offline experience.** Flight dynamics have separate input, state and replay work. Development exposed omitted build dependencies and stale state on restart. Replays demonstrate responses to supplied inputs. Host loading, cockpit controls and aircraft integration require their own checks.

**Suggested process.** Record idle, a single press, a held button, a pause and a restart using your own inputs. Separate host-supplied initial state from internal history. Identical new sessions should yield identical initial readings. Rebuild in a clean directory to expose missing sources, configuration and build inputs.

| Omitted material | Independent development path | Before publication |
| --- | --- | --- |
| Third-party aircraft, cockpit, textures and sounds | Use original placeholder geometry, materials, text and silent feedback. Replace assets individually as permissions allow. | Record author, origin, permitted use and attribution per item. |
| Host interfaces and SDK | Define input and drawing functions, run a synthetic host, then write adapters in an authorized environment. | List build and runtime dependencies separately. Check which files may be bundled. |
| Native perception-effect backend | Keep it unavailable while testing display and planning outputs separately. | Without a permitted execution interface, document that in-game effects cannot be reproduced. |
| Private captures | Create synthetic data. Keep input, readback and visible output as distinct evidence. | Publish reviewed summaries and original examples only. |

The public builder combines the selected profile and panel template into one file. Aircraft distribution needs a separate asset inventory and host acceptance. See the [publication notice](../PUBLICATION-NOTICE.md).
