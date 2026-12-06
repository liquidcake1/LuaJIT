#!/usr/bin/env python3
"""Regression tests for the Noita lua51.dll.

Each case in tests/cases runs in three JIT modes under Wine.
The header of each case gives its category:

  base, revert, same  The test DLL must give the Noita (golden) output.
  keep                The test DLL must give tests/expected output.
                      This is a security fix that stays in.
  probe               Only shows output. The test does not fail.

Golden files come from the original Noita DLL (--record).

Usage:
  python3 -I tests/run.py [--dll D] [--orig O] [--record] [--show] [case...]
"""

import argparse
import concurrent.futures
import os
import re
import subprocess
import sys

TOP = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TESTS = os.path.join(TOP, "tests")
MODES = ["interp", "hot", "default"]


def build_runner(out):
    exe = os.path.join(out, "runner.exe")
    src = os.path.join(TESTS, "host", "runner.c")
    if (not os.path.exists(exe) or
            os.path.getmtime(exe) < os.path.getmtime(src)):
        os.makedirs(out, exist_ok=True)
        subprocess.run(["i686-w64-mingw32-gcc", "-O2", "-Wall",
                        "-mcrtdll=msvcr120", "-static-libgcc",
                        "-o", exe, src], check=True)
    return exe


def header(path):
    meta = {}
    with open(path) as f:
        for line in f:
            m = re.match(r"^--\s*(\w+):\s*(.*)$", line)
            if not m:
                break
            meta[m.group(1)] = m.group(2).strip()
    return meta


def run(runner, dll, case, mode, workdir):
    # Each run has its own directory. Cases make files with fixed names.
    workdir = os.path.join(workdir, f"{os.path.basename(case)}.{mode}.{abs(hash(dll))}")
    os.makedirs(workdir, exist_ok=True)
    env = dict(os.environ, WINEDEBUG="-all")
    imports = os.path.join(TESTS, "noita_imports.txt")
    env["NOITA_IMPORTS"] = imports
    env["WINEPATH"] = ""
    try:
        p = subprocess.run(["wine", runner, dll, case, mode], cwd=workdir,
                           env=env, stdout=subprocess.PIPE,
                           stderr=subprocess.STDOUT, timeout=180)
        out = p.stdout.decode("latin-1").replace("\r\n", "\n")
        if p.returncode not in (0, 1):
            out += f"EXIT {p.returncode}\n"
    except subprocess.TimeoutExpired:
        out = "TIMEOUT\n"
    # Remove addresses. They change from run to run.
    return re.sub(r"0x[0-9a-f]{6,8}\b", "0xADDR", out)


def _special(runner, dll, args, workdir):
    p = subprocess.run(["wine", runner, dll] + args, cwd=workdir,
                       env=dict(os.environ, WINEDEBUG="-all"),
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                       timeout=180)
    return p.stdout.decode("latin-1").replace("\r\n", "\n")


def read(path):
    try:
        with open(path) as f:
            return f.read()
    except FileNotFoundError:
        return None


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(text)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--dll", default=os.path.join(TOP, "build", "lua51.dll"))
    ap.add_argument("--orig", default=os.environ.get(
        "NOITA_LUA51", os.path.join(os.path.dirname(TOP), "lua51.dll")))
    ap.add_argument("--record", action="store_true",
                    help="write golden files from the original DLL")
    ap.add_argument("--record-expected", action="store_true",
                    help="write expected files for 'keep' cases from --dll")
    ap.add_argument("--show", action="store_true",
                    help="show the output of both DLLs for each case")
    ap.add_argument("cases", nargs="*")
    a = ap.parse_args()
    a.dll, a.orig = os.path.abspath(a.dll), os.path.abspath(a.orig)

    out = os.path.join(TOP, "build", "tests")
    runner = build_runner(out)
    work = os.path.join(out, "work")
    os.makedirs(work, exist_ok=True)
    cdir = os.path.join(TESTS, "cases")
    cases = sorted(f for f in os.listdir(cdir) if f.endswith(".lua"))
    if a.cases:
        cases = [c for c in cases if any(s in c for s in a.cases)]
    have_orig = os.path.exists(a.orig)

    jobs = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
        for c in cases:
            path = os.path.join(cdir, c)
            # Do not run the original DLL on a case that crashes it.
            crash = header(path).get("oracle") == "crash"
            for m in MODES:
                jobs[(c, m, "dll")] = ex.submit(run, runner, a.dll, path, m, work)
                if have_orig and not crash:
                    jobs[(c, m, "orig")] = ex.submit(run, runner, a.orig, path,
                                                     m, work)
    res = {k: v.result() for k, v in jobs.items()}

    fails = 0
    # Noita imports these symbols. Noita calls the io_* ones with FILE *.
    imports = os.path.join(TESTS, "noita_imports.txt")
    # The test DLL must reject bytecode for each mode (D19).
    bc = _special(runner, a.dll, ["--bytecode"], work)
    ok = "status 0" not in bc and bc.count("cannot load") == 4
    fails += 0 if ok else 1
    print(f"{'PASS' if ok else 'FAIL'}  bytecode")
    if not ok:
        print("  " + bc.rstrip().replace("\n", "\n  "))
    for what, args in (("exports", ["--exports", imports]), ("abi", ["--abi"])):
        new = _special(runner, a.dll, args, work)
        want = _special(runner, a.orig, args, work) if have_orig else None
        ok = new.endswith("0 missing\n") if what == "exports" else \
            (want is None or new == want)
        fails += 0 if ok else 1
        print(f"{'PASS' if ok else 'FAIL'}  {what}")
        if not ok:
            print("  " + new.rstrip().replace("\n", "\n  "))
    for c in cases:
        meta = header(os.path.join(cdir, c))
        cat = meta.get("category", "base")
        name = c[:-4]
        for m in MODES:
            gold_p = os.path.join(TESTS, "golden", f"{name}.{m}.out")
            exp_p = os.path.join(TESTS, "expected", f"{name}.{m}.out")
            new = res[(c, m, "dll")]
            orig = res.get((c, m, "orig"))
            if a.record and orig is not None and cat != "keep":
                write(gold_p, orig)
            if a.record_expected and cat == "keep":
                write(exp_p, new)
            gold = orig if orig is not None else read(gold_p)
            if cat == "keep":
                # The test DLL must keep the fix: new output, not Noita output.
                want = read(exp_p)
                ok = want is not None and new == want and new != gold
            elif cat == "probe":
                ok = None
            else:
                ok = gold is not None and new == gold
            tag = {True: "PASS", False: "FAIL", None: "INFO"}[ok]
            if ok is False:
                fails += 1
            print(f"{tag}  {cat:6} {m:7} {c}")
            if a.show or ok is False or (ok is None and new != gold):
                if gold is not None:
                    print("  noita: " + gold.rstrip().replace("\n", "\n         "))
                print("  test:  " + new.rstrip().replace("\n", "\n         "))
    print(f"{fails} failures")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
