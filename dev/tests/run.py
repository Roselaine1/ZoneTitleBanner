# Loads Zone Title Banner in a fake WoW client (Lua 5.1, like the game) and shows banners.
#   pip install lupa; python3 dev/tests/run.py
# Prints one line per check; exits 1 if any failed.
import os, sys
from lupa.lua51 import LuaRuntime

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
toc = open(os.path.join(ROOT, "ZoneTitleBanner.toc"), encoding="utf-8").read()
files = [l.strip() for l in toc.splitlines() if l.strip().endswith(".lua")]

lua = LuaRuntime(unpack_returned_tuples=True)
load = lua.eval("function(src, name) local f, e = loadstring(src, '@' .. name); if not f then error(e, 0) end; return f end")
load(open(os.path.join(HERE, "mocks.lua"), encoding="utf-8").read(), "mocks.lua")()
load(open(os.path.join(HERE, "zone_mocks.lua"), encoding="utf-8").read(), "zone_mocks.lua")()
ns = lua.table()
failed = 0
for f in files:
    try:
        load(open(os.path.join(ROOT, f), encoding="utf-8").read(), f)("ZoneTitleBanner", ns)
    except Exception as e:
        print("FAILED loading %s: %s" % (f, e)); failed += 1
if not failed:
    tests = load(open(os.path.join(HERE, "tests.lua"), encoding="utf-8").read(), "tests.lua")()
    for name in sorted(tests.keys()):
        try:
            tests[name](ns); print("ok  " + name.replace("_", " "))
        except Exception as e:
            print("FAILED %s: %s" % (name.replace("_", " "), e)); failed += 1
print("ALL PASSED" if not failed else "%d FAILED" % failed)
sys.exit(1 if failed else 0)
