#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
set -eu
cd "$(dirname "$0")"
patch="$PWD/ratones/NewPipeExtractor.patch"
src=../NewPipeExtractor
base=6ce85c1af05bbb854bae73f8936fd9f75bb8f9e1
if [ ! -e "$src" ]; then
    git clone --depth 1 --branch v0.27.1 https://github.com/TeamNewPipe/NewPipeExtractor.git "$src"
fi
if [ ! -d "$src/.git" ] || [ "$(git -C "$src" rev-parse HEAD)" != "$base" ]; then
    echo "Expected NewPipeExtractor v0.27.1 at $src. Use a fresh parent directory." >&2
    exit 1
fi
if git -C "$src" apply --reverse --check "$patch" 2>/dev/null; then
    echo "Ratones patch already present."
    exit 0
fi
if [ -n "$(git -C "$src" status --porcelain)" ]; then
    echo "Refusing to edit a modified checkout at $src. Use a fresh parent directory." >&2
    exit 1
fi
git -C "$src" apply --check "$patch"
git -C "$src" apply "$patch"
