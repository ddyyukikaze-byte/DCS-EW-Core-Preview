-- Public API regression checks. No DCS globals, network or native adapters.
local api = assert(loadfile('src/sensor_api.lua'))('src/')
local count = 0
local function check(ok, message)
    assert(ok, message)
    count = count + 1
end

local replay = assert(loadfile('examples/frame_replay.lua'))()
local statuses = {'ABSENT', 'UNKNOWN', 'ABSENT', 'UNKNOWN', 'ABSENT'}
check(#replay == #statuses, 'replay length')
for i, expected in ipairs(statuses) do
    check(replay[i].status == expected, 'replay frame ' .. i)
end

local empty = api.fuse({}, 0, 'OWN')
check(empty.protected.OWN.own == true, 'own record missing')
check(next(empty.tracks) == nil and #api.plan(empty) == 0, 'empty snapshot')
check(not pcall(api.fuse, {}, 0, ''), 'empty own identifier')
check(not pcall(api.fuse, {}, math.huge, 'OWN'), 'nonfinite clock')
check(not pcall(api.fuse, nil, 0, 'OWN'), 'missing frame')

local frame = {tracks = {
    {targetId = 'A', time = 1},
    {targetId = 'B', time = 1, valid = false},
    {targetId = '', time = 1},
    {targetId = 'C', time = 0/0},
    {targetId = 'D'},
}}
local first = api.fuse(frame, 1, 'OWN')
check(first.tracks.A and first.tracks.A.distance == nil, 'missing value became zero')
check(not first.tracks.B and not first.tracks[''], 'invalid row retained')
check(not first.tracks.C and not first.tracks.D, 'invalid timestamp retained')
check(frame.tracks[1].distanceStatus == nil, 'input mutated')
first.tracks.A.distanceStatus = 'edited'
local second = api.fuse(frame, 1, 'OWN')
check(second.tracks.A.distanceStatus == 'UNKNOWN', 'state shared across snapshots')
check(#api.plan(second) == 0, 'unclassified row created a plan')
print('FRAME_CHECKS=' .. count)
return replay
