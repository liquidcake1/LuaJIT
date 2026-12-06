# LuaJIT for Noita

Right now it's just pure Claude output, but the changes look OK, and I am able
to run Noita against the built DLL, at least on Linux.

Everything below is LLM output and should be treated as such.

This repository makes `lua51.dll` for the game Noita.

Noita uses LuaJIT 2.0.4 from 2015. Upstream LuaJIT has many fixes since then.
Some of these fixes change results that Lua code can see.
This DLL has all the security fixes of the upstream `v2.0` branch.
It also gives the 2.0.4 results where this is safe.

- [doc/DIFFERENCES.md](doc/DIFFERENCES.md) lists each difference from upstream LuaJIT.
- [doc/SECURITY.md](doc/SECURITY.md) lists the security fixes since 2.0.4.
  This file is local. It is not in Git. Make it again with the procedure in [AGENTS.md](AGENTS.md).
- [doc/identification.md](doc/identification.md) tells how the Noita build was found.
- [doc/behaviour-catalogue.md](doc/behaviour-catalogue.md) gives the class of each upstream commit.
- [AGENTS.md](AGENTS.md) gives the rules for changes to this repository.

The original LuaJIT README is in [README](README).

## Requirements

For the reproducible build:

- Linux on x86-64
- `git`
- `debootstrap`, `fakechroot` and `fakeroot`
- Network access to `snapshot.debian.org`

For the development build and the tests:

- `gcc` with 32-bit support (`gcc-multilib`)
- `gcc-mingw-w64-i686` (the `win32` thread variant)
- `make`
- `wine` with support for 32-bit programs, and `python3`, for the tests

On Debian 13 (trixie), install the packages with this command:

```sh
sudo apt install git debootstrap fakechroot fakeroot make gcc-multilib \
  gcc-mingw-w64-i686-win32 wine python3
```

Root access is not necessary for the build itself.

## Reproducible build

Use this build for a release.

1. Commit all changes. The build uses `HEAD` only.
2. Run the build script:

   ```sh
   tools/repro-build.sh
   ```

3. Find the results in `build/`:

   | File | Content |
   |---|---|
   | `lua51.dll` | The DLL. |
   | `lua51.dll.sha256` | The SHA-256 hash of the DLL. |
   | `lua51.dll.packages` | The commit, the snapshot and the package versions of the build root. |

The script makes a Debian trixie root file system from snapshot `20261130T000000Z`.
It builds the DLL two times in this root file system.
If the two results are different, the script stops with an error.
The first run downloads the packages. It takes some minutes.

To use a different snapshot, set `SNAPSHOT`. For example:

```sh
SNAPSHOT=20261130T000000Z tools/repro-build.sh
```

The same commit and the same snapshot give the same hash.

## Development build

Use this build to test changes before you commit them.

```sh
./build.sh
```

The DLL is in `build/lua51.dll`. The build log is in `build/build.log`.
The compiler on your computer can be different from the snapshot.
Thus the hash can be different from the reproducible build.

## Tests

The tests compare the DLL with the original Noita DLL. They run under Wine.

1. Copy the original Noita `lua51.dll` to the parent directory of this repository.
   You can also set `NOITA_LUA51` to its path.
2. Build the DLL.
3. Run the tests:

   ```sh
   python3 -I tests/run.py
   ```

Each case runs three times: with the JIT compiler off, with a hot loop setting, and with the default settings.
The script also checks the exports that Noita imports, and it calls the exported `io_*` functions from C.
It also makes sure that the DLL rejects bytecode for each load mode.

If the original DLL is not available, the tests use the golden files in `tests/golden`.

Other options:

| Option | Function |
|---|---|
| `--dll PATH` | Test a different DLL. |
| `--show` | Show the output of both DLLs for each case. |
| `--record` | Write the golden files from the original DLL. |
| `--record-expected` | Write the expected files of `keep` cases from the test DLL. |
| `NAME ...` | Run only the cases with `NAME` in the file name. |

## Install in Noita

1. Close Noita.
2. Make a copy of the original `lua51.dll` in the Noita directory.
3. Copy `build/lua51.dll` into the Noita directory.
4. Start Noita.

To remove the DLL, put the original `lua51.dll` back.

## Other tools

| Tool | Function |
|---|---|
| `tools/gen_def.py` | Makes `src/lua51_noita.def` and `tests/noita_imports.txt` from the Noita executables. |
| `tools/fingerprint.py` | Compares the output of `buildvm` for upstream commits with a DLL. |
