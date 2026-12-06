-- commit: 50e0fa03
-- category: revert
-- reason: Mods can read the version. Noita reports LuaJIT 2.0.4.
print(jit.version, jit.version_num, jit.arch, jit.os, _VERSION)
