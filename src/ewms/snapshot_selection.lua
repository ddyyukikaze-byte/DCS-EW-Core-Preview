-- Extracted from es_public_codec.lua. Only the array projection is included.
local M={maxTracks=256,maxIncoming=8192}
local function finite(v)return type(v)=='number' and v==v and math.abs(v)<math.huge end
local function integer(v)return finite(v) and v>=1 and v%1==0 and v<9007199254740992 end
function M.select(tracks,limit)
 limit=limit or M.maxTracks
 if type(tracks)~='table' or not integer(limit) or limit>M.maxTracks or #tracks>M.maxIncoming then return nil,0,'INVALID TRACK LIMIT' end
 local active,history,ids={},{},{};local count=0
 for key,t in pairs(tracks)do
  count=count+1
  if count>M.maxIncoming or type(key)~='number' or key%1~=0 or key<1 or key>#tracks or type(t)~='table' or type(t.valid)~='boolean' or type(t.target_id)~='string' or #t.target_id<1 or #t.target_id>128 or ids[t.target_id] then return nil,0,'INVALID TRACK ARRAY' end
  ids[t.target_id]=true
 end
 if count~=#tracks then return nil,0,'SPARSE TRACK ARRAY' end
 for _,t in ipairs(tracks)do if t.valid then active[#active+1]=t else history[#history+1]=t end end
 if #active>limit then return nil,0,'ACTIVE TARGET LIMIT' end
 local keep=math.min(#history,limit-#active)
 for i=1,keep do active[#active+1]=history[i]end
 return active,#history-keep
end
return M
