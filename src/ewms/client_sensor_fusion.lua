-- Player-observed information only. No native capabilities or effect receipts.
-- All source IDs must already have an explicit association with the public ID.
return function(load)
 local U=load('util');local M={}
 local age={RADAR=2,DATALINK=3,ES=5}
 local rank={RADAR=1,DATALINK=2,ES=3}
 local function id(v)return type(v)=='string'and #v>0 and #v<=128 end
 local function fresh(t,now,maxAge)return U.number(t)and t>=0 and t<=now+.01 and now-t<=maxAge end
 function M.fuse(frame,now,ownId)
  assert(type(frame)=='table'and id(ownId)and U.number(now))
  local out={ownId=ownId,tracks={},protected={[ownId]={id=ownId,own=true,distance=0}},locks={},missiles={}}
  for i,t in ipairs(frame.tracks or{})do
   if i>256 then break end
   local key=t.targetId or t.id
   if id(key)and t.valid~=false and fresh(t.time or t.updated,now,2)then
    out.tracks[key]={id=key,kind=t.kind or'RADAR',domain=t.domain or'UNKNOWN',bearing=t.bearing,shortName=t.shortName,affiliation=t.affiliation or'UNKNOWN',emitterObserved=t.emitterObserved==true,typeKnown=t.typeKnown==true,typeLabel=t.typeLabel,valid=true,selectable=true,ranges={}}
   end
  end
  for source,maxAge in pairs(age)do
   for i,r in ipairs((frame.ranges or{})[source]or{})do
    if i>256 then break end
    local t=out.tracks[r.targetId]
    if t and r.reference=='OWN'and U.number(r.distance)and r.distance>=0 and fresh(r.time,now,maxAge)and(r.uncertainty==nil or U.number(r.uncertainty)and r.uncertainty>=0)then
     -- Choose a defensible current measurement; never average unmatched tracks
     -- or use a remote sender's slant range as distance from the jammer.
     local v={source=source,distance=r.distance,time=r.time,uncertainty=r.uncertainty}
     t.ranges[#t.ranges+1]=v
    end
   end
  end
  for _,t in pairs(out.tracks)do
   table.sort(t.ranges,function(a,b)
    local au=a.uncertainty or math.huge;local bu=b.uncertainty or math.huge
    if au~=bu then return au<bu end
    if a.time~=b.time then return a.time>b.time end
    return rank[a.source]<rank[b.source]
   end)
   local best=t.ranges[1]
   t.distance=best and best.distance or nil;t.distanceStatus=best and'FUSED'or'UNKNOWN'
   t.rangeSource=best and best.source or nil
  end
  for i,f in ipairs(frame.friendlies or{})do
   if i>128 then break end
   if id(f.id)and f.id~=ownId and f.affiliation=='FRIENDLY'and f.domain=='AIR'and f.reference=='OWN'and U.number(f.distance)and f.distance>=0 and f.distance<=10000 and fresh(f.time,now,2)then
    out.protected[f.id]={id=f.id,own=false,distance=f.distance}
   end
  end
  for _,entry in ipairs({{frame.locks or{},out.locks},{frame.missiles or{},out.missiles}})do
   for i,a in ipairs(entry[1])do
    if i>256 then break end
    if id(a.targetId)and out.tracks[a.targetId]and out.protected[a.protectedId]and fresh(a.time,now,1)then
     entry[2][#entry[2]+1]={targetId=a.targetId,protectedId=a.protectedId,guidance=a.guidance}
    end
   end
  end
  return out
 end
 return M
end
