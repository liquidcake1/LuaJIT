# Behaviour catalogue

This file lists each upstream commit after LuaJIT 2.0.4 on the `v2.0` branch.
It gives the class of each commit for the Noita DLL.
Range: `69e5342e..d7b8df8e` (331 commits).

## Classes

| Class | Meaning | Action |
|---|---|---|
| R | The change is visible to Lua code and it is safe to undo. | Revert. Add a test. Record in [DIFFERENCES.md](DIFFERENCES.md). |
| S | The change prevents a crash, memory corruption, a sandbox escape or a denial of service. | Keep. Record in the local `SECURITY.md`. |
| J | The change corrects the JIT compiler. | Keep. See the rule below. |
| N | The change is visible on other configurations only, or the tests found no difference. | Keep. |
| B | The change is in the build system, documentation, tools or code for other platforms. | Keep. |

## Rule for JIT compiler fixes

The interpreter result is the reference result for Lua code.
An old JIT bug gives a result that is different from the interpreter, or it crashes, or it corrupts memory.
The result of such a bug depends on trace selection. Thus Lua code cannot rely on it.
Many of these bugs can also corrupt memory. It is not possible to prove that each one is safe.
Thus all JIT compiler fixes stay. There is one exception:
`7f454aed` changes only an integer result, the result is stable for a given loop, and it cannot corrupt memory.

## Commits

| Commit | Date | Subject | Class | Note |
|---|---|---|---|---|
| `72347895` | 2015-06-09 | x64: Allow building without external unwinder. | B | other platform |
| `7f454aed` | 2015-06-10 | Fix narrowing of TOBIT. | R | JIT narrowing of bit.tobit() |
| `575bfe50` | 2015-07-10 | Limit number of arguments given to io.lines() and fp:lines(). | S |  |
| `a5b1c4d9` | 2015-07-17 | FFI: Don't propagate qualifiers into subtypes of complex. | S |  |
| `424940ff` | 2015-08-20 | Fix NYICF error message. | N | message is in jit/vmdef.lua only |
| `8715ae65` | 2015-08-20 | Properly handle OOM in trace_save(). | S |  |
| `076d625d` | 2015-09-20 | Fix Cygwin support. Note: this is not a supported target. | B | Cygwin only |
| `ef087aa6` | 2015-10-01 | Fix unsinking check. | J |  |
| `2e85af88` | 2015-10-01 | Flush symbol tables in jit.dump on trace flush. | B | build, docs or tools |
| `4808e62a` | 2015-10-15 | Drop marks from replayed instructions when sinking. | J |  |
| `e5f4cb1c` | 2015-10-24 | FFI: Fix ipairs() recording. | J |  |
| `9dc785e0` | 2015-10-24 | DynASM/x86: Fix some SSE instruction templates. | B | build, docs or tools |
| `7579b161` | 2015-10-24 | DynASM/x86: Restrict shld/shrd to operands with same width. | B | build, docs or tools |
| `3639ff41` | 2015-10-24 | iOS: Disable os.execute() when building for iOS >= 8.0. | B | other platform |
| `f416cf6a` | 2015-10-24 | OSX: Switch to Clang as the default compiler. | B | other platform |
| `1393b2f6` | 2015-10-24 | Update build instructions. | B | build, docs or tools |
| `7991a669` | 2015-11-04 | Extend Valgrind suppressions for non-inlined C code. | B | build, docs or tools |
| `367cba29` | 2015-11-04 | DynASM/x86: Add rdpmc instruction. | B | build, docs or tools |
| `3d4c9f96` | 2015-11-26 | FFI: Fix SPLIT pass for CONV i64.u64. | J |  |
| `a4438896` | 2016-02-10 | Don't allocate unused 2nd result register in JIT compiler backend. | J |  |
| `db1b399a` | 2016-03-03 | Bump copyright date to 2016. | B | no code change in the DLL |
| `ddadbe80` | 2016-03-22 | Fix compiler warnings. | B | build, docs or tools |
| `7e05355a` | 2016-03-22 | Fix install for cross-builds. | B | build, docs or tools |
| `e23fc108` | 2016-03-28 | Fix display of NULL (light)userdata in -jdump. | B | build, docs or tools |
| `9531eb23` | 2016-03-28 | Windows: Remove intermediate files at end of build. | B | build, docs or tools |
| `62af1015` | 2016-03-30 | MIPS: Fix use of ffgccheck delay slots in interpreter. | B | other platform |
| `4ab6367b` | 2016-04-03 | Cygwin: Allow cross-builds to non-Cygwin targets. | B | other platform |
| `1c6fd13d` | 2016-04-03 | Fix recording of select(n, ...) with off-trace varargs | N | tested, same |
| `e5b5e079` | 2016-04-14 | MIPS: Fix BC_ISNEXT fallback path. | B | other platform |
| `73680a5f` | 2016-04-18 | x86/x64: Search for exit jumps with instruction length decoder. | J |  |
| `cc4f5d05` | 2016-04-18 | Whitespace. | B | no code change in the DLL |
| `2f0001fa` | 2016-04-21 | Fix handling of non-numeric strings in arithmetic coercions. | N | tested, same |
| `7b26e9c9` | 2016-04-24 | Fix GCC 6 -Wmisleading-indentation warnings. | B | no code change in the DLL |
| `f05280e4` | 2016-05-06 | x86/x64: Fix instruction length decoder. | J |  |
| `5837c2a2` | 2016-05-20 | Remove assumption that lj_math_random_step() doesn't clobber FPRs. | J |  |
| `37e1e703` | 2016-05-20 | Add guard for obscure aliasing between open upvalues and SSA slots. | J |  |
| `747feb6e` | 2016-05-23 | x86: Don't spill an explicit REF_BASE in the IR. | J |  |
| `a5f8a481` | 2016-06-03 | Don't try to record outermost pcall() return to lower frame. | J |  |
| `32063075` | 2016-06-03 | Fix Valgrind suppressions. | B | build, docs or tools |
| `a7bec69a` | 2016-06-05 | Fix PHI remarking in SINK pass. | J |  |
| `aef4eddd` | 2016-06-27 | Drop leftover regs in 'for' iterator assignment, too. | S |  |
| `1914de71` | 2016-07-17 | Fix unused vars etc. in internal Lua files. | B | build, docs or tools |
| `b74ddaf1` | 2016-07-17 | Fix for cdata vs. non-cdata arithmetics/comparisons. | J |  |
| `6be5ffdf` | 2016-07-17 | Adjust comment with defines. | B | no code change in the DLL |
| `02b9b559` | 2016-07-31 | Revert "OSX: Switch to Clang as the default compiler." | B | build, docs or tools |
| `9910deda` | 2016-09-19 | Initialize uv->immutable for upvalues of loaded chunks. | S |  |
| `8ada57eb` | 2016-09-19 | Looks like COLORTERM has gone out of fashion. | B | build, docs or tools |
| `fcc82448` | 2016-10-02 | ARM: Fix BLX encoding for Thumb interworking calls. | B | other platform |
| `a68c4118` | 2016-10-13 | Fix GC step size calculation. | R | GC step size |
| `c3cae041` | 2016-11-21 | Update contact info. | B | build, docs or tools |
| `fb61f7cb` | 2016-12-15 | Add "proto" field to jit.util.funcinfo(). | R | jit.util.funcinfo() proto field |
| `a2013dd3` | 2017-01-17 | Fix cross-endian jit.bcsave for MIPS target. | B | build, docs or tools |
| `a1e13fa6` | 2017-01-17 | Fix HTML formatting. | B | build, docs or tools |
| `b93a1dd0` | 2017-01-17 | Bump copyright date to 2017. | B | no code change in the DLL |
| `1abd7799` | 2017-02-20 | MIPS: Backport workaround for compact unwind tables. | B | other platform |
| `ee33a1f9` | 2017-02-20 | MIPS: Fix emitted code for U32 to float conversion. | B | other platform |
| `892d370e` | 2017-02-20 | MIPS: Don't use RID_GP as a scratch register. | B | other platform |
| `a9740d9e` | 2017-03-08 | DynASM: Fix warning. | B | build, docs or tools |
| `eef77a6d` | 2017-03-08 | Fix annoying warning, due to deterministic binutils configuration. | B | build, docs or tools |
| `3ab9f5a1` | 2017-03-08 | Remove internal __mode = "K" and replace with safe check. | S |  |
| `ff648369` | 2017-03-08 | Fix out-of-scope goto handling in parser. | S |  |
| `4e308361` | 2017-03-08 | Fix overly restrictive range calculation in mcode allocation. | S |  |
| `d62459fc` | 2017-03-08 | Limit mcode alloc probing, depending on the available pool size. | S |  |
| `f50bf758` | 2017-03-08 | Remove unnecessary mcode alloc pointer check. | S |  |
| `e205ad0c` | 2017-03-30 | FFI: Fix FOLD rules for int64_t comparisons. | N | tested, same |
| `247b3624` | 2017-04-07 | OSX: Fix build with recent XCode. | B | other platform |
| `02b4b1e5` | 2017-04-17 | Add workaround for MSVC 2015 stdio changes. | B | build, docs or tools |
| `ae0d438f` | 2017-05-01 | Update changelog. | B | build, docs or tools |
| `0bf80b07` | 2017-05-01 | RELEASE LuaJIT-2.0.5 | B | release number; see 50e0fa03 |
| `1c89933f` | 2017-05-09 | Fix LJ_MAX_JSLOTS assertion in rec_check_slots(). | B | no code change in the DLL |
| `630ff319` | 2017-05-17 | Add missing LJ_MAX_JSLOTS check. | J |  |
| `7381b620` | 2017-06-07 | MIPS: Use precise search for exit jump patching. | B | other platform |
| `c7c3c4da` | 2017-06-07 | MIPS: Fix handling of spare long-range jump slots. | B | other platform |
| `82151a45` | 2017-06-12 | Modify fix for warning from 'ar'. | B | build, docs or tools |
| `f3d75075` | 2017-08-18 | Use https for freelists.org links. | B | build, docs or tools |
| `0c0e7b16` | 2017-09-20 | DynASM/x86: Fix potential REL_A overflow. | B | build, docs or tools |
| `9f0caad0` | 2017-11-08 | Fix FOLD rule for strength reduction of widening. | J |  |
| `7dbf0b05` | 2017-11-16 | Fix saved bytecode encapsulated in ELF objects. | B | build, docs or tools |
| `430d9f8f` | 2018-01-14 | Fix string.format("%c", 0). | R | string.format("%c", 0) result |
| `c88602f0` | 2018-01-18 | Fix LuaJIT API docs for LUAJIT_MODE_*. | B | build, docs or tools |
| `b03a56f2` | 2018-01-29 | FFI: Don't assert on #1LL (5.2 compatibility mode only). | N | Lua 5.2 mode only |
| `d4ee8034` | 2018-01-29 | Fix GCC 7 -Wimplicit-fallthrough warnings. | B | no code change in the DLL |
| `03cd5aa7` | 2018-01-29 | Clear stack after print_jit_status() in CLI. | B | build, docs or tools |
| `046129db` | 2018-02-27 | Fix rechaining of pseudo-resurrected string keys. | S |  |
| `02b52198` | 2018-04-22 | FFI: Add tonumber() specialization for failed conversions. | J |  |
| `cf7a0540` | 2018-04-25 | Bump copyright date to 2018. | B | build, docs or tools |
| `f5d424af` | 2018-05-20 | FFI: Make FP to U64 conversions match JIT backend behavior. | R | FP to uint64_t conversion |
| `fb5e522f` | 2018-05-20 | x86/x64: Check for jcc when using xor r,r in emit_loadi(). | J |  |
| `b025b01c` | 2018-06-05 | PPC/NetBSD: Fix endianess check. | B | other platform |
| `3404183e` | 2019-01-10 | Better detection of MinGW build. | B | build, docs or tools |
| `380e4409` | 2019-01-10 | Fix overflow of snapshot map offset. | J |  |
| `20e4c529` | 2019-01-10 | DynASM/PPC: Fix shadowed variable. | B | other platform |
| `5c911998` | 2019-01-10 | DynASM/MIPS: Fix shadowed variable. | B | other platform |
| `61464b0a` | 2019-01-10 | Fix MinGW build. | B | build, docs or tools |
| `5802ab56` | 2019-04-29 | ARM: Fix condition code check fusion. | B | other platform |
| `9bd5a722` | 2019-04-29 | ARM: Fix GCC 7 -Wimplicit-fallthrough warnings. | B | other platform |
| `d4c0c6e1` | 2019-05-09 | Fix TNEW load forwarding with instable types. | J |  |
| `51e01393` | 2019-07-05 | MIPS: Fix delay slot hint. | B | other platform |
| `0cd643d7` | 2019-08-10 | Fix debug.getinfo() argument check. | S |  |
| `20ac817a` | 2019-08-30 | Fix bytecode dump unpatching. | S |  |
| `c4e15b45` | 2019-11-10 | Fix narrowing of conversions to U32. | N | tested, same |
| `3ece3a3e` | 2019-12-08 | More recent MSVC is partially C99 compliant. | B | MSVC only |
| `c6c6e3b4` | 2019-12-08 | Update MSVC build script and docs. | B | build, docs or tools |
| `a75d13c6` | 2019-12-08 | Add note about the unsuitabilty of math.random() for crypto. | B | build, docs or tools |
| `08272de5` | 2019-12-08 | Update Android and iOS build docs. | B | build, docs or tools |
| `c43b6a91` | 2019-12-08 | Fix MinGW make clean. | B | build, docs or tools |
| `eba58685` | 2019-12-08 | Build MinGW import library, too. | B | build, docs or tools |
| `8961a92d` | 2019-12-08 | OSX: Don't set a default MACOSX_DEPLOYMENT_TARGET. | B | other platform |
| `44382e83` | 2019-12-08 | OSX: Use __thread attribute. | B | other platform |
| `478bcfe5` | 2019-12-08 | FFI: Workaround for platform dlerror() returning NULL. | S |  |
| `1d1bac5a` | 2019-12-08 | FFI: Add missing write barrier on C library index update. | S |  |
| `e0388e6c` | 2019-12-08 | Fix stack check when recording BC_VARG. | J |  |
| `16e5605e` | 2019-12-08 | Prevent integer overflow while parsing long strings. | S |  |
| `46a1b268` | 2019-12-08 | Add stricter check for print() vs. tostring() shortcut. | R | print() ignores number __tostring |
| `41a25efc` | 2019-12-08 | Fix declarations of _BitScanForward/_BitScanReverse. | B | MSVC only |
| `324aef08` | 2019-12-08 | Typo. | B | no code change in the DLL |
| `de48d000` | 2019-12-08 | Fix hash table chaining (again). | S |  |
| `45a7e507` | 2019-12-08 | Fix tonumber("-0"). | R | tonumber("-0") result |
| `82033996` | 2020-01-13 | Fix embedded bytecode loader. | S |  |
| `38a5ed4b` | 2020-01-20 | Bump copyright date. | B | no code change in the DLL |
| `62903bac` | 2020-01-22 | Fix C file generation in jit.bcsave. | B | build, docs or tools |
| `18c9cf7d` | 2020-01-25 | Fix POSIX install with missing or incompatible ldconfig. | B | build, docs or tools |
| `bd907032` | 2020-01-26 | Documentation cleanup. | B | build, docs or tools |
| `522d2073` | 2020-02-02 | x86/x64: Fix loop realignment. | J |  |
| `e613105c` | 2020-03-20 | Fix write barrier for lua_setupvalue() and debug.setupvalue(). | S |  |
| `db0b7ec1` | 2020-04-28 | Fix Windows make clean. | B | build, docs or tools |
| `179cf2eb` | 2020-04-28 | Fix overflow check in unpack(). | S |  |
| `cc4bbec4` | 2020-05-08 | FFI: Always fall back to metamethods for cdata length/concat. | N | tested, same |
| `2f3f0788` | 2020-05-22 | Fix bytecode register allocation for comparisons. | S |  |
| `f5b0fff5` | 2020-06-07 | Fix debug.debug() for non-string errors. | S |  |
| `53f82e6e` | 2020-07-12 | Fix frame traversal for __gc handler frames. | S |  |
| `7eb96843` | 2020-07-12 | Add FAQ about sandboxing. Minor fixes. | B | build, docs or tools |
| `c4b1e0fe` | 2020-08-05 | Fix Makefile dependencies. | B | build, docs or tools |
| `2211f6f9` | 2020-08-05 | ARM: Ensure relative GG_State element alignment differently. | B | other platform |
| `12ab5969` | 2020-08-09 | Fix handling of errors during snapshot restore. | S |  |
| `e296f56b` | 2020-08-09 | Call error function on rethrow after trace exit. | S |  |
| `90e65514` | 2020-09-05 | Limit path length passed to C library loader. | S |  |
| `412d5a40` | 2020-09-12 | DynASM/x86: Fix VREG support. | B | build, docs or tools |
| `881d02d3` | 2020-09-22 | Mark CONV as non-weak, to prevent elimination of its side-effect. | J |  |
| `e8ec6fe9` | 2020-09-27 | Prevent patching of the GC exit check branch. | J |  |
| `de6b1a11` | 2020-10-12 | Ensure full init of IR_NOP instructions. | J |  |
| `5c46f477` | 2020-10-12 | Fix snapshot PC when linking to BC_JLOOP that was a BC_RET*. | J |  |
| `05046655` | 2020-10-12 | Minor changes and https-ify links. | B | no code change in the DLL |
| `7aa3e313` | 2020-11-30 | Fix warning. | B | build, docs or tools |
| `d67ff15a` | 2020-12-04 | x64: Fix __call metamethod return dispatch. | B | other platform |
| `56c04acc` | 2020-12-28 | FFI: Fix recording of union initialization. | J |  |
| `ee855749` | 2021-01-02 | Documentation cleanup. | B | build, docs or tools |
| `f47c864b` | 2021-01-02 | Bump copyright date. | B | no code change in the DLL |
| `9b000309` | 2021-01-12 | Clarify macOS build instructions. | B | build, docs or tools |
| `5ccfe94f` | 2021-03-11 | Remove specific version numbers from the docs. | B | build, docs or tools |
| `33e3f4ba` | 2021-03-23 | Detect inconsistent renames even in the presence of sunk values. | J |  |
| `431e81cd` | 2021-04-25 | Add FAQ about table iteration order. | B | build, docs or tools |
| `44684fa7` | 2021-05-17 | Fix compiler warnings. | B | no code change in the DLL |
| `2801500a` | 2021-05-24 | Fix use-def analysis for BC_VARG. | J |  |
| `0e53a314` | 2021-05-29 | Fix use-def analysis for vararg functions. | J |  |
| `c2cfa042` | 2021-05-29 | PPC/PS3: Fix BC_ADD*/BC_SUB*. | B | other platform |
| `ae533e3a` | 2021-06-01 | FFI: Fix dangling reference to CType. | S |  |
| `ec5f6a56` | 2021-06-07 | Fix HTML. | B | build, docs or tools |
| `98f95f69` | 2021-06-08 | DynASM/x86: Add missing escape in pattern. | B | build, docs or tools |
| `44bd7437` | 2021-07-19 | Fix jit.dump() output for IR_CONV. | B | build, docs or tools |
| `6ca58015` | 2021-07-19 | Avoid out-of-range number of results when compiling select(k, ...). | J |  |
| `81a79737` | 2021-07-21 | Fix minilua vararg stack handling. | B | build, docs or tools |
| `8430f774` | 2021-07-22 | Fix io.close(). | R | ABI of exported io_* functions (fix kept) |
| `d87da3d5` | 2021-07-22 | Fix io.close() error message. | S |  |
| `0e66fc96` | 2021-07-23 | Prevent loop in snap_usedef(). | J |  |
| `3a654999` | 2021-07-27 | Consider slots used by upvalues in use-def analysis. | J |  |
| `a622e2eb` | 2021-09-20 | FFI: Fix missing cts->L initialization in argv2ctype(). | J |  |
| `68ffbd31` | 2021-09-20 | FFI: Don't load PC from non-function object in FFI continuation. | B | build, docs or tools |
| `204cee2c` | 2021-09-21 | Fix stack allocation after on-trace stack check. | J |  |
| `1811c4b0` | 2021-09-24 | Windows/x64: Document MSVC flags for C++ exception interoperability. | B | build, docs or tools |
| `d3294fa6` | 2021-10-02 | MIPS: Fix register allocation in assembly of HREF. | B | other platform |
| `43f11794` | 2021-11-13 | Update Android build docs. | B | build, docs or tools |
| `7b994e0e` | 2021-12-17 | Fix FOLD rule for x-0. | N | tested, same |
| `e73916d8` | 2021-12-19 | Prevent CSE of a REF_BASE operand across IR_RETF. | J |  |
| `c8bcf1e5` | 2022-01-13 | Fix ABC FOLD rule with constants. | J |  |
| `a01602a8` | 2022-01-13 | Limit work done in SINK pass. | J |  |
| `103c29e6` | 2022-01-13 | Fix tonumber("-0") in dual-number mode. | N | dual-number mode only |
| `e5604875` | 2022-01-13 | Limit exponent range in number parsing. | R | large exponent result (limit kept) |
| `c4dfb625` | 2022-01-15 | Bump copyright date. | B | no code change in the DLL |
| `b5b20191` | 2022-01-16 | Save trace recorder state around VM event call. | J |  |
| `c50232eb` | 2022-01-23 | Always exit after machine code page protection change fails. | S |  |
| `c2237247` | 2022-01-25 | Don't export internal symbol. | B | symbol visibility only |
| `9ebebc9b` | 2022-01-27 | Fix command-line argv handling. | B | build, docs or tools |
| `62339a61` | 2022-03-07 | Fix install docs for Android. | B | build, docs or tools |
| `93a65d3c` | 2022-03-13 | Fix BC_UCLO insertion for returns. | S |  |
| `1a401622` | 2022-04-17 | Fix assertions. | B | no code change in the DLL |
| `5743edf3` | 2022-04-18 | Cleanup of system and architecture support docs. | B | build, docs or tools |
| `bb7a3072` | 2022-05-21 | Prevent C compiler undefined-behavior optimization. | S |  |
| `fd86c924` | 2022-06-08 | Update console build instructions. | B | build, docs or tools |
| `7dc3850e` | 2022-06-08 | Fix warnings in minilua.c. | B | build, docs or tools |
| `2e98c3d0` | 2022-06-23 | Grammar and spell check. | B | build, docs or tools |
| `674afcd4` | 2022-07-08 | x86/x64: Fix math.ceil(-0.9) result sign. | N | SSE interpreter only; Noita uses x87 |
| `27a6fee8` | 2022-07-13 | FFI: Allow ffi.metatype() for typedefs with attributes. | N | tested, same |
| `36b2962d` | 2022-07-13 | FFI: Fix ffi.alignof() for reference types. | R | ffi.alignof() of references |
| `899093a9` | 2022-07-13 | FFI: Fix sizeof expression in C parser for reference types. | R | C parser sizeof of references |
| `a93f4bb3` | 2022-08-07 | Prevent use of RTLD_DEFAULT when NO_RTLD_DEFAULT is defined. | B | POSIX only |
| `3b3d427a` | 2022-08-15 | Patch luajit.pc with INSTALL_INC, if customized. | B | build, docs or tools |
| `b907ffc4` | 2022-09-13 | Remove dead Wiki links. | B | build, docs or tools |
| `46e62cd9` | 2022-09-13 | Fix last edit. | B | build, docs or tools |
| `ca8d3257` | 2022-11-09 | Ensure correct stack top for OOM error message. | S |  |
| `1c5113ae` | 2022-11-14 | Clarify contact page. | B | build, docs or tools |
| `cc96ab9d` | 2022-12-07 | FFI: Fix dangling reference to CType. Improve checks. | S |  |
| `b2791179` | 2022-12-09 | Correct fix for stack check when recording BC_VARG. | J |  |
| `8a5e398c` | 2022-12-22 | Avoid negation of signed integers in C that may hold INT*_MIN. | S |  |
| `126526ab` | 2023-02-21 | Allow building sources with mixed LF/CRLF line-endings. | B | build, docs or tools |
| `8135de2a` | 2023-02-21 | Improve error reporting on stack overflow. | S |  |
| `96fc114a` | 2023-04-16 | Fix canonicalization of +-0.0 keys for IR_NEWREF. | J |  |
| `c7db8255` | 2023-04-16 | Fix TDUP load forwarding after table rehash. | J |  |
| `8c20c3b1` | 2023-06-02 | Fix compiler warning. | B | build, docs or tools |
| `9f452bbe` | 2023-06-02 | Fix handling of instable types in TNEW/TDUP load forwarding. | J |  |
| `4c35a42d` | 2023-07-08 | FFI: Fix ffi.metatype() for non-raw types. | N | tested, same |
| `b7a8c7c1` | 2023-07-08 | Fix register mask for stack check in head of side trace. | J |  |
| `94ada596` | 2023-07-08 | Fix maxslots when recording BC_VARG. | J |  |
| `a01cba9d` | 2023-07-09 | Fix maxslots when recording BC_VARG, part 2. | J |  |
| `aa2db7eb` | 2023-07-12 | Fix base register coalescing in side trace. | J |  |
| `caf7cbc5` | 2023-08-12 | Fix predict_next() in parser. | S |  |
| `abb27c77` | 2023-08-12 | Fix maxslots when recording BC_VARG, part 3. | J |  |
| `158a284c` | 2023-08-20 | Bump copyright date. | B | no code change in the DLL |
| `c3459468` | 2023-08-21 | Update documentation for switch to rolling releases. | B | build, docs or tools |
| `50e0fa03` | 2023-08-21 | Switch build system to rolling releases. | R | jit.version and jit.version_num |
| `6351abc7` | 2023-08-21 | Switch MSVC and console build scripts to rolling releases. | B | build, docs or tools |
| `ed21acd8` | 2023-08-21 | Fix Windows build scripts for rolling releases. | B | build, docs or tools |
| `6a2163a6` | 2023-08-22 | Add .gitattributes to dynamically resolve .relver. | B | build, docs or tools |
| `d0ce82ec` | 2023-08-22 | Handle the case when .git is not a directory. | B | build, docs or tools |
| `309fb42b` | 2023-08-28 | Fix predict_next() in parser (again). | S |  |
| `14e2917e` | 2023-08-28 | Fix external C call stack check when using LUAJIT_MODE_WRAPCFUNC. | S |  |
| `a0b52aae` | 2023-08-28 | Handle non-.git checkout with .relver in .bat-file builds. | B | build, docs or tools |
| `6a3111a5` | 2023-08-28 | Use fallback name for install files without valid .git or .relver. | B | build, docs or tools |
| `0ef51b49` | 2023-08-28 | Handle table unsinking in the presence of IRFL_TAB_NOMM. | J |  |
| `c6ee7e19` | 2023-08-29 | Update external MSDN URL in code. | B | no code change in the DLL |
| `19707009` | 2023-09-09 | Fix native MinGW build. | B | build, docs or tools |
| `4d05806a` | 2023-09-09 | Allow override of paths for genversion.lua. | B | build, docs or tools |
| `7f9907b4` | 2023-09-09 | Add NaN check to IR_NEWREF. | J |  |
| `43eff4aa` | 2023-09-09 | Fix mcode limit check for non-x86 archs. | B | other platforms only |
| `44da356e` | 2023-09-09 | ARM: Fix stack check code generation. | B | other platform |
| `4fe20022` | 2023-09-09 | Improve architecture detection error messages. | B | build, docs or tools |
| `97609846` | 2023-09-10 | Allow path overrides in genversion.lua with minilua, too. | B | build, docs or tools |
| `d2f6c55b` | 2023-09-21 | Cleanup stack overflow handling. | S |  |
| `92b89d00` | 2023-09-21 | Add missing coercion when recording select(string, ...) | J |  |
| `b138ccfa` | 2023-09-21 | Handle all stack layouts in (delayed) TRACE vmevent. | J |  |
| `aa6b15c1` | 2023-09-21 | Follow-up fix for stack overflow handling cleanup. | S |  |
| `f72c19e4` | 2023-09-22 | Maintain chain invariant in DCE. | J |  |
| `db944b2b` | 2023-10-21 | FFI: Fix dangling reference to CType in carith_checkarg(). | S |  |
| `d133d67c` | 2023-11-05 | x64: Properly fix __call metamethod return dispatch. | B | other platform |
| `433d7e8d` | 2023-11-07 | FFI: Fix pragma push stack limit check and throw on overflow. | S |  |
| `65c84939` | 2023-11-09 | Invalidate SCEV entry when returning to lower frame. | J |  |
| `a4c16404` | 2023-11-12 | Add stack check to pcall/xpcall. | S |  |
| `d854d00c` | 2023-11-12 | x86/x64: Add more red zone checks to assembler backend. | J |  |
| `64472364` | 2023-11-14 | x86/x64: Don't fuse loads across IR_NEWREF. | J |  |
| `1761fd2e` | 2023-12-10 | Emit sunk IR_NEWREF only once per key on snapshot replay. | J |  |
| `dcf3627d` | 2023-12-10 | Fix .debug_abbrev section in GDB JIT API. | B | build, docs or tools |
| `856423f5` | 2023-12-10 | Fix runtime library flags for MSVC debug builds. | B | build, docs or tools |
| `1b38c736` | 2023-12-10 | Document workaround for multilib vs. cross-compiler conflict. | B | build, docs or tools |
| `10cc759f` | 2023-12-10 | ARM: Fix stack restore for FP slots. | B | other platform |
| `9bdfd34d` | 2023-12-11 | Only emit proper parent references in snapshot replay. | J |  |
| `c42c62e7` | 2023-12-23 | Simplify handling of instable types in TNEW/TDUP load forwarding. | J |  |
| `7dbe5459` | 2023-12-23 | Respect jit.off() on pending trace exit. | J |  |
| `65853056` | 2023-12-23 | Check for IR_HREF vs. IR_HREFK aliasing in non-nil store check. | J |  |
| `85b4fed0` | 2024-01-23 | Fix unsinking of IR_FSTORE for NULL metatable. | J |  |
| `e6c0ade9` | 2024-01-26 | Fix documentation bug about '\z' string escape. | B | build, docs or tools |
| `14987af8` | 2024-01-31 | Prevent include of luajit_rolling.h. | B | build, docs or tools |
| `9cdd5a94` | 2024-01-31 | Preserve keys with dynamic values in template tables when saving bytecode. | R | string.dump() template tables |
| `defe61a5` | 2024-02-04 | Rework stack overflow handling. | S |  |
| `88ed9fdb` | 2024-03-10 | Handle stack reallocation in debug.setmetatable() and lua_setmetatable(). | S |  |
| `dda1ac27` | 2024-03-10 | FFI: Treat cdata finalizer table as a GC root. | S |  |
| `302366a3` | 2024-03-10 | Check frame size limit before returning to a lower frame. | J |  |
| `cae36118` | 2024-03-10 | Prevent down-recursion for side traces. | J |  |
| `9b5e837a` | 2024-04-19 | Fix segment release check in internal memory allocator. | S |  |
| `4a22050d` | 2024-05-25 | Prevent sanitizer warning in snap_restoredata(). | N | sanitizer only |
| `811c5322` | 2024-07-03 | Handle partial snapshot restore due to stack overflow. | S |  |
| `0f8b878e` | 2024-07-03 | Fix typo. | B | build, docs or tools |
| `f2a1cd43` | 2024-07-03 | FFI: Fix __tostring metamethod access to enum cdata value. | S |  |
| `f602f015` | 2024-07-03 | Fix predict_next() in parser (for real now). | S |  |
| `7a608e44` | 2024-07-03 | FFI: Fix various issues in recff_cdata_arith. | J |  |
| `3bdc6498` | 2024-08-15 | Limit CSE for IR_CARG to fix loop optimizations. | J |  |
| `7369eff6` | 2024-08-15 | Fix IR_ABC hoisting. | J |  |
| `86e7123b` | 2024-08-15 | Different fix for partial snapshot restore due to stack overflow. | S |  |
| `19db4e9b` | 2024-08-19 | Fix potential file descriptor leak in luaL_loadfile*(). | S |  |
| `5ca25ee8` | 2024-08-19 | Correctly close VM state after early OOM during open. | S |  |
| `bcc6cbb1` | 2024-08-19 | MIPS32: Fix little-endian IR_RETF. | B | other platform |
| `ab39082f` | 2024-08-19 | Fix another potential file descriptor leak in luaL_loadfile*(). | S |  |
| `32a683d2` | 2024-08-20 | ARM: Make hard-float tobit conversions match JIT backend behavior. | B | other platform |
| `9bb6b35f` | 2024-08-24 | Always use IRT_NIL for IR_TBAR. | J |  |
| `e45fd4cb` | 2024-08-24 | Fix limit check in narrow_conv_backprop(). | J |  |
| `c63a1607` | 2024-09-29 | Remove ancient RtlUnwindEx workaround for MinGW64. | B | MinGW64 only |
| `5141cbc2` | 2024-09-29 | Fix compiliation of getmetatable() for UDTYPE_IO_FILE. | J |  |
| `811e448d` | 2024-11-28 | Fix detection of inconsistent renames due to sunk values. | J |  |
| `e2e0b1dd` | 2024-12-16 | Force fallback source name for stripped bytecode. | N | 2.0 string.dump does not strip. Also, this DLL does not load bytecode (D19). |
| `e8236561` | 2025-01-13 | Bump copyright date. | B | no code change in the DLL |
| `9d777346` | 2025-01-13 | Reject negative getfenv()/setfenv() levels to prevent compiler warning. | N | tested, same |
| `62e362af` | 2025-01-13 | Fix recording of BC_VARG. | J |  |
| `d508715a` | 2025-03-09 | Add compatibility string coercion for fp:seek() argument. | R | fp:seek() string offset |
| `85c3f2fb` | 2025-03-09 | Avoid unpatching bytecode twice after a trace flush. | J |  |
| `e9e4b6d3` | 2025-04-07 | Initialize unused value when specializing to cdata metatable. | J |  |
| `e76bb50d` | 2025-04-07 | Fix error generation in load*. | S |  |
| `9c8eb7cf` | 2025-05-28 | FFI: Fix dangling CType references. | S |  |
| `cd4af8ad` | 2025-05-28 | Avoid out-of-range PC for stack overflow error from snapshot restore. | S |  |
| `048972db` | 2025-05-28 | Fix JIT slot overflow during up-recursion. | J |  |
| `c64020f3` | 2025-07-24 | FFI: Fix dangling CType references (again). | S |  |
| `e3fa3c48` | 2025-07-24 | Avoid out-of-range PC for stack overflow error from snapshot restore. | S |  |
| `c92d0cb1` | 2025-07-24 | x86/x64: Don't use undefined MUL/IMUL zero flag. | J |  |
| `c94312d3` | 2025-11-10 | FFI: Avoid dangling cts->L. | S |  |
| `af9763a5` | 2025-11-14 | Fix edge cases when generating IR for string.byte/sub/find. | J |  |
| `34b59f8a` | 2025-11-16 | x86/x64: Backport fix for math.min()/math.max() argument check. | S |  |
| `406cf69b` | 2025-12-06 | DUALNUM: Add missing type conversion for FORI slots. | N | dual-number mode only |
| `6e69e473` | 2026-01-09 | Bump copyright date. | B | no code change in the DLL |
| `282e1a96` | 2026-01-09 | Ignore PDB files for git. | B | build, docs or tools |
| `221ea007` | 2026-01-09 | Fix minilua undefined behavior in bit.tohex. | B | build, docs or tools |
| `5db4b03a` | 2026-02-13 | Fix compiler warning. | B | no code change in the DLL |
| `02e29995` | 2026-02-24 | FFI: Fix constructor index resolution in JIT compiler. | J |  |
| `89f268b3` | 2026-03-04 | Fix edge cases when recording string.byte/sub. | J |  |
| `b58b0718` | 2026-03-27 | FFI: Fix pointer difference operation on 64 bit platforms. | B | 64 bit only |
| `f322ecb5` | 2026-03-27 | Prevent false positive sanitizer warning in unpack(). | N | sanitizer only |
| `e4c7d8b3` | 2026-03-30 | FFI: Shrink container of packed bitfield. | S |  |
| `86d414f5` | 2026-05-25 | Prevent sanitizer warning in os.time(). | N | sanitizer only |
| `c3b379bf` | 2026-05-25 | FFI: Prevent sanitizer warning in carith_ptr(). | N | sanitizer only |
| `72d2061a` | 2026-06-13 | Fix corner case of os.time(). | N | MSVCR120 mktime sets errno |
| `d2c1327f` | 2026-06-16 | Fix stack overflow relimit handling. | S |  |
| `295d45fb` | 2026-06-25 | Make check in os.time() consistent. | N | MSVCR120 mktime sets errno |
| `859ad934` | 2026-07-11 | x64: Fix callback result handling. | B | other platform |
| `e4d80516` | 2026-07-25 | FFI: Fix widening semantics for 64 bit arithmetic. | N | tested, same |
| `5ed524c0` | 2026-08-01 | Don't fold -a / -b for unsigned operands. | N | tested, same |
| `71797fa7` | 2026-08-18 | FFI: Mark cts->L in atomic phase. | S |  |
| `3000f7cd` | 2026-09-03 | FFI: Adjust J->maxslot after ffi.offsetof. | J |  |
| `acf8fcbd` | 2026-10-13 | x86: Fix math.floor()/ceil() argument check. | S |  |
| `2410b57f` | 2026-10-18 | FFI: Don't drop signedness in FOLD rule for FLOAD of CNEWI. | N | tested, same |
| `55853647` | 2026-10-29 | x86/x64: Use scratch register for IR_TOBIT and IR_CONV u64.num. | J |  |
| `592f9e3f` | 2026-10-29 | x86/x64: Don't sink IR_CONV num.int with -O-dce. | J |  |
| `5419e821` | 2026-11-08 | FFI: Sign-extend negative integers cast to 64 bit pointers. | B | 64 bit only |
| `b83bcba6` | 2026-11-08 | FFI: Fix array initializer overflow check. | S |  |
| `d7b8df8e` | 2026-11-19 | Fix exponent simplification in decimal number parsing. | N | 60000 fuzzed inputs, same |

## Totals

| Class | Count |
|---|---|
| R | 14 |
| S | 66 |
| J | 81 |
| N | 25 |
| B | 145 |
