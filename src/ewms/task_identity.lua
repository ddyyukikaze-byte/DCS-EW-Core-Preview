-- Length-prefixed identities avoid collisions when ES IDs themselves contain ':'.
local M={}
local function field(value)return value==nil and '-' or tostring(#value)..':'..value end
function M.scope(task)return field(task.targetId)..field(task.scope)end
function M.effect(task)return M.scope(task)..field(task.functionId)end
return M
