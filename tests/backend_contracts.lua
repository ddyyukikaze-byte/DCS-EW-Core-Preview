-- Additional preview tests. The project regression cases live in project_backend.lua.
local r = assert(loadfile('examples/backend_trace.lua'))()
local identity = assert(loadfile('src/ewms/task_identity.lua'))()
local selection = assert(loadfile('src/ewms/snapshot_selection.lua'))()
local util = assert(loadfile('src/ea_management/util.lua'))()
local codec = assert(loadfile('src/ewms/client_intent_protocol.lua'))()(function(name)
    assert(name == 'util')
    return util
end)
local n = 0
local function check(ok, why)
    assert(ok, why)
    n = n + 1
end

check(r.left == '3:a:b1:c4:EA01' and r.right == '1:a3:b:c4:EA01', 'key format')
check(identity.scope{} ~= identity.scope{targetId=''}, 'missing vs empty')
check(identity.scope{targetId='行'} == '3:行-', 'length counts bytes')
check(r.rows[1].target_id == 'history:261' and r.rows[4].target_id == 'history:264',
      'stable current order')
check(r.rows[5].target_id == 'history:1' and r.rows[256].target_id == 'history:252',
      'stable history order')
local first = {target_id='a', valid=true}
local second = {target_id='b', valid=true}
local result, omitted, why = selection.select({first, second}, 1)
check(result == nil and omitted == 0 and why == 'ACTIVE TARGET LIMIT', 'overflow must fail')
check(selection.select({first, first}) == nil, 'duplicate ID')
check(selection.select({[1]=first, [3]=second}) == nil, 'sparse array')
check(selection.select({first}, 0) == nil, 'invalid limit')
check(selection.select({first}, 1)[1] == first, 'projection preserves row references')

check(r.current.session == r.packet.session and r.current.generation == r.packet.generation
      and r.current.sequence == r.packet.sequence, 'envelope round trip')
check(r.current.grants[1].protectedIds[1] == 'OWN' and r.expired == nil, 'trace result')
local packet = util.copy(r.packet)
packet.grants[1].targetId = 'space : 行'
local data = assert(codec.encode(packet))
check(codec.decode(data, .25).grants[1].targetId == 'space : 行', 'opaque ID round trip')
packet.applied = 1
check(codec.encode(packet) == data and codec.decode(data, .25).applied == nil,
      'local results never become wire fields')
packet.grants[1].protectedIds[2] = 'OWN'
check(codec.encode(packet) == nil, 'duplicate member')
packet.grants = {}
check(#codec.decode(assert(codec.encode(packet)), .25).grants == 0, 'empty list')
check(codec.decode(data:sub(1, -5), .25) == nil, 'missing terminator')
check(codec.decode(string.rep('x', codec.maxBytes + 1), .25) == nil, 'oversized input')
-- Keep the previous public stub checks separate from the working codec.
local example = assert(loadfile('examples/custom_aircraft.lua'))()
for _, tick in ipairs({example.first, example.stale}) do
    check(tick.effects.requested == #tick.tasks, 'request count mismatch')
    check(tick.effects.status == 'UNAVAILABLE' and tick.effects.applied == 0,
          'unavailable adapter claimed an effect')
end
print('CONTRACT_CHECKS=' .. n)
