-- commit: base
-- category: base
-- reason: MSVC builds convert numbers to integers with rounding. Noita has this.
print(("x"):rep(2.5), ("x"):rep(2.7), ("abcdef"):sub(1.5, 3.5), ("abc"):byte(1.6))
print(string.char(65.4, 65.6), select(2.6, "a", "b", "c"))
local t = {}
for i = 1, 5 do t[i] = i end
print(table.concat(t, ",", 1.5, 3.5), unpack(t, 1.6, 2.6))
