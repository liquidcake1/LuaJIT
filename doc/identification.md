# Identification of the Noita build

This file records how the upstream source of the Noita `lua51.dll` was found.
It also records the build configuration.

## Result

| Item | Value |
|---|---|
| Upstream commit | `69e5342e` (RELEASE LuaJIT-2.0.4, 2015-05-14) |
| Equivalent commit | `72347895` (changes x64 code only, so the x86 DLL is the same) |
| Architecture | x86 (PE32), Windows |
| Compiler | MSVC 2013 (linker 12.0) |
| C runtime | `MSVCR120.dll` |
| Floating point | SSE2 for C code. `__SSE2__` is not defined. |
| Interpreter | x87 variant of `vm_x86.dasc` (no `-D SSE` for DynASM) |
| JIT compiler | Enabled |
| FFI | Enabled |
| Lua 5.2 extensions | Disabled |
| Local changes | Internal `static` functions are exported. No other change was found. |

## Evidence

### 1. Version string

The DLL contains `"LuaJIT 2.0.4"` and `luaJIT_version_2_0_4`.
On the `v2.0` branch, the version string changes only in release commits.
Thus the source is between `69e5342e` (2.0.4) and `0bf80b07` (2.0.5).
There are 69 commits in this range.

The PE time stamp is 2023-12-27. This is the link time. It is not the source date.

### 2. Output of buildvm

`buildvm` makes the interpreter code and some data tables.
Its output does not depend on the C compiler.
`tools/fingerprint.py` builds this output for each commit and searches the DLL for it.

| Commit | Interpreter bytes that differ | Tables not found |
|---|---|---|
| `880ca300` (2.0.3) | 7943 | 1 of 19 |
| `69e5342e` (2.0.4) to `0bf80b07` (2.0.5) | 0 | 0 of 19 |
| `380e4409` (2019) | 2 | 0 of 19 |
| `d7b8df8e` (v2.0 head) | 5360 | 2 of 19 |

The match uses the interpreter built without `__SSE2__`.
Thus the Noita interpreter is the x87 variant.

To run the check:

```sh
python3 -I tools/fingerprint.py ../lua51.dll /tmp/fp --range 69e5342e..0bf80b07
```

### 3. Export table

The DLL exports `io_file_iter`, `io_file_read` and other `static` functions of `lib_io.c`.
It does not export `io_file_lines`. Commit `575bfe50` (2015-07-10) added this function.
This agrees with a commit before `575bfe50`.

### 4. Behaviour

The JIT compiler of the Noita DLL gives `bit.tobit(2^53 + 1 + 1) == 2` in a hot loop.
Commit `7f454aed` (2015-06-10) changed this result to 1.
Thus the source is before `7f454aed`.
Test case: `tests/cases/014_tobit_narrowing.lua`.

The remaining commits are `69e5342e` and `72347895`.
`72347895` changes x64 code only. Thus the two commits give the same x86 DLL.

### 5. Local changes

A pure 2.0.4 build with the flags in `build.sh` gives the Noita result for all test cases, with two exceptions:

- A GC step count in JIT mode changes by 1, because allocation sizes change.
  The test for the step count runs with the JIT compiler off.
- The conversion of negative numbers to `uint64_t` is different.
  The 2.0.4 source has a special path for MSVC (`_MSC_VER`). A mingw build does not use it.

The DLL exports about 110 internal `static` functions. Noita imports them.
This is the only local change that was found.

## Build configuration

These items have an effect on results. `build.sh` copies them.

1. **C runtime.** `MSVCR120.dll` formats numbers. For example, `%e` gives three exponent digits (`1e+015`).
2. **No mingw printf.** `-D__USE_MINGW_ANSI_STDIO=0` keeps the MSVCR120 functions.
3. **SSE2 for C code.** MSVC 2013 uses `/arch:SSE2` by default. x87 code gives different `math.random()` sequences.
4. **No `__SSE2__` define.** MSVC does not define it. Thus:
   - DynASM builds the x87 interpreter.
   - `lj_num2int()` rounds to the nearest integer. It does not truncate.
5. **MSVC FP to integer conversion.** Old code has an `_MSC_VER` path in `lj_num2u64()`.
   The patch keeps this behaviour for the mingw build.
