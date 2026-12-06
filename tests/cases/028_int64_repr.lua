-- commit: 8a5e398c
-- category: same
-- reason: The string of INT64_MIN does not change.
print(tostring(-9223372036854775807LL - 1), tostring(-(-9223372036854775807LL - 1)))
print(tostring(0x8000000000000000ULL), tostring(-1LL), tostring(-1ULL))
