-- commit: fb61f7cb
-- category: revert
-- reason: Old jit.util.funcinfo() has no "proto" field.
local fi = jit.util.funcinfo(function() end)
local k = {}
for key in pairs(fi) do k[#k + 1] = key end
table.sort(k)
print(table.concat(k, " "))
