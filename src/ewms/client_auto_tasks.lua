-- Game task selection from player-visible fused tracks/alerts only.
return function(load)
 local M={}
 function M.plan(fused)
  local rows={}
  local function add(t,functionId,protectedId,priority)
   local key=#t.id..':'..t.id..':'..functionId;local r=rows[key]
   if not r then r={id=key,targetId=t.id,functionId=functionId,class='SUPPORT',scope='PLAYER_PROTECTED_SET',priority=priority,rangeKnown=t.distance~=nil,target=t,protectedIds={},members={}};rows[key]=r end
   if not r.members[protectedId]then r.members[protectedId]=true;r.protectedIds[#r.protectedIds+1]=protectedId end
   if protectedId==fused.ownId then r.class='SELF'end
  end
  local locks={}
  for _,a in ipairs(fused.locks)do locks[a.targetId]=locks[a.targetId]or{};locks[a.targetId][a.protectedId]=true end
  for _,t in pairs(fused.tracks)do
   if t.affiliation~='FRIENDLY'and(t.distance==nil or t.distance<=40000)then
    if t.kind=='RADAR'then
     -- Known-range baseline requires an identified hostile emitter. A current
     -- received lock may qualify an otherwise unidentified warning source.
     if t.distance~=nil and(t.affiliation=='HOSTILE'or t.emitterObserved)then
      add(t,'EA01',fused.ownId,100);add(t,'EA02',fused.ownId,90)
     else
      for pid in pairs(locks[t.id]or{})do add(t,'EA01',pid,100);add(t,'EA02',pid,90)end
     end
     for pid in pairs(locks[t.id]or{})do add(t,'EA01',pid,100);add(t,'EA02',pid,90);add(t,'EA03',pid,110)end
    elseif t.kind=='MISSILE'or t.kind=='MISSILE_CUE'then
     for _,a in ipairs(fused.missiles)do if a.targetId==t.id then
      if a.guidance=='ACTIVE_RADAR'then add(t,'EA04',a.protectedId,200)end
      if a.guidance=='SEMI_ACTIVE_RADAR'then add(t,'EA05',a.protectedId,200)end
      if a.guidance=='UNKNOWN_RADAR'then add(t,'MISSILE_DEFENSE',a.protectedId,200)end
     end end
    end
   end
  end
  local out={}
  for _,r in pairs(rows)do r.members=nil;table.sort(r.protectedIds);out[#out+1]=r end
  table.sort(out,function(a,b)return a.id<b.id end)
  return out
 end
 return M
end
