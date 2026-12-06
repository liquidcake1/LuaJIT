#!/bin/sh
# Development build of lua51.dll for Noita (x86, Windows).
# Use tools/repro-build.sh for a release build.
#
# Usage: ./build.sh [output-directory]
# The default output directory is build/.
set -eu

top=$(cd "$(dirname "$0")" && pwd)
out=${1:-"$top/build"}
tree="$out/tree"

# Build in a copy. The source tree stays clean.
rm -rf "$tree"
mkdir -p "$tree"
(cd "$top" && tar --exclude=./.git --exclude=./build -cf - .) | tar -xf - -C "$tree"

# Use a fixed release number. The build must not depend on Git metadata.
echo "${LUAJIT_RELVER:-0}" > "$tree/.relver"

# The flags copy the MSVC 2013 build of the Noita DLL:
# - MSVCR120 is the C runtime. It formats and parses numbers.
# - No mingw printf replacement.
# - SSE2 code for C, but no __SSE2__ define. MSVC does not define it.
#   Thus the interpreter uses x87 code and lj_num2int() rounds.
make -C "$tree" -j"$(nproc)" \
  HOST_CC="gcc -m32" \
  CROSS=i686-w64-mingw32- \
  CC="gcc -mcrtdll=msvcr120 -static-libgcc -D__USE_MINGW_ANSI_STDIO=0" \
  CCOPT_x86="-march=i686 -msse -msse2 -mfpmath=sse -U__SSE2__" \
  TARGET_SYS=Windows \
  BUILDMODE=dynamic \
  ${BUILD_EXTRA:-} \
  >"$out/build.log" 2>&1 || { tail -30 "$out/build.log"; exit 1; }

cp "$tree/src/lua51.dll" "$out/lua51.dll"
echo "Built $out/lua51.dll"
