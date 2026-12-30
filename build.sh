#!/bin/sh
# SPDX-License-Identifier: MIT
#
# Usage: ./build.sh STAGE0 OUT
#
# Run build.kaem with a built stage0-posix. For use in a system with a shell.
set -eu
stage0=$(cd "$1" && pwd)
root=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$(dirname "$2")"
out=$(cd "$(dirname "$2")" && pwd)/$(basename "$2")
case $(uname -m) in
    x86_64) arch=amd64 dir=AMD64 ;;
    aarch64) arch=aarch64 dir=AArch64 ;;
    *) echo "unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac
[ ! -e "$out" ] || { echo "$out exists" >&2; exit 1; }
env -i ARCH=$arch TOOLS="$stage0/$dir/bin" M2LIBC="$stage0/M2libc" SRC="$root/src" OUT="$out" \
    "$stage0/$dir/bin/kaem" --verbose --strict --file "$root/build.kaem"
# kaem doesn't always pass on a failure
[ -x "$out/bin/tcc_cc" ] && cmp "$out/stage2/tcc_cc.sl64" "$out/stage3/tcc_cc.sl64"
