# Rules for work in this repository

This repository makes `lua51.dll` for the game Noita.
The base is the upstream LuaJIT `v2.0` branch.
The patches make the DLL behave as the Noita DLL (LuaJIT 2.0.4) does.
All security fixes stay in the code.

Read these files before you start:

- [README.md](README.md): how to build and test.
- [doc/DIFFERENCES.md](doc/DIFFERENCES.md): each difference from upstream LuaJIT.
- [doc/behaviour-catalogue.md](doc/behaviour-catalogue.md): the class of each upstream commit.
- [doc/identification.md](doc/identification.md): how the Noita build was found.
- `doc/SECURITY.md`: the security fixes. This file is local. It is not in Git.
  To make it again, read each new upstream commit and give it a class.
  Then make sure that each class S commit is an ancestor of `HEAD` and that no commit reverts it.

## Writing

1. Write all text in ASD-STE100 Simplified Technical English.
   This includes commit messages, documents, comments and test headers.
2. Use short sentences. Use the active voice. Write one instruction in each sentence.

## Commits

1. Make one commit for each behaviour change.
2. In the same commit, update `doc/DIFFERENCES.md`.
3. In the same commit, add or change a test case in `tests/cases` and its output files.
4. In the commit message, do not describe what the code shows.
5. In the commit message, do not list the behaviour differences. `doc/DIFFERENCES.md` lists them.
6. In the commit message, tell why you made each choice. Keep it short.
7. If the change is not simple, tell why a simpler change was not possible.
8. Do not commit `PLAN.md` or `doc/SECURITY.md`. They are in `.git/info/exclude`.
9. Do not commit the Noita DLL or the Noita executables.

## Behaviour changes

1. Before you revert an upstream commit, find it in `doc/SECURITY.md`.
2. Do not remove a security fix.
   If the old result is necessary, make the old result with safe code.
3. Do not revert a JIT compiler fix, unless it obeys the rule in `doc/behaviour-catalogue.md`.
4. Show each difference with a test before you change the code.
   Run the test with the Noita DLL and with the upstream build.

## Exports

1. Noita imports internal functions from `lua51.dll` by name.
2. Keep `src/lua51_noita.def` the same as the Noita imports.
   Use `tools/gen_def.py` to make it again.
3. Do not change the signature of a function in `src/lua51_noita.def`.
   Noita calls these functions with the 2.0.4 signatures.

## Tests

1. Run `python3 -I tests/run.py` before each commit. All tests must pass.
2. Record golden files only from the original Noita DLL (`--record`).
3. Record expected files for `keep` cases only from a reviewed build (`--record-expected`).
4. Do not run a case that crashes the Noita DLL against it. Set `-- oracle: crash` in its header.

## Build

1. Use `./build.sh` for development builds.
2. Use `tools/repro-build.sh` for release builds.
3. Do not change the compiler flags in `build.sh` without a test.
   The flags copy the MSVC 2013 build. They have an effect on results.
