-- commit: 72d2061a 295d45fb
-- category: same
-- reason: MSVCR120 mktime() sets errno for -1. Thus the result does not change.
local t0 = os.time{year = 1970, month = 1, day = 2, hour = 0}
print(os.time{year = 1970, month = 1, day = 2, hour = 0, sec = -t0 - 1})
print(os.time{year = 2000, month = 1, day = 1, hour = 12, isdst = false} - os.time{year = 2000, month = 1, day = 1, hour = 0, isdst = false})
