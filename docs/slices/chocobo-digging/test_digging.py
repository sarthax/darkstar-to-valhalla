"""Offline check: syntax of changed files, then a simulated dig run with stubbed bindings.
Uses the server's lua51_64.dll.   usage: py test_digging.py <dsp_root> <lua51_64.dll>
"""
import ctypes as c
import glob
import os
import sys

root, dll = sys.argv[1], sys.argv[2]
L_ = c.CDLL(dll)
L_.luaL_newstate.restype = c.c_void_p
L_.luaL_openlibs.argtypes = [c.c_void_p]
L_.luaL_loadfile.argtypes = [c.c_void_p, c.c_char_p]
L_.lua_pcall.argtypes = [c.c_void_p, c.c_int, c.c_int, c.c_int]
L_.lua_tolstring.argtypes = [c.c_void_p, c.c_int, c.c_void_p]
L_.lua_tolstring.restype = c.c_char_p
L_.lua_settop.argtypes = [c.c_void_p, c.c_int]
L = L_.luaL_newstate()
L_.luaL_openlibs(L)


def run(path, call=True):
    rc = L_.luaL_loadfile(L, path.encode())
    if rc == 0 and call:
        rc = L_.lua_pcall(L, 0, 0, 0)
    if rc:
        sys.exit("FAIL %s: %s" % (path, L_.lua_tolstring(L, -1, None).decode(errors="replace")))
    L_.lua_settop(L, 0)


os.chdir(root)
files = glob.glob("scripts/globals/chocobo_digging*.lua") + [
    f for f in glob.glob("scripts/zones/*/Zone.lua") if b"chocoboDig(" in open(f, "rb").read()]
for f in files:
    run(f, call=False)
print("syntax ok:", len(files), "files")
run(os.path.join(os.path.dirname(os.path.abspath(__file__)), "test_digging.lua"))
