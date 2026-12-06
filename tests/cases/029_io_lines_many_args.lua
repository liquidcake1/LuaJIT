-- commit: 575bfe50
-- category: keep
-- reason: Old io.lines() truncates the upvalue count above 255. The fix stays.
local t = {}
for i = 1, 300 do t[i] = "l" end
local f = io.open("lines_test.tmp", "w") f:write("a\nb\n") f:close()
local ok, e = pcall(function() local it = io.lines("lines_test.tmp", unpack(t)) return it() end)
print(ok, (tostring(e):gsub("^case:%d+: ", "")))
os.remove("lines_test.tmp")
