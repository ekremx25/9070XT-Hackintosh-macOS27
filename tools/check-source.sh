#!/bin/bash
# Checks that source/ is exactly the main repo at tag $TAG with the two macOS 27 patches applied, plus the two files this
# repository adds (source/MACOS27.md, source/kernel/navi48-bringup/Info-macos27.plist).
#   tools/check-source.sh                       clones the main repo's tag from GitHub (needs git and network)
#   tools/check-source.sh /path/to/main-clone   uses a local clone of the main repo instead (it must have the tag)
set -euo pipefail
TAG=v0.1.3
MAIN_URL=https://github.com/ekremx25/9070XT-9060XT-Hackintosh-macOS.git
HERE=$(cd "$(dirname "$0")/.." && pwd)
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
if [ $# -ge 1 ]; then git -C "$1" archive "$TAG" | tar -x -C "$W"
else git clone -q --depth 1 --branch "$TAG" "$MAIN_URL" "$W/clone"; git -C "$W/clone" archive "$TAG" | tar -x -C "$W"; rm -rf "$W/clone"; fi
rm -rf "$W/.github"
(cd "$W" && patch -s -p1 < "$HERE/patches/kernel-0.1.3-to-0.1.160.patch" && patch -s -p1 < "$HERE/patches/metal-0.1.3-macos27.patch")
cp "$HERE/source/MACOS27.md" "$W/MACOS27.md"
cp "$HERE/source/kernel/navi48-bringup/Info-macos27.plist" "$W/kernel/navi48-bringup/Info-macos27.plist"
if diff -r -q "$W" "$HERE/source"; then echo "source/ = $TAG + patches/ (checked)"; else echo "source/ differs from $TAG + patches/ (see above)" >&2; exit 1; fi
