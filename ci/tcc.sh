#!/bin/sh
# SPDX-License-Identifier: MIT
#
# Usage: ci/tcc.sh STAGE0 OUT DIR
#
# Build tcc 0.9.26, musl 1.1.24 and tcc 0.9.27 in DIR, with the scripts of
# bootstrap-spack. STAGE0 is a built stage0-posix, OUT the output of build.sh.
set -eu
commit=051e972a2c213915e40b0de39e61efaedc14ca05
stage0=$(cd "$1" && pwd)
out=$(cd "$2" && pwd)
src=$(cd "$(dirname "$0")/../src" && pwd)
mkdir -p "$3"
cd "$3"
case $(uname -m) in
    x86_64) dir=AMD64 arch=amd64 target=X86_64 ;;
    aarch64) dir=AArch64 arch=aarch64 target=ARM64 ;;
esac
curl -fsSL --retry 3 https://github.com/haampie-llms/bootstrap-spack/archive/$commit.tar.gz | tar -xz
packages=$PWD/bootstrap-spack-$commit/spack_repo/bootstrap/packages
files=$packages/tcc/files

mkdir build
cp "$files"/*.* build/
for file in "$files/$(uname -m)"/*; do
    name=$(basename "$file")
    case $name in
        headers.kaem | *.patch) name=${name%.*}-target.${name##*.} ;;
    esac
    cp "$file" "build/$name"
done
fetch() {
    curl -fsSL --retry 3 -o "build/${2##*/}" "$2"
    echo "$1  build/${2##*/}" | sha256sum -c -
}
fetch 6b8cbd0a5fed0636d4f0f763a603247bc1935e206e1cc5bda6a2818bab6e819f https://lilypond.org/janneke/tcc/tcc-0.9.26-1147-gee75a10c.tar.gz
fetch de23af78fca90ce32dff2dd45b3432b2334740bb9bb7b05bf60fdbfc396ceb9c https://download.savannah.gnu.org/releases/tinycc/tcc-0.9.27.tar.bz2
fetch 1370c9a812b2cf2a7d92802510cca0058cc37e66a7bedd70051f0a34015022a3 https://www.musl-libc.org/releases/musl-1.1.24.tar.gz

# A kaem that supports longer commands
bin=$stage0/$dir/bin
(cd "$stage0" && env -i ARCH=$arch BIN="$bin" "$bin/kaem" --verbose --strict \
    --file "$packages/stage0_posix/files/kaem.kaem") > kaem.log
mkdir kaem prefix
cp "$stage0/kaem" kaem/

env -i ARCH=$arch TARGET=$target M2LIBC="$stage0/M2libc" TCC_CC="$src" SRC="$PWD/build" \
    PREFIX="$PWD/prefix" PATH="$PWD/kaem:$bin:$out/bin" \
    "$PWD/kaem/kaem" --verbose --strict --file "$PWD/build/build.kaem" > tcc.log 2>&1 ||
    { tail -n 40 tcc.log; exit 1; }
tcc=$PWD/prefix/bin/tcc
cat > hello.c <<'EOF'
#include <stdio.h>
int main(void) { printf("%s %.2f\n", "hello", 1.5); return 0; }
EOF
"$tcc" -static -o hello hello.c
[ "$(./hello)" = "hello 1.50" ]
"$tcc" -version
