#!/usr/bin/env python3
"""Find the upstream commit of a LuaJIT x86 Windows DLL.

buildvm makes the interpreter machine code and some data tables.
Its output does not depend on the C compiler. This script runs buildvm
for each candidate commit and searches the DLL for each output.

Usage:
  python3 -I tools/fingerprint.py <dll> <workdir> <commit>...
  python3 -I tools/fingerprint.py <dll> <workdir> --range A..B

Run it from the LuaJIT Git repository.
"""

import os
import re
import subprocess
import sys

HDRS = ["lj_bcdef.h", "lj_libdef.h", "lj_folddef.h", "lj_recdef.h"]
TYPES = {"uint8_t": (1, "<B"), "uint16_t": (2, "<H"), "uint32_t": (4, "<I")}


def sh(cmd, cwd=None):
    return subprocess.run(cmd, cwd=cwd, check=True, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, text=True).stdout


def build(commit, work):
    d = os.path.join(work, commit)
    src = os.path.join(d, "src")
    if not os.path.exists(os.path.join(src, "lj_vm.o")):
        os.makedirs(d, exist_ok=True)
        tar = subprocess.run(["git", "archive", commit], check=True,
                             stdout=subprocess.PIPE).stdout
        subprocess.run(["tar", "-x", "-C", d], input=tar, check=True)
        with open(os.path.join(d, ".relver"), "w") as f:
            f.write("0\n")
        sh(["make", "-C", src, "-j8", "HOST_CC=gcc -m32",
            "CROSS=i686-w64-mingw32-", "TARGET_SYS=Windows",
            "lj_vm.o"] + HDRS)
    return src


def arrays(path):
    """Yield (name, bytes) for each integer array in a generated header."""
    import struct
    text = open(path).read()
    pat = re.compile(r"(uint8_t|uint16_t|uint32_t)\s+(\w+)\[\d*\]\s*=\s*\{(.*?)\};",
                     re.S)
    for m in pat.finditer(text):
        size, fmt = TYPES[m.group(1)]
        body = re.sub(r"/\*.*?\*/", "", m.group(3), flags=re.S)
        # Skip arrays with symbolic values. Only buildvm literals are useful.
        if re.search(r"[A-Za-z_]", re.sub(r"0x[0-9a-fA-F]+", "", body)):
            continue
        vals = [int(v, 0) for v in re.findall(r"0x[0-9a-fA-F]+|\d+", body)]
        yield m.group(2), b"".join(struct.pack(fmt, v) for v in vals)


def vm_code(obj):
    """Return (code, mask) of the .text section of lj_vm.o.
    The mask is False at bytes that the linker relocates."""
    out = sh(["i686-w64-mingw32-objcopy", "-O", "binary", "-j", ".text",
              obj, obj + ".bin"])
    code = open(obj + ".bin", "rb").read()
    mask = [True] * len(code)
    rel = sh(["i686-w64-mingw32-objdump", "-r", "-j", ".text", obj])
    for line in rel.splitlines():
        m = re.match(r"^([0-9a-f]{8}) ", line)
        if m:
            off = int(m.group(1), 16)
            for i in range(off, min(off + 4, len(code))):
                mask[i] = False
    return code, mask


def find_vm(dll, code, mask):
    """Return the number of bytes that differ at the best match."""
    # Use the longest run of fixed bytes as anchor.
    best, start, run = (0, 0), 0, 0
    for i, ok in enumerate(mask + [False]):
        if ok:
            run += 1
        else:
            if run > best[0]:
                best = (run, i - run)
            run = 0
    alen = min(best[0], 64)
    anchor = code[best[1]:best[1] + alen]
    result = None
    pos = dll.find(anchor)
    while pos >= 0:
        base = pos - best[1]
        if base >= 0 and base + len(code) <= len(dll):
            diff = sum(1 for i in range(len(code))
                       if mask[i] and dll[base + i] != code[i])
            if result is None or diff < result:
                result = diff
        pos = dll.find(anchor, pos + 1)
    return result


def main():
    dllpath, work = sys.argv[1], os.path.abspath(sys.argv[2])
    rest = sys.argv[3:]
    if rest and rest[0] == "--range":
        commits = sh(["git", "rev-list", "--reverse", "--first-parent",
                      rest[1]]).split()
        lo = rest[1].split("..")[0]
        commits.insert(0, sh(["git", "rev-parse", lo]).strip())
    else:
        commits = rest
    dll = open(dllpath, "rb").read()
    for c in commits:
        short = c[:8]
        try:
            src = build(c, work)
        except subprocess.CalledProcessError as e:
            print(f"{short}  BUILD-FAILED  {e.output.strip().splitlines()[-1:]}")
            continue
        code, mask = vm_code(os.path.join(src, "lj_vm.o"))
        vmdiff = find_vm(dll, code, mask)
        miss = []
        total = 0
        for h in HDRS:
            for name, data in arrays(os.path.join(src, h)):
                if len(data) < 8:
                    continue
                total += 1
                if dll.find(data) < 0:
                    miss.append(name)
        subj = sh(["git", "log", "-1", "--format=%ad %s", "--date=short", c]).strip()
        vm = "none" if vmdiff is None else str(vmdiff)
        print(f"{short}  vm-diff={vm:>5}  tables-missing={len(miss)}/{total}"
              f"  {' '.join(miss)[:60]:60}  {subj}")
        sys.stdout.flush()


if __name__ == "__main__":
    main()
