-- Exercise the generated factory for any supported display size.
local create = ...
local update = create()
local n = 0
local function check(ok, message)
    assert(ok, message)
    n = n + 1
end
local function size(t)
    local count = 0
    for _ in pairs(t) do count = count + 1 end
    return count
end
local function step(now, down, tracks, session)
    return update({session = session or 'A', now = now, powered = tracks ~= nil,
                   nextPage = down}, tracks and {tracks = tracks})
end
local initial, paint = step(0, false, {})
local rows = size(initial) - 2
check(rows >= 1 and rows <= 8 and size(paint) == rows + 2, 'initial paint')
check(initial.title ~= '' and initial.page == '1/1' and initial.line1 == '', 'empty')
local tracks = {}
for i = rows + 1, 1, -1 do tracks[tostring(i)] = {distanceStatus = 'UNKNOWN'} end
local first, changed = step(1, false, tracks)
check(first.line1 == '1  UNKNOWN' and first.page == '1/2', 'stable order')
check(changed.title == nil, 'constant title rewritten')
first.line1, changed.line1 = 'external', 'external'
local again, same = step(1, false, tracks)
check(next(same) == nil and again.line1 == '1  UNKNOWN', 'snapshot isolation')
local second = step(2, true, tracks)
check(second.page == '2/2' and second.line1 == (rows + 1) .. '  UNKNOWN', 'next page')
check(rows == 1 or second.line2 == '', 'partial page cleanup')
check(step(3, true, tracks).page == '2/2', 'held key repeated')
check(step(4, false, tracks).page == '2/2', 'release advanced')
check(step(5, true, tracks).page == '1/2', 'page wrap')
step(6, false, tracks)
step(7, true, tracks)
check(step(8, false, {}).page == '1/1', 'clamp after removal')
local off = step(9, true, nil)
local cleared = true
for _, value in pairs(off) do cleared = cleared and value == '' end
check(cleared, 'stale field after power loss')
local restored = step(10, true, tracks)
check(restored.page == '1/2' and restored.title == initial.title, 'power restoration')
local _, restart = step(0, false, tracks)
check(size(restart) == rows + 2, 'clock rollback')
local _, seat = step(1, false, tracks, 'B')
check(size(seat) == rows + 2, 'session change')
local other = create()
local _, fresh = other({session = 'B', now = 1, powered = true}, {tracks = tracks})
check(size(fresh) == rows + 2, 'independent instance')
check(not pcall(step, 0/0, false, {}), 'invalid time')
print('PANEL_CHECKS=' .. n)
