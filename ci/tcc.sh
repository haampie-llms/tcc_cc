#!/bin/sh
# SPDX-License-Identifier: MIT
#
# Usage: ci/tcc.sh DIR
#
# Build tcc 0.9.26, musl 1.1.24 and tcc 0.9.27 in DIR, using the kaem scripts of
# shpack with its copy of tcc_cc replaced by the one in this repository.
set -eu
commit=0a086610b747d46bce166447fcde05a19578373e
src=$(cd "$(dirname "$0")/../src" && pwd)
mkdir -p "$1"
cd "$1"
curl -fsSL --retry 3 https://github.com/haampie-llms/shpack/archive/$commit.tar.gz | tar -xz
cd shpack-$commit
cp "$src"/* vendor/mes-replacement/
mkdir -p distfiles
./fetch-distfiles.sh --list | grep -E '(tcc-0|musl-1\.1)' | while read -r sha256 name url; do
    curl -fsSL --retry 3 -o "distfiles/$name" "$url"
    echo "$sha256  distfiles/$name" | sha256sum -c -
done
echo COMMAND=seed > shpack.conf
cd seed
case $(uname -m) in
    x86_64) dir=AMD64 arch=amd64 ;;
    aarch64) dir=AArch64 arch=aarch64 ;;
esac
./bootstrap-seeds/POSIX/$dir/kaem-optional-seed kaem.$arch > ../../tcc.log 2>&1 || true
cd ../..
tcc=$(echo "$PWD"/shpack-$commit/store/tcc-0.9.27/bin/tcc)
[ -x "$tcc" ] || { tail -n 40 tcc.log; exit 1; }
cat > hello.c <<'EOF'
#include <stdio.h>
int main(void) { printf("%s %.2f\n", "hello", 1.5); return 0; }
EOF
"$tcc" -static -o hello hello.c
[ "$(./hello)" = "hello 1.50" ]
"$tcc" -version
