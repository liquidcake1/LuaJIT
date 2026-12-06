-- commit: 9cdd5a94
-- category: revert
-- reason: Old string.dump() drops template keys that have dynamic values.
local function f(x) return {a = 1, b = x, c = 3, d = x, e = 5} end
local g = loadstring(string.dump(f))
local o = {}
for k in pairs(g(2)) do o[#o + 1] = k end
print(#string.dump(f), table.concat(o, " "))
