#!/bin/sh
# SPDX-License-Identifier: MIT
#
# Usage: ci/dist.sh VERSION
#
# Create mes-replacement-VERSION.tar.gz from HEAD. The result is reproducible.
# Archiving a tree instead of a commit leaves out the pax header, which the
# untar of stage0-posix does not support.
set -eu
cd "$(dirname "$0")/.."
name=mes-replacement-$1
git archive --format=tar --prefix="$name/" --mtime="$(git log -1 --format=%cI)" "HEAD^{tree}" |
    gzip -n -9 > "$name.tar.gz"
sha256sum "$name.tar.gz"
