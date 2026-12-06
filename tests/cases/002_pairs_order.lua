-- commit: base
-- category: base
-- reason: Mods can depend on the order of pairs().
local t = {}
for i = 1, 40 do t["key" .. i] = i end
for i = 1, 20 do t[i * 7] = i end
t[1.5] = true; t[-0.25] = true; t[true] = 1; t[false] = 0
local o = {}
for k in pairs(t) do o[#o + 1] = tostring(k) end
print(table.concat(o, " "))
local u = {a = 1, b = 2, c = 3, d = 4, e = 5}
u.c = nil; u.f = 6
o = {}
for k in pairs(u) do o[#o + 1] = k end
print(table.concat(o, " "))
