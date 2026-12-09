#!/bin/bash
# Compares two builds of a payload binary by their named symbols (the build is not bit for bit reproducible: dates, paths and the
# compiler's local names differ). Use it to check a release DMG's payload against your own build of source/:
#   tools/compare-payload.sh <released Navi48Metal27> <your Navi48Metal27>
#   tools/compare-payload.sh <released ...kext/Contents/MacOS/Navi48Bringup> <your ...kext/Contents/MacOS/Navi48Bringup>
set -euo pipefail
[ $# -eq 2 ] || { echo "usage: $0 <binary A> <binary B>"; exit 1; }
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
syms() { nm -U "$1" | awk '{print $NF}' | grep -v -E '^(ltmp|l_|L|GCC_except_table)' | sed -E 's/\.[0-9]+$//' | grep -v -E '_block_invoke' | sort -u; }
syms "$1" > "$W/a"; syms "$2" > "$W/b"
echo "A: $(wc -l < "$W/a" | tr -d ' ') symbols, B: $(wc -l < "$W/b" | tr -d ' ') symbols"
if cmp -s "$W/a" "$W/b"; then echo "same named symbols"; exit 0; fi
echo "only in A:"; comm -23 "$W/a" "$W/b" | head -40; echo "only in B:"; comm -13 "$W/a" "$W/b" | head -40; exit 1
