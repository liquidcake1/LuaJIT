-- commit: e5604875
-- category: revert
-- reason: Old parser gives inf or 0 for very large exponents. New parser gives an error.
local inputs = {
  "1e1048576", "1e-1048576", "1e999999999999", "-1e1048576", "0.5e-2000000",
  "1" .. ("0"):rep(300) .. "e-1048576", "1e" .. ("9"):rep(100),
  "123456789012345678901234567890e10", "9007199254740993", "4.9e-324",
  "1" .. ("0"):rep(40) .. "e-20", "0.1e400", "12345678901234567890123e300",
  "1.7976931348623157e308", "2.2250738585072011e-308",
}
for _, s in ipairs(inputs) do
  local n = tonumber(s)
  print(#s, n and string.format("%.17g", n) or "nil")
end
local f = loadstring("return 1" .. ("0"):rep(30) .. "e5")
print(string.format("%.17g", f()))
