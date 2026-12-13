-- Preview loader for the original project assertions. No simulator or sockets.
local util = assert(loadfile('src/ea_management/util.lua'))()
local function load_util(name)
    assert(name == 'util')
    return util
end
local P = assert(loadfile('src/ewms/client_intent_protocol.lua'))()(load_util)
local selection = assert(loadfile('src/ewms/snapshot_selection.lua'))()
local n = 0
local function check(ok, reason)
    n = n + 1
    assert(ok, reason or ('project check ' .. n))
end

-- test_acceptance.lua, original collision case.
do
 local API = {load = function(name)
     assert(name == 'task_identity')
     return assert(loadfile('src/ewms/task_identity.lua'))()
 end}
 local identity=API.load('task_identity')
 check(identity.effect{targetId='a:b',scope='c',functionId='EA01'}~=identity.effect{targetId='a',scope='b:c',functionId='EA01'},'opaque ID delimiter collision')
end

-- Source-review suite, tests/synthetic.lua. The original loader only needs util here.
local core = {load = load_util}
local p={session='test',generation='g1',sequence=1,time=0,expiresAt=.5,grants={{functionId='EA01',targetId='R',protectedIds={'OWN'}}}}
local wire=assert(P.encode(p));check(P.decode(wire,.25)~=nil);check(P.decode(wire,.5)==nil,'expired lease')
check(P.decode(wire..' extra',.25)==nil,'trailing fields rejected')
local bad=core.load('util').copy(p);bad.grants[2]=bad.grants[1];check(P.encode(bad)==nil,'duplicate grants')
bad=core.load('util').copy(p);bad.expiresAt=1;check(P.encode(bad)==nil,'lease bounded')

-- test_public_transport.lua. Exercise the original selector directly, without I/O.
local sample = {tracks = {{}}}
-- Formal ES v1 may append history beyond max_targets. Never drop live tracks.
local history={state='READY',source_id='source',time=11,tracks={}}
for i=1,264 do
 local t={};for k,v in pairs(sample.tracks[1])do t[k]=v end
 t.target_id='history:'..i;t.valid=i>260;history.tracks[i]=t
end
local rows, omitted = selection.select(history.tracks)
local receivedHistory = {tracks = assert(rows), history_omitted = omitted}
check(#receivedHistory.tracks==256 and receivedHistory.history_omitted==8)
for i=1,4 do check(receivedHistory.tracks[i].valid,'history must not displace an active public track')end
check(#history.tracks==264 and not history.tracks[1].valid,'projection never mutates upstream snapshots')
print('PROJECT_CHECKS=' .. n)
