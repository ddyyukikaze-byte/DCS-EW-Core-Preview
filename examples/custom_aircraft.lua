-- A synthetic aircraft adapter, not a DCS aircraft installer or EW effect.
local api=assert(loadfile('src/sensor_api.lua'))('src/')
local ownId='MY_EW_AIRCRAFT'
local sensors={}
function sensors:read(now)
 -- The provider has already associated both ranges with TRACK_A.
 -- A real provider must use permitted inputs and actual observation times.
 return {tracks={{targetId='TRACK_A',kind='RADAR',affiliation='HOSTILE',emitterObserved=true,time=.25}},
  ranges={RADAR={{targetId='TRACK_A',distance=20000,reference='OWN',time=.25,uncertainty=50}},
   ES={{targetId='TRACK_A',distance=24000,reference='OWN',time=.25,uncertainty=1000}}},
  friendlies={{id='WINGMAN',affiliation='FRIENDLY',domain='AIR',reference='OWN',distance=5000,time=.25}},
  locks={{targetId='TRACK_A',protectedId='WINGMAN',time=.25}}}
end
local backend={available=false}
function backend:submit(tasks)
 -- Deliberate unavailable result: a plan is never an effect receipt.
 return {status='UNAVAILABLE',requested=#tasks,applied=0}
end
local function tick(now)
 local fused=api.fuse(sensors:read(now),now,ownId)
 local tasks=api.plan(fused)
 return {fused=fused,tasks=tasks,effects=backend:submit(tasks)}
end
local first=tick(.25);local stale=tick(3)
print('CUSTOM_AIRCRAFT tasks='..#first.tasks..' range='..first.fused.tracks.TRACK_A.distance..' backend='..first.effects.status..' applied='..first.effects.applied)
print('CUSTOM_AIRCRAFT stale_tasks='..#stale.tasks)
return {first=first,stale=stale}
