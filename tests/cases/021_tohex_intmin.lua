-- commit: 8a5e398c
-- category: keep
-- oracle: crash
-- reason: Old bit.tohex() with -2^31 digits writes out of bounds. The fix stays.
print(bit.tohex(0x1234abcd, -8), bit.tohex(0x1234abcd, 4))
print(pcall(bit.tohex, 0x1234abcd, -2^31))
