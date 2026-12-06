-- commit: base
-- category: base
-- reason: Noita imports lj_cf_* functions and calls them directly. The runner puts them in _noita.
require("ffi")  -- The lj_cf_ffi_* functions need the FFI state. Noita calls luaopen_ffi.
local n = _noita
local k = {}
for name in pairs(n) do k[#k + 1] = name end
print(#k)
print(n.os_time{year = 2001, month = 2, day = 3, hour = 4, min = 5, sec = 6, isdst = false})
print(n.os_date("!%Y-%m-%d %H:%M:%S", 86400 * 365), n.os_difftime(10, 4), n.os_getenv("NOITA_NO_SUCH_VAR"))
print(type(n.os_clock()), n.os_setlocale(nil))
print((n.debug_traceback("tb", 1):gsub("\n.*", "")), n.debug_getinfo(print, "S").what)
print(n.debug_getmetatable("").__index == string, n.debug_getregistry ~= nil)
print(n.ffi_sizeof("int"), n.ffi_alignof("double"), n.ffi_abi("32bit"), n.ffi_abi("win"))
print(tostring(n.ffi_typeof("int[3]")), n.ffi_istype("int", n.ffi_new("int", 5)))
print(n.package_searchpath("no_such_module_x", "./?.lua"))
print(pcall(n.package_require, "no_such_module_x"))
