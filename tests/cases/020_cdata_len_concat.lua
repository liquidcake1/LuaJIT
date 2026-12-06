-- commit: cc4bbec4
-- category: same
-- reason: No difference found for cdata length and concatenation.
local ffi = require("ffi")
print(pcall(function() return #ffi.new("int[3]") end))
print(pcall(function() return 1LL .. "x" end))
ffi.cdef[[struct lc_s { int n; };]]
ffi.metatype("struct lc_s", {__len = function(p) return p.n end, __concat = function(a, b) return "cat" end})
local o = ffi.new("struct lc_s", 5)
print(pcall(function() return #o end), pcall(function() return o .. "x" end))
