-- commit: f5d424af
-- category: revert
-- reason: Noita uses the MSVC conversion of FP numbers to uint64_t.
local ffi = require("ffi")
local vals = {-1, -2^63, -2^63 - 4096, 2^63, 2^64 - 2048, 2^64, -0.5, 1e30, -1e30, 1/0, -1/0, 0/0, 2^63 - 1024, -2^52}
for _, v in ipairs(vals) do
  print(v, tostring(ffi.cast("uint64_t", v)), tostring(ffi.new("uint64_t", v)))
end
-- The same conversions in a hot loop, for the JIT compiler.
local out = {}
for _, v in ipairs(vals) do
  local r
  for i = 1, 100 do r = ffi.cast("uint64_t", v + (i - i)) end
  out[#out + 1] = tostring(r)
end
print(table.concat(out, " "))
