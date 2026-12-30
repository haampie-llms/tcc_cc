#!/bin/sh
# SPDX-License-Identifier: MIT
#
# Usage: tests/run.sh STAGE0 OUT
#
# Compile programs with tcc_cc and stack_c from OUT, and compare what they print
# and return with a build by the C compiler of the system. This finds bugs that
# every build of tcc_cc has, which the checksums in build.kaem cannot.
set -eu
stage0=$(cd "$1" && pwd)
out=$(cd "$2" && pwd)
cd "$(dirname "$0")/../src"
case $(uname -m) in
    x86_64) arch=amd64 dir=AMD64 ;;
    aarch64) arch=aarch64 dir=AArch64 ;;
esac
tools=$stage0/$dir/bin
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
status=0

for test in ../tests/unittest.c ../tests/integers.c ../tests/programs.c; do
    name=$(basename "$test" .c)
    t=$tmp/$name
    mkdir "$t"
    ${CC:-cc} -w -fsigned-char -o "$t/expected" "$test"
    "$out/bin/tcc_cc" -a $arch -o "$t/test.sl" stdlib.c "$test"
    "$out/bin/stack_c" -i stack_c_intro_$arch.M1 "$t/test.sl" -o "$t/test.M1"
    "$tools/blood-elf" --64 --little-endian -f "$t/test.M1" -o "$t/footer.M1"
    "$tools/M1" --architecture $arch --little-endian -f "$t/test.M1" -f "$t/footer.M1" -o "$t/test.hex2"
    "$tools/hex2" --architecture $arch --little-endian --base-address 0x00600000 \
        -f "$stage0/M2libc/$arch/ELF-$arch-debug.hex2" -f "$t/test.hex2" -o "$t/actual"
    for which in expected actual; do
        mkdir "$t/$which.d"
        mv "$t/$which" "$t/$which.d/program"
        (cd "$t/$which.d" && rc=0; ./program > ../$which.txt 2>&1 || rc=$?; echo "exit code $rc" >> ../$which.txt)
    done
    # unittest.c checks itself, and expects formatting that differs from printf in C
    [ $name != unittest ] || cp "$t/actual.txt" "$t/expected.txt"
    if diff "$t/expected.txt" "$t/actual.txt" && ! grep "^Failed" "$t/actual.txt"; then
        echo "$name: OK"
    else
        echo "$name: FAILED"
        status=1
    fi
done
exit $status
