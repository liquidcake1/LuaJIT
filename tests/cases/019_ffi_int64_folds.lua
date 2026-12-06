-- commit: e205ad0c 5ed524c0 2410b57f e4d80516 c4e15b45 7b994e0e
-- category: same
-- reason: No difference found for these JIT folds.
local ffi = require("ffi")
local function hot(f) local r for i = 1, 200 do r = f(i) end return tostring(r) end
print(hot(function() return -1LL < 1LL end), hot(function() return -1ULL > 1ULL end))
print(hot(function(i) local a, b = ffi.cast("uint32_t", -i), ffi.cast("uint32_t", -2) return (-a) / (-b) end))
print(hot(function(i) local x = ffi.new("int64_t", -i) return x end))
print(hot(function(i) local x = ffi.cast("uint32_t", 4294967295) return x + 0LL end))
print(hot(function(i) local x = -0.0 + (i - i) return 1 / (x - 0) end))
print(hot(function(i) local x = -0.0 * i return 1 / (x - (-0)) end))
