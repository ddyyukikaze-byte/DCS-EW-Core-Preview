-- Three independent calls into the project modules. No game host or network.
local util = assert(loadfile('src/ea_management/util.lua'))()
local identity = assert(loadfile('src/ewms/task_identity.lua'))()
local codec = assert(loadfile('src/ewms/client_intent_protocol.lua'))()(function(name)
    assert(name == 'util')
    return util
end)
local selection = assert(loadfile('src/ewms/snapshot_selection.lua'))()

-- Same identifiers as the project's delimiter-collision test.
local left = identity.effect{targetId='a:b', scope='c', functionId='EA01'}
local right = identity.effect{targetId='a', scope='b:c', functionId='EA01'}
print('KEY_1=' .. left)
print('KEY_2=' .. right)

-- Capacity regression from test_public_transport.lua. The last four rows are current.
local records = {}
for i = 1, 264 do
    records[i] = {target_id = 'history:' .. i, valid = i > 260}
end
local rows, omitted = selection.select(records)
assert(rows)
print(string.format('INPUT=%d KEPT=%d OMITTED=%d FIRST=%s',
    #records, #rows, omitted, rows[1].target_id))

-- Reuse the source-review fixture. Decoding is a local check, never a receipt.
local packet = {
    session = 'test', generation = 'g1', sequence = 1, time = 0, expiresAt = .5,
    grants = {{functionId = 'EA01', targetId = 'R', protectedIds = {'OWN'}}}
}
local wire = assert(codec.encode(packet))
local current = assert(codec.decode(wire, .25))
local expired = codec.decode(wire, .5)
print(string.format('DECODED=%d AT_EXPIRY=%s', #current.grants, tostring(expired)))
return {left = left, right = right, rows = rows, omitted = omitted,
        packet = packet, current = current, expired = expired}
