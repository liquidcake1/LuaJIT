-- commit: e5604875
-- category: keep
-- reason: Old parser accepts more than 2^20 fraction digits. The limit of the safety fix stays.
local s = "0." .. ("0"):rep(1100000) .. "1e1100000"
print(#s, tonumber(s))
print(tonumber("0." .. ("1"):rep(1100000)))
