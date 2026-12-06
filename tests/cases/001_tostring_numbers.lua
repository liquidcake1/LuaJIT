-- commit: base
-- category: base
-- reason: Number to string conversion uses the CRT. Noita uses MSVCR120.
for _, v in ipairs{1/3, 2^53, 2^63, -2^-1074, 1e300*10, -(0/0), 0/0, -0, 1e15, 1e16, 123456789012345678} do
  print(tostring(v), string.format("%.17g|%g|%e|%a", v, v, v, 0))
end
print(string.format("%5.2f|%-8d|%x|%X|%o|%c%c", 3.14159, 42, 255, 255, 8, 65, 66))
