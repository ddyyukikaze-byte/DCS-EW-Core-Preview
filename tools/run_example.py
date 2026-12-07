"""Run a supplied Lua example with the separately installed Lua 5.1 runtime."""
from pathlib import Path
import os,sys
from lupa.lua51 import LuaRuntime
root=Path(__file__).resolve().parents[1]
name=sys.argv[1] if len(sys.argv)>1 else 'custom_aircraft.lua'
example=(root/'examples'/name).resolve()
assert example.is_relative_to(root/'examples') and example.suffix=='.lua' and example.is_file(), 'unknown example'
os.chdir(root)
LuaRuntime(unpack_returned_tuples=True).execute('assert(loadfile(...))()',example.as_posix())
