#!/bin/bash
# Builds the two macOS 27 binaries of the package from source/ into payload/ (see docs/BUILDING.md):
#   payload/Navi48Bringup27.kext   kernel driver 0.1.160 with Info-macos27.plist, sealed ad hoc
#   payload/Navi48Metal27          Metal 286, macOS 27 executable
# Needs the Command Line Tools, python3, MacKernelSDK and the Vulkan headers:
#   MKSDK=/path/to/MacKernelSDK VK_INCLUDE=/path/to/vulkan/include tools/build-payload.sh
# Paths may contain spaces: the build runs in a private work folder.
# The Metal executable is built with a macOS 26 SDK (a macOS 27 SDK adds Metal 4 methods it does not implement, which -Werror stops):
# it is found in the Command Line Tools, or give one as METAL_SDK=/path/to/MacOSX26.x.sdk. ONLY=kernel or ONLY=metal builds one part.
set -euo pipefail
HERE=$(cd "$(dirname "$0")/.." && pwd); SRC="$HERE/source"; OUT="$HERE/payload"
: "${MKSDK:?set MKSDK to a MacKernelSDK folder}"; : "${VK_INCLUDE:?set VK_INCLUDE to a folder that holds vulkan/vulkan_core.h}"
[ -d "$MKSDK/Headers" ] || { echo "MKSDK has no Headers folder: $MKSDK"; exit 1; }
[ -f "$VK_INCLUDE/vulkan/vulkan_core.h" ] || { echo "no vulkan/vulkan_core.h in $VK_INCLUDE"; exit 1; }
SDK=${SDKROOT:-$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX.sdk 2>/dev/null || xcrun --show-sdk-path)}
ONLY=${ONLY:-all}
if [ "$ONLY" != kernel ]; then
  MSDK=${METAL_SDK:-$(ls -d /Library/Developer/CommandLineTools/SDKs/MacOSX26*.sdk 2>/dev/null | sort -V | tail -1)}
  [ -n "$MSDK" ] && [ -d "$MSDK" ] || { echo "no macOS 26 SDK for the Metal executable: set METAL_SDK=/path/to/MacOSX26.x.sdk"; exit 1; }
fi
W=$(mktemp -d /private/tmp/rdna4-27-build.XXXXXX); trap 'rm -rf "$W"' EXIT
# make reads MKSDK from the environment too and splits it at spaces: the build uses a link in the work folder instead
mkdir -p "$OUT"

# --- kernel driver (make splits paths at spaces: build a copy in the work folder)
if [ "$ONLY" != metal ]; then
echo "== kernel driver"
cp -R "$SRC/kernel" "$W/kernel"; mkdir -p "$W/kernel/RDNA4FB"; ln -s "$MKSDK" "$W/kernel/RDNA4FB/MacKernelSDK"
make -C "$W/kernel/navi48-bringup" -j"${JOBS:-3}" SDK="$SDK" MKSDK=../RDNA4FB/MacKernelSDK all > "$W/kernel.log" 2>&1 || { tail -20 "$W/kernel.log"; echo "kernel build failed"; exit 1; }
K="$W/kernel/navi48-bringup/build/Navi48Bringup.kext"
cp "$SRC/kernel/navi48-bringup/Info-macos27.plist" "$K/Contents/Info.plist"; xattr -cr "$K"; codesign --force --sign - "$K" >/dev/null 2>&1
codesign --verify --strict "$K"
rm -rf "$OUT/Navi48Bringup27.kext"; cp -R "$K" "$OUT/Navi48Bringup27.kext"
fi

# --- Metal executable
if [ "$ONLY" != kernel ]; then
echo "== Metal executable (SDK $(basename "$MSDK"))"
D="$SRC/metal/navi48metal"; O="$W/metal"; mkdir -p "$O"
grep -v -e '^#' -e '^$' "$D/SOURCES" > "$W/sources.txt"
xargs -P "${JOBS:-3}" -I{} clang -isysroot "$MSDK" -I"$VK_INCLUDE" -arch x86_64 -mmacosx-version-min=12.0 -fobjc-arc -O2 -Wall -Wextra -Werror \
  -DN48_LAZY=1 -DN48_9D=1 -I"$D" -c "$D/{}" -o "$O/{}.o" < "$W/sources.txt"
objs=(); while IFS= read -r s; do objs+=("$O/$s.o"); done < "$W/sources.txt"
clang -isysroot "$MSDK" -arch x86_64 -mmacosx-version-min=12.0 -fobjc-arc -bundle -framework Foundation -framework Metal -framework IOKit \
  -framework IOSurface -o "$OUT/Navi48Metal27" "${objs[@]}"
fi

echo "== payload"
[ -d "$OUT/Navi48Bringup27.kext" ] && echo "Navi48Bringup27.kext $(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$OUT/Navi48Bringup27.kext/Contents/Info.plist") $(dwarfdump --uuid "$OUT/Navi48Bringup27.kext/Contents/MacOS/Navi48Bringup" | awk '{print $2}')"
[ -f "$OUT/Navi48Metal27" ] && echo "Navi48Metal27 $(dwarfdump --uuid "$OUT/Navi48Metal27" | awk '{print $2}')"
echo "A new Metal build has a new UUID: set it in install/install-27.sh (the payload check) before you build the DMG."
