-- commit: 27a6fee8 4c35a42d
-- category: same
-- reason: No difference found for these uses of ffi.metatype().
local ffi = require("ffi")
ffi.cdef[[typedef struct { int x; } pt_t; typedef pt_t pt2_t; typedef int __attribute__((aligned(8))) aint_t;]]
print(pcall(ffi.metatype, "pt2_t", {__index = {get = function(p) return p.x end}}))
local ok, v = pcall(function() return ffi.new("pt_t", 7):get() end)
print(ok, v)
print(pcall(ffi.metatype, "aint_t", {}))
