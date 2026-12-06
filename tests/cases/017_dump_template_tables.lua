-- commit: 9cdd5a94
-- category: revert
-- reason: Old string.dump() drops template keys that have dynamic values. This DLL cannot load the dump (D19), so the case compares the bytes.
local function f(x) return {a = 1, b = x, c = 3, d = x, e = 5} end
local s = string.dump(f)
local h = 0
for i = 1, #s do h = (h * 31 + s:byte(i)) % 4294967296 end
print(#s, h)
