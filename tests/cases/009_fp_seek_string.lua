-- commit: d508715a
-- category: revert
-- reason: Old fp:seek() does not convert a string offset to a number.
local fn = "seek_test.tmp"
local f = io.open(fn, "w+b")
f:write("0123456789")
print(pcall(f.seek, f, "set", "3"))
print(f:seek("set", 4), f:read(2))
f:close()
os.remove(fn)
