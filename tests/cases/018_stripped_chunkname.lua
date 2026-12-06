-- commit: e2e0b1dd
-- category: same
-- reason: string.dump() in 2.0 does not strip. No difference found.
local bc = string.dump(function() error("x") end)
local f = loadstring(bc)
local ok, e = pcall(f)
print(ok, #tostring(e) > 0, debug.getinfo(f, "S").short_src == "?")
