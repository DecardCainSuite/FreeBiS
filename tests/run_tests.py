"""Loads the whole addon in a stand-in for the game and plays its flows: python3 -I tests/run_tests.py (pip install lupa)."""
import os
from lupa.lua51 import LuaRuntime
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
read = lambda *p: open(os.path.join(ROOT, *p), encoding="utf-8-sig").read()
rt = LuaRuntime(unpack_returned_tuples=True)
G = rt.globals()
G.VERSION = "test"
rt.execute(read("curseforge", "render", "wow_ui.lua"))
rt.execute(read("curseforge", "render", "wow_data.lua"))
ns = rt.table()
G.ns = ns
rt.execute(read("tests", "names.lua"))
rt.execute(read("curseforge", "render", "scenes.lua"))
load = rt.eval("function(src, name, addon, ns) local f = assert(loadstring(src, name)); f(addon, ns) end")
for line in read("FreeBiS.toc").splitlines():
    line = line.strip()
    if line and not line.startswith("#") and "LibDBIcon" not in line:
        load(read(*line.split("\\")), "@" + line, "FreeBiS", ns)
G.EXPORTS = rt.table_from({f: read("tests", "exports", f) for f in os.listdir(os.path.join(ROOT, "tests", "exports"))})
rt.execute(read("tests", "tests.lua"))
