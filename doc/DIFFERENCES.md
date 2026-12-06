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
