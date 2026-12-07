local n=0;local function check(v,why)n=n+1;assert(v,why)end
local api=assert(loadfile('src/sensor_api.lua'))('src/')
local r=assert(loadfile('examples/custom_aircraft.lua'))()
check(#r.first.tasks==3,'existing selector produces three function plans')
check(r.first.fused.tracks.TRACK_A.distance==20000,'associated range preference')
check(r.first.fused.protected.WINGMAN~=nil,'wingman represented')
local protected=false
for _,t in ipairs(r.first.tasks)do for _,id in ipairs(t.protectedIds)do if id=='WINGMAN'then protected=true end end end
check(protected,'planned support association')
check(r.first.effects.status=='UNAVAILABLE'and r.first.effects.applied==0,'no pretend game effects')
check(#r.stale.tasks==0,'stale input withdraws plans')
check(next(r.stale.fused.tracks)==nil,'stale tracks absent')
check(r.first.tasks[1].ep==nil and r.first.tasks[1].allocations==nil,'sensor entry has no EP/thermal prerequisite')
check(type(api.fuse)=='function'and type(api.plan)=='function','documented entry works')
check(LockOn_Options==nil and lfs==nil and GetDevice==nil,'runs without cockpit globals')
print('DEVELOPER_CHECKS='..n)
