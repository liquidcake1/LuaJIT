-- commit: 430d9f8f
-- category: revert
-- reason: Old string.format() drops the output of a "%c" with value 0.
local s = string.format("a%cb%c", 0, 65)
print(#s, (s:gsub("%z", "<0>")))
