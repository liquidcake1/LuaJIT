-- commit: a68c4118
-- category: revert
-- reason: The GC step size for tables without a hash part changed.
jit.off()  -- Trace allocations change the step count.
collectgarbage()
collectgarbage("stop")
local keep = {}
for i = 1, 20000 do keep[i] = {i} end
collectgarbage("restart")
collectgarbage("setpause", 100)
collectgarbage("setstepmul", 100)
local n = 0
repeat n = n + 1 until collectgarbage("step", 1) or n > 100000
print("steps", n)
