"""Offline Lua 5.1 checks for the selected preview; never starts DCS."""
import hashlib
import json
import os
from pathlib import Path

from lupa.lua51 import LuaRuntime

ROOT = Path(__file__).resolve().parents[1]


def verify_sources(root):
    records = json.loads((root / "SOURCE_PROVENANCE.json").read_text(encoding="utf-8"))
    expected = {p.relative_to(root).as_posix() for p in (root / "src").rglob("*.lua")}
    expected.update({"tests/developer.lua", "examples/custom_aircraft.lua",
                     "tools/run_example.py", "requirements-dev.txt"})
    paths = {record["path"] for record in records}
    if len(paths) != len(records) or paths != expected:
        raise SystemExit(f"Unexpected source manifest coverage: {sorted(paths ^ expected)} "
                         "(check for duplicate entries too)")
    for record in records:
        name = record["path"]
        path = root / name
        if not path.is_file():
            raise SystemExit(f"Missing source: {name}")
        content = path.read_bytes()
        if hashlib.sha256(content).hexdigest() != record["sha256"]:
            raise SystemExit(f"SHA-256 mismatch: {name} (check edits and Git line endings)")
        if name == "src/ewms/snapshot_selection.lua":
            # The standalone module has a two-line header and a final return.
            excerpt = b"".join(content.splitlines(keepends=True)[2:-1])
            if hashlib.sha256(excerpt).hexdigest() != record["excerpt_sha256"]:
                raise SystemExit(f"Source excerpt mismatch: {name}")
    print(f"PROVENANCE_OK={len(records)}", flush=True)


def run(script):
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute("assert(_VERSION == 'Lua 5.1')")
    result = lua.execute("return assert(loadfile(...))()", script)
    lua.execute("io.stdout:flush()")
    return result


def main():
    os.chdir(ROOT)
    verify_sources(ROOT)
    run("tests/developer.lua")
    run("tests/frames.lua")
    run("tests/project_backend.lua")
    run("tests/backend_contracts.lua")
    print("PREVIEW_CHECKS_PASSED")


if __name__ == "__main__":
    main()
