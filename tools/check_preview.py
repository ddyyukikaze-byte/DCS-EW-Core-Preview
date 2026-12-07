"""Offline Lua 5.1 checks for the selected preview; never starts DCS."""
from pathlib import Path
import os
from lupa.lua51 import LuaRuntime
root = Path(__file__).resolve().parents[1]
os.chdir(root)
lua = LuaRuntime(unpack_returned_tuples=True)
lua.execute("assert(_VERSION == 'Lua 5.1')")
for name in ('src/ea_management/util.lua', 'src/ewms/client_sensor_fusion.lua',
             'src/ewms/client_auto_tasks.lua', 'src/sensor_api.lua',
             'examples/custom_aircraft.lua', 'tests/developer.lua'):
    lua.execute('assert(loadfile(...))', name)
lua.execute("assert(loadfile('tests/developer.lua'))()")
print('PREVIEW_CHECKS_PASSED')
