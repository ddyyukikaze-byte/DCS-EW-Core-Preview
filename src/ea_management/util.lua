local M = {}
function M.copy(v)
 if type(v)~='table' then return v end
 local r={};for k,x in pairs(v) do r[k]=M.copy(x) end;return r
end
function M.merge(a,b)
 local r=M.copy(a)
 for k,v in pairs(b or {}) do
  assert(r[k]~=nil,'unknown configuration: '..tostring(k))
  if type(v)=='table' then r[k]=M.merge(r[k],v) else r[k]=v end
 end
 return r
end
function M.number(v) return type(v)=='number' and v==v and v>-math.huge and v<math.huge end
function M.clamp(x,a,b) return math.max(a,math.min(b,x)) end
function M.clean(v,n) return tostring(v or ''):gsub('[^%w _./%-]','?'):sub(1,n or 24) end
return M
