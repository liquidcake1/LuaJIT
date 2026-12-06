-- commit: 45a7e507
-- category: revert
-- reason: Old tonumber("-0") gives +0.
print(1 / tonumber("-0"), 1 / tonumber("-0.0"), 1 / -0, tostring(tonumber("-0")))
print(tonumber("-2147483648"), tonumber("-2147483647"), tonumber("2147483647"), tonumber("-00"), tonumber(" -0 "))
print(1 / tonumber("-0x0"), 1 / tonumber("-0e0"), 1 / ("-0" + 0))
