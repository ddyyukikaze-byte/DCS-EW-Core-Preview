-- Run python tools/build_panel.py before starting this example.
local api = assert(loadfile('src/sensor_api.lua'))('src/')
local create = assert(loadfile('build/panel.lua'))()
local update = create()

local function tick(session, now, powered, nextPage, frame)
    local view = powered and api.fuse(frame, now, 'DEMO') or nil
    local fields, changes = update({
        session = session, now = now, powered = powered, nextPage = nextPage
    }, view)
    local writes = 0
    for _ in pairs(changes) do writes = writes + 1 end
    print(string.format('t=%.1f %s %s | %s | writes=%d',
        now, fields.title, fields.page, fields.line1, writes))
    return fields
end

local frame = {tracks = {
    {targetId = 'C', time = 1},
    {targetId = 'A', time = 1},
    {targetId = 'B', time = 1},
}}
tick('flight1', 1.0, true, false, frame)
tick('flight1', 1.1, true, true, frame)
tick('flight1', 1.2, true, true, frame)
tick('flight1', 1.3, false, false)
tick('flight1', 1.4, true, false, frame)
tick('flight1', 4.0, true, false, frame)
tick('flight2', 0.0, true, false, {})
