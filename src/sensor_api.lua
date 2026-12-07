-- Thin entry over existing pure modules. No gameplay budget or game access.
local base=... or 'src/'
local U=assert(loadfile(base..'ea_management/util.lua'))()
local Fusion=assert(loadfile(base..'ewms/client_sensor_fusion.lua'))()(function(name)
 assert(name=='util','unexpected sensor dependency');return U
end)
local Auto=assert(loadfile(base..'ewms/client_auto_tasks.lua'))()(function(name)
 error('unexpected task dependency: '..tostring(name))
end)
return {fuse=Fusion.fuse,plan=Auto.plan}
