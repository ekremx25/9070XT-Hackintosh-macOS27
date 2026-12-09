#!/bin/bash
# Replaces the installed DockMenuFix library with the one in this folder. Run as root, then restart DockHelper:
#   kill -9 $(pgrep -f DockHelper.xpc)
SRC="$(cd "$(dirname "$0")" && pwd)/DockMenuFix.dylib"
LIB=/usr/local/lib/nullmoth-dockfix/DockMenuFix.dylib
cp "$SRC" "$LIB.new" && chown root:wheel "$LIB.new" && chmod 755 "$LIB.new" && mv -f "$LIB.new" "$LIB" && echo "library updated $(shasum -a 256 "$LIB" | cut -c1-16)"
