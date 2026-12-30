#!/bin/sh
# SPDX-License-Identifier: MIT
#
# Usage: tests/compilers.sh CC...
#
# Build tcc_cc with other C compilers. It has to translate its own source to the
# same output as the tcc_cc that is built by M2-Planet, for each architecture.
set -eu
cd "$(dirname "$0")/../src"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for cc in "$@"; do
    # In C23, bool is a keyword
    "$cc" -std=gnu99 -w -o "$tmp/tcc_cc" tcc_cc.c
    for arch in amd64 aarch64; do
        "$tmp/tcc_cc" -a $arch -o "$tmp/tcc_cc.sl64" stdlib.c tcc_cc.c > /dev/null
        echo "$cc, $arch:"
        sums=$PWD/tcc_cc.$arch.sl64.sha256
        (cd "$tmp" && sha256sum -c "$sums")
    done
done
