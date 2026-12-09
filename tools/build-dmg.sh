#!/bin/bash
# Builds build/RDNA4-macOS27-<version>.dmg and its SHA256SUMS.txt from this repository: the installer app (app/Install.applescript),
# install/, apps27/, services/, payload/ (tools/build-payload.sh) and dmg/README.txt.
#   tools/build-dmg.sh 0.1.4
# The installer runs on macOS 26. On macOS 26 the app is made with osacompile. An app made by macOS 27's osacompile does not open on
# macOS 26, so on macOS 27 give an app made on macOS 26 (e.g. the one in the previous DMG) as APPLET26=/path/to/"RDNA4 macOS 27 Install.app":
# only its script is compiled again.
set -euo pipefail
V=${1:?usage: tools/build-dmg.sh <version>}
R=$(cd "$(dirname "$0")/.." && pwd); B="$R/build"; P="$B/RDNA4 macOS 27 $V"; A="$P/RDNA4 macOS 27 Install.app"
[ -d "$R/payload/Navi48Bringup27.kext" ] && [ -f "$R/payload/Navi48Metal27" ] || { echo "payload/ is empty: run tools/build-payload.sh"; exit 1; }
want=$(sed -n 's/.*Navi48Metal27" 2>\/dev\/null | awk .{print \$2}.)" = \([0-9A-F-]\{36\}\) \].*/\1/p' "$R/install/install-27.sh")
have=$(dwarfdump --uuid "$R/payload/Navi48Metal27" | awk '{print $2}')
[ -n "$want" ] && [ "$want" = "$have" ] || { echo "payload/Navi48Metal27 is $have, install/install-27.sh expects ${want:-?}"; exit 1; }
grep -q "package $V " "$R/dmg/README.txt" || { echo "dmg/README.txt does not name package $V"; exit 1; }
rm -rf "${P:?}"; mkdir -p "$P"
if [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 27 ]; then
  : "${APPLET26:?on macOS 27 set APPLET26 to an installer app made on macOS 26}"
  [ -x "$APPLET26/Contents/MacOS/applet" ] || { echo "not an applet: $APPLET26"; exit 1; }
  /usr/bin/ditto "$APPLET26" "$A"; rm -rf "${A:?}/Contents/_CodeSignature" "${A:?}/Contents/Resources/Installer"
  osacompile -o "$A/Contents/Resources/Scripts/main.scpt" "$R/app/Install.applescript"
else
  osacompile -o "$A" "$R/app/Install.applescript"
fi
I="$A/Contents/Resources/Installer"; mkdir -p "$I"
for d in install apps27 services payload; do /usr/bin/ditto "$R/$d" "$I/$d"; done
cp "$R/LICENSE" "$I/"; cp "$R/dmg/README.txt" "$P/README.txt"
chmod 755 "$I"/install/*.sh "$I/apps27/n48apps27.sh"
xattr -cr "$A"; codesign --force --deep --sign - "$A"; codesign --verify --deep --strict "$A"
rm -f "$B/RDNA4-macOS27-$V.dmg"
hdiutil create -volname "RDNA4 macOS 27 $V" -srcfolder "$P" -fs HFS+ -format UDZO -ov "$B/RDNA4-macOS27-$V.dmg" >/dev/null
(cd "$B" && shasum -a 256 "RDNA4-macOS27-$V.dmg" > SHA256SUMS.txt && cat SHA256SUMS.txt)
