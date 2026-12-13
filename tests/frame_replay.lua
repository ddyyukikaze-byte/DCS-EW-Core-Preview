-- Input fixture for tests/frames.lua. All identifiers and times are synthetic.
local api = assert(loadfile('src/sensor_api.lua'))('src/')
local ownId = 'DEMO'
local function sample(time)
    return {tracks = {{targetId = 'ROW_A', time = time}}}
end

local original = sample(1)
local frames = {
    {label = 'empty',     now = 0, frame = {}},
    {label = 'present',   now = 1, frame = original},
    {label = 'expired',   now = 4, frame = original},
    {label = 'refreshed', now = 5, frame = sample(5)},
    {label = 'cleared',   now = 6, frame = {}},
}

local replay = {}
for i, step in ipairs(frames) do
    local view = api.fuse(step.frame, step.now, ownId)
    local row = view.tracks.ROW_A
    local status = row and row.distanceStatus or 'ABSENT'
    replay[i] = {label = step.label, now = step.now, status = status}
    print(string.format('FRAME t=%d %s row=%s', step.now, step.label, status))
end
return replay
