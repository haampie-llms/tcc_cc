#!/bin/sh
# SPDX-License-Identifier: MIT
#
# Usage: ci/stage0.sh DIR
#
# Build M2-Planet, M1, hex2, ... in DIR from the official release tarball of
# stage0-posix, starting from its hex0 seed. The tarball includes M2-Planet
# 1.13.1 and M2libc.
set -eu
version=1.9.1
sha256=f4fdda675de90ab034fd3467ef43cddff61b3d372f8e0e5c2d25d145f224226f

mkdir -p "$1"
cd "$1"
tarball=stage0-posix-$version.tar.gz
[ -f $tarball ] || curl -fsSL --retry 3 -o $tarball \
    https://github.com/oriansj/stage0-posix/releases/download/Release_$version/$tarball
echo "$sha256  $tarball" | sha256sum -c -
tar -xzf $tarball
cd stage0-posix-$version
case $(uname -m) in
    x86_64) ./bootstrap-seeds/POSIX/AMD64/kaem-optional-seed kaem.amd64 ;;
    aarch64) ./bootstrap-seeds/POSIX/AArch64/kaem-optional-seed kaem.aarch64 ;;
esac > ../stage0.log 2>&1 || { tail -n 20 ../stage0.log; exit 1; }
