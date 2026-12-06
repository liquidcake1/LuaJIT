-- commit: 36b2962d 899093a9
-- category: revert
-- reason: Old ffi.alignof() and C parser sizeof() measure the reference, not the referenced type.
local ffi = require("ffi")
print(ffi.alignof("double &"), ffi.alignof("char &"), ffi.alignof("double"))
ffi.cdef[[struct sz_s { char a[sizeof(double &)]; };]]
print(ffi.sizeof("struct sz_s"))
