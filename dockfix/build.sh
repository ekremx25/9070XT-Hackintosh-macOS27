#!/bin/bash
# Builds DockMenuFix.dylib (x86_64) with the Command Line Tools on the Tahoe disk (macOS 27's own tools are ARM-only).
HERE="$(cd "$(dirname "$0")" && pwd)"
C=${CLT:-/Volumes/MaCos/Library/Developer/CommandLineTools}
[ -x "$C/usr/bin/clang" ] || C=/Library/Developer/CommandLineTools      # when run on Tahoe itself
"$C/usr/bin/clang" -arch x86_64 -isysroot "$C/SDKs/MacOSX.sdk" -mmacosx-version-min=13.0 -dynamiclib -fobjc-arc -Wall -O2 \
  -framework Foundation -o "$HERE/DockMenuFix.dylib" "$HERE/DockMenuFix.m" && codesign -f -s - "$HERE/DockMenuFix.dylib" && echo "built $HERE/DockMenuFix.dylib"
