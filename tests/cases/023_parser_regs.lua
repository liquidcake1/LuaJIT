-- commit: aef4eddd 2f3f0788
-- category: same
-- reason: No difference found for parser register allocation.
local t = {1, 2, 3}
local n = 0
for k, v in next, t, nil, 99, 98 do n = n + v end
print(n)
local a, b = 1, 2
local function f() return 3 end
print(a < f(), f() < b, (a == f()) == false)
