-- commit: 7f454aed
-- category: revert
-- reason: The JIT compiler narrows bit.tobit() of a sum differently.
local bit = require("bit")
local function tb(x, y) local r for i = 1, 200 do r = bit.tobit(x + y + 1) end return r end
local function tb2(x) local r for i = 1, 200 do r = bit.band(x + 1 + 1, -1) end return r end
print(tb(2^53, 1), tb2(2^53), tb(2^52 + 0.5, 0.5))
