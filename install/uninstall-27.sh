#!/bin/bash
# Undo of install-27.sh: puts back the OLDEST backup (the state before the first install; the keeper may have installed again since) from <Data>/Library/RDNA4-27-backup and removes what install-27.sh added.
#   sudo ./install/uninstall-27.sh "/Volumes/<macOS 27> - Data"
set -u
die() { echo "STOP: $*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || die "run with sudo"
DATA=${1%/}; [ -d "$DATA/Library/RDNA4-27-backup" ] || die "no backup in $DATA/Library/RDNA4-27-backup"
BK=$(ls -d "$DATA/Library/RDNA4-27-backup"/*/ 2>/dev/null | sort | head -1); BK=${BK%/}; [ -n "$BK" ] || die "no backup"
echo "restoring from $BK"
AUX="$DATA/Library/KernelCollections/AuxiliaryKernelExtensions.kc"; G="$DATA/Library/GPUBundles"; LD="$DATA/Library/LaunchDaemons"
if [ -f "$BK/AuxiliaryKernelExtensions.kc" ]; then cp -p "$BK/AuxiliaryKernelExtensions.kc" "$AUX"; else rm -f "$AUX"; fi
rm -rf "$G/Navi48Metal.bundle"; [ -d "$BK/Navi48Metal.bundle" ] && /usr/bin/ditto "$BK/Navi48Metal.bundle" "$G/Navi48Metal.bundle"
rm -rf "$DATA/usr/local/navi48"; [ -d "$BK/navi48" ] && /usr/bin/ditto "$BK/navi48" "$DATA/usr/local/navi48"
for p in com.navi48.translate.plist com.rdna4.apps27.plist; do rm -f "$LD/$p"; [ -f "$BK/$p" ] && cp -p "$BK/$p" "$LD/$p"; done
[ -f "$BK/com.apple.CoreDisplay.plist" ] && cp -p "$BK/com.apple.CoreDisplay.plist" "$DATA/Library/Preferences/"
[ -d "$BK/Navi48Metal.bundle" ] || rm -f "$G/Navi48Metal.metal4-family" "$G/Navi48Metal.metal4-on"
for m in "$DATA/Library/Application Support/Navi48/allow-root-27" "$DATA/private/var/tmp/n48m-noshadow"; do grep -qxF "$m" "$BK/markers.txt" 2>/dev/null || rm -f "$m"; done
LG="$DATA/Library/NullMoth/bringup/lw-gate.sh"
[ -f "$LG" ] && grep -q '# RDNA4: our Metal device' "$LG" && /usr/bin/python3 -I -c 'import sys,re;p=sys.argv[1];s=open(p).read();open(p,"w").write(re.sub(r"start_loginwindow\(\) \{ export N48M_ALLOW=1;[^\n]*",lambda m:"start_loginwindow() { exec \"$LW\" \"$@\"; }",s))' "$LG" && echo "lw-gate.sh: stock line back"
rm -rf "$DATA/Library/RDNA4"; rm -f "$LD/com.rdna4.fix27.plist"   # the macOS 27 helper
echo "done (the EFI part is undone with install/efi-27.sh --undo <EFI>)"
echo "the video plug-in on the macOS 27 system volume stays (only macOS 27 can write there); on macOS 27, if wanted:"
echo "  sudo mount -uw / && sudo rm -rf /System/Library/Video/Plug-Ins/Navi48AV1Decoder.bundle"
