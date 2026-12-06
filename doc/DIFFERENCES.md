# Differences from upstream LuaJIT

This file lists each difference between this DLL and the latest upstream LuaJIT.

- **Reference:** the upstream `v2.0` branch, commit `d7b8df8e` (2026-11-19).
  An unchanged upstream build uses the default flags of `src/Makefile` for mingw.
- **Target:** the behaviour of the Noita DLL (LuaJIT 2.0.4, `69e5342e`, MSVC 2013).

The `v2.1` branch has more features, for example `table.new` and `string.buffer`.
This DLL does not have them, because the Noita DLL does not have them.
This file does not list the `v2.1` features.

Update this file in each commit that changes behaviour.

## Build configuration

### D1. C runtime is MSVCR120

- **Area:** number formatting, number parsing in the C library, files, time.
- **Noita:** links `MSVCR120.dll`. For example, `string.format("%e", 1e15)` gives `1.000000e+015`.
- **Upstream:** a mingw build links `msvcrt.dll`, and mingw can replace `printf`. It gives `1.000000e+15`.
- **Source:** `build.sh` (`-mcrtdll=msvcr120`, `-D__USE_MINGW_ANSI_STDIO=0`).
- **Test:** `001_tostring_numbers.lua`, `027_strings.lua`.

### D2. x87 interpreter

- **Area:** interpreter results for math fast functions, for example `math.ceil()` and `math.floor()`.
- **Noita:** MSVC does not define `__SSE2__`. Thus DynASM builds the x87 interpreter.
- **Upstream:** the default mingw flags give the x87 interpreter too. A build with `-msse2` gives the SSE2 interpreter.
- **Source:** `build.sh` (`-U__SSE2__`).
- **Test:** `008_math_ceil_sign.lua`.

### D3. Number to integer conversion rounds

- **Area:** library functions that take an integer argument, for example `string.rep()` and `string.sub()`.
- **Noita:** `lj_num2int()` rounds to the nearest integer. `("x"):rep(2.7)` gives `xxx`.
- **Upstream:** the default mingw flags give the same result. A build with `__SSE2__` truncates and gives `xx`.
- **Source:** `build.sh` (`-U__SSE2__`).
- **Test:** `030_num2int_rounding.lua`.

### D4. SSE2 code for C functions

- **Area:** floating point results of C code, for example the seed of `math.random()`.
- **Noita:** MSVC 2013 uses SSE2 by default.
- **Upstream:** the default mingw flags for x86 use x87 code. It gives different `math.random()` sequences.
- **Source:** `build.sh` (`-msse -msse2 -mfpmath=sse`).
- **Test:** `003_math_random.lua`.

## Exports and ABI

### D5. Internal functions are exported

- **Area:** DLL export table.
- **Noita:** Noita imports 116 internal functions by name, for example `lj_cf_os_time`, `io_file_read` and `ll_load`.
  The Noita DLL exports them. All 172 imported symbols are in `src/lua51_noita.def`.
- **Upstream:** these functions are `static`. The DLL exports only the Lua C API.
- **Source:** `src/lua51_noita.def`, `LJ_NOITA_EXPORT` in `src/lj_def.h`, `LJLIB_CF` in `src/lj_lib.h`, `src/Makefile`.
- **Test:** `run.py` checks the exports. `031_noita_internal_calls.lua` calls the `lj_cf_*` functions.

### D6. Signatures of io_stdfile, io_file_read and io_file_write

- **Area:** C ABI of exported functions.
- **Noita:** `FILE *io_stdfile(lua_State *, ptrdiff_t)`, `int io_file_read(lua_State *, FILE *, int)`,
  `int io_file_write(lua_State *, FILE *, int)`.
- **Upstream:** commit `8430f774` changed `FILE *` to `IOFileUD *` in these three functions.
  The fix for `io.close()` in that commit stays. It does not need the new signatures.
- **Source:** `src/lib_io.c`.
- **Test:** `run.py` calls these functions from C (`runner.exe --abi`).

## Reverted behaviour

These changes undo an upstream commit, or give its old result with safe code.

### D7. JIT narrowing of bit.tobit()

- **Area:** JIT compiler, `bit.tobit()` and other bit operations of a sum.
- **Noita:** the JIT compiler converts up to two operands of a sum to integers.
  In a hot loop, `bit.tobit(2^53 + 1 + 1)` gives `2`. The interpreter gives `0`.
- **Upstream:** commit `7f454aed` allows one conversion only. The compiled code gives `1`.
- **Safety:** the change has an effect on an integer result only. Commit `e45fd4cb` (stack limit) stays.
- **Source:** `src/lj_opt_narrow.c`.
- **Test:** `014_tobit_narrowing.lua`.

### D8. GC step size for tables without a hash part

- **Area:** garbage collector pacing. `collectgarbage("step")` and the time of finalizers.
- **Noita:** the GC counts one hash node for a table without a hash part.
- **Upstream:** commit `a68c4118` counts zero hash nodes. Thus a GC cycle needs fewer steps.
- **Safety:** the change has an effect on the GC work estimate only.
- **Source:** `src/lj_gc.c`.
- **Test:** `012_gc_step.lua`.

### D9. No "proto" field in jit.util.funcinfo()

- **Area:** `jit.util.funcinfo()`.
- **Noita:** the result table of a Lua function has no `proto` field.
- **Upstream:** commit `fb61f7cb` adds `proto`. Its value is an internal prototype object.
- **Safety:** the change removes an internal object from Lua code. This does not make the DLL less safe.
- **Source:** `src/lib_jit.c`.
- **Test:** `013_funcinfo_proto.lua`.

### D10. Conversion of FP numbers to uint64_t

- **Area:** FFI conversions to `uint64_t` in the interpreter and in JIT constant folding.
- **Noita:** the MSVC path of 2.0.4. A negative number converts as `int64_t`.
  `ffi.cast("uint64_t", -1)` gives `18446744073709551615ULL`.
- **Upstream:** commit `f5d424af` uses the JIT backend rule. `ffi.cast("uint64_t", -1)` gives `9223372036854775808ULL`.
- **Note:** compiled code gives the upstream result in both DLLs. The Noita DLL has the same difference between the interpreter and compiled code.
- **Safety:** the change has an effect on the integer result only.
- **Source:** `src/lj_obj.h`.
- **Test:** `022_ffi_u64_conv.lua`.

### D11. string.format() with "%c" and 0

- **Area:** `string.format()`.
- **Noita:** the output of each conversion stops at the first zero byte. `string.format("a%cb", 0)` gives `ab`.
- **Upstream:** commit `430d9f8f` keeps the zero byte. The result is `a\0b`.
- **Safety:** the old length comes from `strlen()` on the same buffer. It is never longer than the output.
- **Source:** `src/lib_string.c`.
- **Test:** `005_string_format_c0.lua`.

### D12. tonumber("-0") gives +0

- **Area:** conversion of decimal integer strings to numbers: `tonumber()` and string arithmetic.
- **Noita:** `tonumber("-0")` and `"-0" + 0` give `+0`. `1 / tonumber("-0")` gives `inf`.
- **Upstream:** commit `45a7e507` gives `-0`.
- **Safety:** the old code negated a signed integer, which is undefined behavior for `-2147483648`.
  The new code negates with unsigned arithmetic. The result is the same as the MSVC result.
- **Source:** `src/lj_strscan.c`.
- **Test:** `006_tonumber_minus_zero.lua`.

### D13. print() ignores __tostring of numbers

- **Area:** `print()`.
- **Noita:** `print()` writes numbers directly when the global `tostring` is the built-in function.
  A `__tostring` metamethod for numbers (set with `debug.setmetatable(0, mt)`) has no effect on `print()`.
- **Upstream:** commit `46a1b268` calls `tostring()` when numbers have a metatable.
- **Safety:** both paths only read the arguments.
- **Source:** `src/lib_base.c`.
- **Test:** `007_print_number_tostring.lua`.

### D14. Large exponents in number strings

- **Area:** number parsing: `tonumber()`, string arithmetic and number literals.
- **Noita:** the exponent saturates at 655359. `tonumber("1e1048576")` gives `inf` and `tonumber("1e-1048576")` gives `0`.
- **Upstream:** commit `e5604875` rejects an exponent of 2^20 or more. These calls give `nil`.
- **Safety:** the saturated exponent is below the upstream limit. Thus the range of the internal exponent is the same as upstream.
  The upstream limit on fraction digits stays. A string with more than 2^20 fraction digits gives `nil`.
  The Noita DLL accepts it. See test `032_long_fraction.lua`.
- **Source:** `src/lj_strscan.c`.
- **Test:** `011_decimal_parse.lua`, `032_long_fraction.lua`.

### D15. Size and alignment of reference types

- **Area:** FFI: `ffi.alignof()` and `sizeof()` in C declarations.
- **Noita:** both measure the reference itself. `ffi.alignof("double &")` gives `4`.
  `sizeof(double &)` in `ffi.cdef` gives `4`.
- **Upstream:** commits `36b2962d` and `899093a9` measure the referenced type. The results are `8` and `8`.
- **Safety:** the change has an effect on constant values only. Allocation sizes use the same values in both cases.
- **Source:** `src/lib_ffi.c`, `src/lj_cparse.c`, `src/lj_ctype.c`, `src/lj_ctype.h`.
- **Test:** `016_ffi_ref_sizes.lua`.

### D16. fp:seek() does not convert a string offset

- **Area:** `file:seek()`.
- **Noita:** a string offset gives the error `bad argument #3 to '?' (number expected, got string)`.
- **Upstream:** commit `d508715a` converts a numeric string to a number.
- **Safety:** the old code checks the type and gives an error.
- **Source:** `src/lib_io.c`, `src/Makefile.dep`.
- **Test:** `009_fp_seek_string.lua`.

### D17. string.dump() of table templates

- **Area:** `string.dump()`. The order of `pairs()` for tables made by loaded bytecode.
- **Noita:** a template key with a dynamic value is not saved. For example, `{a = 1, b = x}` saves only `a`.
  The size and key order of the new table are then different.
- **Upstream:** commit `9cdd5a94` saves all template keys.
- **Safety:** the loader reads the same format in both cases. The missing keys are set at run time.
- **Source:** `src/lj_bcwrite.c`.
- **Test:** `017_dump_template_tables.lua`.

### D18. Version is 2.0.4

- **Area:** `jit.version`, `jit.version_num`, the `luaJIT_version_*` symbol and the `luajit` banner.
- **Noita:** `LuaJIT 2.0.4` and `20004`.
- **Upstream:** commit `50e0fa03` uses rolling releases. The version is `LuaJIT 2.0.<release>` and `jit.version_num` is `20099`.
- **Note:** the version does not identify this DLL. Use the SHA-256 hash in `build/lua51.dll.sha256` from the release build.
- **Source:** `src/luajit_rolling.h`.
- **Test:** `026_jit_version.lua`.

## Local hardening

These changes are not in upstream LuaJIT or in the Noita DLL.

### D19. Bytecode is never loaded

- **Area:** all load functions: `lua_load()`, `luaL_loadbuffer()`, `luaL_loadbufferx()`, `luaL_loadfile()`, `luaL_loadstring()`,
  and thus `loadstring()`, `loadfile()`, `dofile()`, `load()` and `require()`.
- **Noita:** a chunk that starts with the bytecode signature (`\27LJ`) is loaded as bytecode, unless the mode excludes `b`.
- **Upstream:** the same as Noita.
- **This DLL:** each load of a bytecode chunk fails with `cannot load bytecode: disabled in this build` (status `LUA_ERRSYNTAX`).
  This is true for all modes, also for `"b"` and `"bt"`. `string.dump()` still makes bytecode.
- **Reason:** LuaJIT 2.0 has no bytecode verifier. Crafted bytecode can read and write all memory.
  A safe mod can supply a bytecode file without `loadstring()`, for example with `ModTextFileSetContent()`. The game then loads it with `dofile()`.
  Noita does not ship bytecode files.
- **Source:** `src/lj_load.c`, `src/lj_errmsg.h`.
- **Test:** `033_reject_bytecode.lua`. `run.py` also calls `luaL_loadbufferx()` with each mode (`runner.exe --bytecode`).
  `017_dump_template_tables.lua` compares the dump bytes, because it cannot load the dump.
