#!/bin/sh
# Reproducible release build of lua51.dll.
#
# The build runs in a Debian trixie root file system from a fixed
# snapshot.debian.org date. debootstrap makes the root file system.
# fakechroot and fakeroot let a normal user do this. Root access is not
# necessary.
#
# Usage: tools/repro-build.sh
#
# Necessary programs: debootstrap, fakechroot, fakeroot, git.
# Environment (optional):
#   SNAPSHOT    snapshot.debian.org time stamp. Default: see below.
#   WORK        work directory. Default: build/repro.
#   DEBOOTSTRAP debootstrap command. Default: debootstrap.
#   FAKECHROOT  fakechroot command. Default: fakechroot.
#
# Output:
#   build/lua51.dll                 the DLL
#   build/lua51.dll.sha256          its SHA-256 hash
#   build/lua51.dll.packages        the package versions of the build root
set -eu

SNAPSHOT=${SNAPSHOT:-20261130T000000Z}
SUITE=trixie
MIRROR="https://snapshot.debian.org/archive/debian/$SNAPSHOT/"
PACKAGES=make,gcc,gcc-multilib,libc6-dev-i386,gcc-mingw-w64-i686-win32,binutils-mingw-w64-i686,mingw-w64-i686-dev

top=$(cd "$(dirname "$0")/.." && pwd)
work=${WORK:-"$top/build/repro"}
rootfs="$work/rootfs-$SNAPSHOT"
debootstrap=${DEBOOTSTRAP:-debootstrap}
fakechroot=${FAKECHROOT:-fakechroot}

# Only committed files go into the build. Local changes do not.
if [ -n "$(git -C "$top" status --porcelain --untracked-files=no)" ]; then
  echo "Note: local changes are not in the build. Only HEAD is built."
fi
commit=$(git -C "$top" rev-parse HEAD)
epoch=$(git -C "$top" log -1 --format=%ct HEAD)

# 1. Make the root file system one time for each snapshot.
if [ ! -x "$rootfs/usr/bin/i686-w64-mingw32-gcc-win32" ]; then
  rm -rf "$rootfs"
  mkdir -p "$work"
  "$fakechroot" fakeroot "$debootstrap" --variant=fakechroot \
    --include="$PACKAGES" "$SUITE" "$rootfs" "$MIRROR"
fi

# 2. Copy the source of HEAD into the root file system.
rm -rf "$rootfs/build"
mkdir -p "$rootfs/build/src"
git -C "$top" archive "$commit" | tar -xf - -C "$rootfs/build/src"

# 3. Build two times in different directories.
# The fakechroot env command cannot pass values with spaces. Thus a
# script in the root file system sets the environment.
# The host tools are static. fakechroot cannot preload into 32 bit
# programs, so a static program does not need the dynamic loader.
cat > "$rootfs/build/run.sh" <<END
#!/bin/sh
set -eu
export PATH=/usr/bin:/bin HOME=/root LC_ALL=C TZ=UTC
export SOURCE_DATE_EPOCH=$epoch
export HOST_CC="gcc -m32 -static" MINGW_GCC=gcc-win32
exec sh /build/src/build.sh "/build/out\$1"
END
for n in 1 2; do
  "$fakechroot" fakeroot chroot "$rootfs" /bin/sh /build/run.sh "$n" >/dev/null
done

# 4. Compare the two results.
h1=$(sha256sum < "$rootfs/build/out1/lua51.dll" | cut -d' ' -f1)
h2=$(sha256sum < "$rootfs/build/out2/lua51.dll" | cut -d' ' -f1)
if [ "$h1" != "$h2" ]; then
  echo "Error: the two builds are different ($h1, $h2)." >&2
  exit 1
fi

# 5. Write the results.
mkdir -p "$top/build"
cp "$rootfs/build/out1/lua51.dll" "$top/build/lua51.dll"
echo "$h1  lua51.dll" > "$top/build/lua51.dll.sha256"
{
  echo "# commit $commit"
  echo "# snapshot $SNAPSHOT"
  "$fakechroot" fakeroot chroot "$rootfs" dpkg-query -W -f '${Package} ${Version} ${Architecture}\n'
} > "$top/build/lua51.dll.packages"
echo "Built $top/build/lua51.dll"
echo "SHA-256: $h1"
