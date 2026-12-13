-- Check a data-only boundary independently of the public planner.
local demo = assert(loadfile('examples/backend_boundary.lua'))()
local count = 0
local function check(ok, label)
    assert(ok, label)
    count = count + 1
end

local a, b = demo.first, demo.second
check(a.baseline.distinct == 1 and a.variant.distinct == 2, 'changed result')
check(b.baseline.distinct == 2 and b.variant.distinct == 2, 'unchanged result')
check(a.baseline.total == a.variant.total and b.baseline.total == b.variant.total,
      'same number of inputs')
local prior = {'X', 'X'}
local reversed = demo.compare(prior, 'Y', 'X')
check(reversed.baseline.distinct == 2 and reversed.variant.distinct == 1, 'reverse difference')
check(#prior == 2 and prior[1] == 'X' and prior[2] == 'X', 'history mutated')
local control = demo.compare(prior, 'Y', 'Y')
check(control.baseline.distinct == control.variant.distinct, 'identical input control')

-- Separately check the actual public stub. It has no access to the toy results.
local example = assert(loadfile('examples/custom_aircraft.lua'))()
for _, tick in ipairs({example.first, example.stale}) do
    check(tick.effects.requested == #tick.tasks, 'request count mismatch')
    check(tick.effects.status == 'UNAVAILABLE' and tick.effects.applied == 0,
          'unavailable adapter claimed an effect')
end
print('BACKEND_BOUNDARY_CHECKS=' .. count)
