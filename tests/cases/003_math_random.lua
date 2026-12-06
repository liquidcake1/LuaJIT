-- commit: base
-- category: base
-- reason: Mods can depend on the random sequence for a seed.
math.randomseed(12345)
local o = {}
for i = 1, 8 do o[#o + 1] = string.format("%.12f", math.random()) end
for i = 1, 8 do o[#o + 1] = math.random(100) end
for i = 1, 4 do o[#o + 1] = math.random(-5, 5) end
print(table.concat(o, " "))
