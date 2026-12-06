-- commit: base
-- category: base
-- reason: Basic string library behavior.
print(("%q"):format("a\0b\r\n\"\\\1\255"))
print(("hello world"):find("o w"), ("hello"):gsub("l", "L"), ("x"):rep(3, ","))
print(("abc"):byte(-1, 10), ("abc"):sub(-100, 100), ("%d"):format(3.7))
print(tostring(nil), tostring(true), type(tostring(print)))
print(table.concat({1, 2.5, "x"}, "-"), select("#", unpack({1, nil, 3})))
print(string.format("%s|%10.3s|%-5s|", "abc", "abcdef", "z"))
print(pcall(string.format, "%d", "x"), pcall(string.format, "%d", 2^31))
print(math.fmod(-7, 3), -7 % 3, 7 % -3, math.max(1, 2, 0), math.min(3, 1, 2), 2^0.5)
