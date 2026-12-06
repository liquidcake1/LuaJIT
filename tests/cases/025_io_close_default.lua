-- commit: d87da3d5 8430f774
-- category: keep
-- reason: Old io.close() calls fclose(NULL) for a closed default output. MSVCR120 then calls the invalid parameter handler. The fix stays.
local fn = "close_test.tmp"
local f = io.open(fn, "w")
io.output(f)
print(pcall(io.close))
print(pcall(io.close))
io.output(io.stdout)
os.remove(fn)
