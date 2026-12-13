-- One-way action protocol. Deliberately contains no EP, heat, range or result.
return function(load)
 local U=load('util');local M={maxBytes=65536,maxGrants=128}
 local function text(v)return type(v)=='string'and #v>0 and #v<=128 end
 local function hex(v)if not text(v)then return nil end;return(v:gsub('.',function(c)return string.format('%02x',c:byte())end))end
 local function unhex(v)if type(v)~='string'or #v<2 or #v>256 or #v%2~=0 or v:find('[^%da-f]')then return nil end;return(v:gsub('..',function(c)return string.char(tonumber(c,16))end))end
 local function uint(v)return U.number(v)and v>0 and v%1==0 and v<9007199254740992 end
 local allowed={};for i=1,12 do allowed[string.format('EA%02d',i)]=true end
 function M.encode(p)
  if not hex(p.session)or not hex(p.generation)or not uint(p.sequence)or not U.number(p.time)or not U.number(p.expiresAt)or p.expiresAt<=p.time or p.expiresAt-p.time>.500001 or type(p.grants)~='table'or #p.grants>M.maxGrants then return nil end
  local out={'EWINTENT1',hex(p.session),hex(p.generation),tostring(p.sequence),string.format('%.9f',p.time),string.format('%.9f',p.expiresAt),tostring(#p.grants)}
  local seen={}
  for _,g in ipairs(p.grants)do
   if not allowed[g.functionId]or not hex(g.targetId)or type(g.protectedIds)~='table'or #g.protectedIds<1 or #g.protectedIds>128 then return nil end
   local key=g.functionId..'\0'..g.targetId;if seen[key]then return nil end;seen[key]=true
   out[#out+1]=g.functionId;out[#out+1]=hex(g.targetId);out[#out+1]=tostring(#g.protectedIds)
   local protected={}
   for _,id in ipairs(g.protectedIds)do if not hex(id)or protected[id]then return nil end;protected[id]=true;out[#out+1]=hex(id)end
  end
  out[#out+1]='END';local wire=table.concat(out,' ')..'\n'
  return #wire<=M.maxBytes and wire or nil
 end
 function M.decode(wire,now)
  if type(wire)~='string'or #wire>M.maxBytes then return nil end
  local f={};for x in wire:gmatch('%S+')do f[#f+1]=x end
  local p={session=unhex(f[2]),generation=unhex(f[3]),sequence=tonumber(f[4]),time=tonumber(f[5]),expiresAt=tonumber(f[6]),grants={}}
  local n=tonumber(f[7])
  if f[1]~='EWINTENT1'or not p.session or not p.generation or not uint(p.sequence)or not U.number(p.time)or not U.number(p.expiresAt)or p.time<0 or p.time>now+.01 or p.expiresAt<=now or p.expiresAt<=p.time or p.expiresAt-p.time>.500001 or not U.number(n)or n<0 or n%1~=0 or n>M.maxGrants then return nil end
  local at=8;local seen={}
  for i=1,n do
   local g={functionId=f[at],targetId=unhex(f[at+1]),protectedIds={}};local count=tonumber(f[at+2]);at=at+3
   if not allowed[g.functionId]or not g.targetId or not uint(count)or count>128 then return nil end
   local key=g.functionId..'\0'..g.targetId;if seen[key]then return nil end;seen[key]=true
   local protected={}
   for j=1,count do local id=unhex(f[at]);at=at+1;if not id or protected[id]then return nil end;protected[id]=true;g.protectedIds[j]=id end
   p.grants[i]=g
  end
  if f[at]~='END'or at~=#f then return nil end
  return p
 end
 return M
end
