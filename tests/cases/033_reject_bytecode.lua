-- commit: local
-- category: keep
-- reason: The Noita DLL loads bytecode. LuaJIT has no bytecode verifier. This DLL rejects all bytecode.
local bc = string.dump(function() return 42 end)
print(#bc > 0, bc:byte(1) == 27)
print(loadstring(bc))
print(loadstring("#!header\n" .. bc))
local f = io.open("bc_test.luac", "wb") f:write(bc) f:close()
print(loadfile("bc_test.luac"))
print(pcall(dofile, "bc_test.luac"))
print(load(function() local s = bc; bc = nil; return s end))
os.remove("bc_test.luac")
print(loadstring("return 1 + 1")())
