# Build a panel for a fictional aircraft

[简体中文](BUILD-YOUR-OWN.zh-CN.md) · [Overview](../README.md) · [Full project engineering notes](ENGINEERING.md)

Build KITE, a two-line status page. The result is a standalone Lua 5.1 module. It produces the text for a display and a list of fields to update. It contains no aircraft assets, DCS registration or game-effect interface.

## 1. Build and run

From the repository root with Python 3.9+, run the following commands. The builder verifies eight original files and tests the generated Lua in memory before writing `build/panel.lua`. A successful rebuild replaces that file.

```sh
python -m pip install -r requirements-dev.txt
python tools/check_preview.py
python tools/build_panel.py
python tools/run_example.py panel_demo.lua
```

Look for `PANEL_CHECKS=17` and `PANEL_BUILT=build/panel.lua`. Compare the [input sequence](../examples/panel_demo.lua) with the output. Writes count changed fields, independent of rendering time.

```text
t=1.0 KITE 1/2 | A  UNKNOWN | writes=4
t=1.1 KITE 2/2 | C  UNKNOWN | writes=3
t=1.2 KITE 2/2 | C  UNKNOWN | writes=0
t=1.3   |  | writes=3
t=1.4 KITE 1/2 | A  UNKNOWN | writes=4
t=4.0 KITE 1/1 |  | writes=3
t=0.0 KITE 1/1 |  | writes=4
```

The input order is C, A, B. Sorting by string ID puts A and B on page one, C on page two. A page turn changes three fields. The page number changes, C replaces A, and an empty string clears B. Ignoring empty strings leaves an extra line under C. Holding the button produces no further page turns.

## 2. Try a different profile

Save this as `build/my-panel.json` to put all three rows on one page.

```json
{"title": "FINCH", "rows": 3}
```

```sh
python tools/build_panel.py --profile build/my-panel.json
python tools/run_example.py panel_demo.lua
```

Expect `FINCH 1/1` and `writes=5` on the first tick. The next tick stays on page one with zero writes. Titles take 1–16 uppercase ASCII letters, digits, spaces, underscores or hyphens and start with a letter or digit. Rows must be an integer from 1 to 8. Check the exit status. Invalid profiles leave the previous build in place.

| Change | File |
| --- | --- |
| Title and row count | [Default profile](../workshop/kite.json) or your own JSON |
| Paging, power and formatting | [Panel logic](../workshop/panel.lua) |
| Clock, inputs and session changes | [Synthetic host](../examples/panel_demo.lua) |
| Expected behavior | [Regression tests](../tests/panel.lua) |
| Single-file packaging | [Builder](../tools/build_panel.py) |

## 3. Write a host

Rebuild the default profile. Run this Lua 5.1 snippet from the repository root, or save it as `examples/my_panel.lua` and run `python tools/run_example.py my_panel.lua`. Only the generated module is needed here.

```lua
local create = assert(loadfile('build/panel.lua'))()
local update = create()
local screen = {}
local function draw(now, power, view)
    local fields, changes = update({
        session = 'flight-1', now = now, powered = power, nextPage = false
    }, view)
    for name, value in pairs(changes) do screen[name] = value end
    return fields
end
local view = {tracks = {A = {distanceStatus = 'UNKNOWN'}}}
assert(draw(0, true, view).line1 == 'A  UNKNOWN')
draw(1, false, nil)
assert(screen.line1 == '' and screen.title == '')
```

- **Inputs.** Call `create()` once per surface. Keep the returned update function between frames. Supply a nonempty string `session`, a finite nonnegative clock `now` in seconds and booleans `powered` and `nextPage`. Change the session on respawn or seat changes. A clock rollback forces a repaint. A paused clock preserves the display.
- **Snapshot.** When powered, supply `view.tracks` keyed by string ID, each with a string `distanceStatus`. Use an empty table for no rows. Power off accepts a nil view. For the public modules, replace the manual view with a single [api.fuse result](CODE-PREVIEW.md) per frame. The provider owns expiry.
- **Output.** `fields` contains the full page. `changes` contains only changed keys. Keys are `title`, `page` and `line1` through `lineN`. Leave missing keys alone and clear empty strings. Resynchronize from `fields` after a failed write or a surface rebuild.
- **Ownership.** The provider produces the snapshot, the page formats it and the host writes the fields. Keep plan counts separate. A page turn should have no backend side effects. Preserve unknown values and avoid carrying absent rows forward.

## 4. Move into your own project

Replace the in-memory screen with your own text widgets, keeping the field names. Validate fonts, paging, blanking and restoration with fixed inputs. Replace one input or output at a time using interfaces you have permission to use. Record the field values and visible result before and after each change. Repeat on two independent screens and after a session change.

The build combines only the panel and profile. It bundles no original core, assets, SDK or third-party files. The [publication notice](../PUBLICATION-NOTICE.md) applies to the generated file too. No blanket redistribution permission is granted. Use the contracts and tests to guide an independent implementation.
