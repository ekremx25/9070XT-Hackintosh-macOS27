#!/bin/bash
# RDNA4 driver for macOS 27 "Golden Gate" (27.2, build 26B123) - data volume part.
# Run on macOS 26 (Tahoe) of the SAME Mac, with RDNA4 0.1.2 installed and working there, as root:
#   sudo ./install/install-27.sh "/Volumes/<macOS 27>" "/Volumes/<macOS 27> - Data" [--add-kext /path/Other.kext ...]
# What it does (nothing on macOS 26 and nothing in the EFI is changed; for the EFI see install/efi-27.sh):
#  1. links RDNA4FB + Navi48Accel (this Mac's installed macOS 26 copies) and the --add-kext ones into a new auxiliary kernel collection
#     against the macOS 27 kernel collections FIRST; if that fails nothing is changed. NOTE: this collection REPLACES the one on the
#     macOS 27 Data volume (a Liberator collection, e.g. NMXAudio, must be given again with --add-kext).
#  2. Navi48Metal.bundle = this Mac's installed Metal bundle with the macOS 27 executable (payload/Navi48Metal27), sealed ad hoc.
#  3. the shader translate service (/usr/local/navi48: translator, python, spirv-val, launchd com.navi48.translate without sandbox) and the
#     application allow-list service (com.rdna4.apps27) on macOS 27; markers allow-root-27, n48m-noshadow; the macOS 26 shader cache as a seed.
#  4. CoreDisplay useIOP_onAMD (written by some Liberator graphics paths) removed: our display path needs IOPresentment.
#  5. Liberator's lw-gate.sh gets one line: N48M_ALLOW=1 for loginwindow and the apps of the session (stock copy in the backup).
#  6. the macOS 27 helper com.rdna4.fix27 (/Library/RDNA4/k): at every boot of macOS 27 it puts the video plug-in (this Mac's macOS 26
#     Navi48AV1Decoder.bundle: Safari / browser AV1 + VP9 on the card) on the system volume and, after a Liberator update made on
#     macOS 27, links the driver again with a private copy of this Mac's Tahoe kmutil.
# Backups: <Data>/Library/RDNA4-27-backup/<time>/ . Undo: install/uninstall-27.sh "<Data>".
set -u
die() { echo "STOP: $*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || die "run with sudo"
[ "$(sw_vers -productVersion | cut -d. -f1)" = 26 ] || die "run this on macOS 26 (macOS 27's kmutil cannot link this collection)"
[ $# -ge 2 ] || die "usage: sudo $0 \"/Volumes/<macOS 27>\" \"/Volumes/<macOS 27> - Data\" [--add-kext /path/X.kext ...]"
SYS=${1%/}; DATA=${2%/}; shift 2
ADD=(); while [ $# -gt 0 ]; do case "$1" in --add-kext) [ -d "${2:-}" ] || die "--add-kext needs a kext folder"; ADD+=("${2%/}"); shift 2;; *) die "unknown argument $1";; esac; done
HERE=$(cd "$(dirname "$0")/.." && pwd); PL=$HERE/payload
v() { /usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$1/Contents/Info.plist" 2>/dev/null; }
bid() { /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$1/Contents/Info.plist" 2>/dev/null; }

# --- checks
FB=/Library/Extensions/RDNA4FB.kext; AC=/Library/Extensions/Navi48Accel.kext; SB=/Library/GPUBundles/Navi48Metal.bundle; N=/usr/local/navi48
[ "$(v $FB)" = 0.0.60 ] && [ "$(v $AC)" = 0.0.25 ] && [ "$(v $SB)" = 286 ] || die "macOS 26 must run RDNA4 0.1.2 (RDNA4FB 0.0.60, Navi48Accel 0.0.25, Metal 286)"
for f in pc-translate.py pc-translate.sh n48-translate-one n48-translate.sb spirv-val apps/n48appallow python/bin/python3; do [ -e "$N/$f" ] || die "$N/$f missing (RDNA4 0.1.2 install incomplete)"; done
[ "$(dwarfdump --uuid "$PL/Navi48Metal27" 2>/dev/null | awk '{print $2}')" = FAE1894E-DC45-3F35-A7BA-F55157FE751A ] || die "payload/Navi48Metal27 is not the macOS 27 build this package expects"
SV="$SYS/System/Library/CoreServices/SystemVersion.plist"
[ "$(plutil -extract ProductBuildVersion raw "$SV" 2>/dev/null)" = 26B123 ] || die "$SYS is not macOS 27.2 (26B123): the driver knows only that build"
[ -d "$DATA/Library" ] && [ -d "$DATA/private/var" ] || die "$DATA is not a macOS Data volume"
[ "$(diskutil info "$SYS" 2>/dev/null | sed -n 's/^ *APFS Container: *//p')" = "$(diskutil info "$DATA" 2>/dev/null | sed -n 's/^ *APFS Container: *//p')" ] || die "system and data volume are not in the same container"
K="$SYS/System/Library"; AUX="$DATA/Library/KernelCollections/AuxiliaryKernelExtensions.kc"

# --- 1. link first
W=$(mktemp -d /private/tmp/rdna4-27.XXXXXX) || die "no work folder"; trap 'rm -rf "$W"' EXIT
mkdir "$W/repo"; cp -RX "$FB" "$AC" "$W/repo/" || die "kext copy"
IDS=(-b com.hackintosh.RDNA4FB -b com.navi48.accelprobe)
# keep the other kexts of the current collection (Liberator's NMXAudio, ...): found by bundle id on the macOS 27 Data volume or in a
# NullMoth kit on this Mac; a missing one stops the install (give it with --add-kext)
M27=$(md5 -q "$SYS/usr/libexec/a2x/a2xlaunch" 2>/dev/null)
if [ -f "$AUX" ]; then
  while IFS= read -r id; do
    case "$id" in com.hackintosh.RDNA4FB|com.navi48.accelprobe|"") continue;; esac
    # Apple graphics drivers a Liberator "apple" install (or its in-place update on macOS 27) put into the collection: not ours to keep
    case "$id" in com.apple.*) echo "not keeping $id (Apple driver from a Liberator graphics install)"; continue;; esac
    for k in "${ADD[@]+"${ADD[@]}"}"; do [ "$(bid "$k")" = "$id" ] && continue 2; done
    # the macOS 27 volume's own copy wins; else the NEWEST copy in a NullMoth kit (kits keep the same version number across betas)
    hit=""; best=0
    while IFS= read -r c; do [ "$(bid "$c")" = "$id" ] || continue
      case "$c" in "$DATA"/*) hit=$c; break;; esac
      # a kit whose a2x launcher is the one macOS 27 runs = the Liberator installed there: its copy wins
      kr=""; case "$c" in /Library/NullMothKit/*) kr=/Library/NullMothKit/${c#/Library/NullMothKit/}; kr=${kr%%/driver*};; /Library/NullMoth/v3-kit/*) kr=/Library/NullMoth/v3-kit;; esac
      [ -n "$kr" ] && [ -n "$M27" ] && [ "$(md5 -q "$kr/system/a2x/a2xlaunch" 2>/dev/null)" = "$M27" ] && { hit=$c; break; }
      t=$(stat -f %m "$c/Contents/MacOS/$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$c/Contents/Info.plist" 2>/dev/null)" 2>/dev/null || echo 0)
      [ "$t" -gt "$best" ] && { best=$t; hit=$c; }
    done < <(find "$DATA/Library/Extensions" "$DATA/Library/NullMoth" /Library/NullMoth/v3-kit /Library/NullMothKit -maxdepth 7 -name '*.kext' -type d 2>/dev/null)
    [ -n "$hit" ] || die "the current collection holds $id, which was not found to link again: give it with --add-kext (nothing changed)"
    echo "keeping $id from $hit"; ADD+=("$hit")
  done < <(/usr/bin/kmutil inspect -A "$AUX" 2>/dev/null | awk -F'\t' '/^(com|org|as|net|io)\./{print $1}')
fi
for k in "${ADD[@]+"${ADD[@]}"}"; do cp -RX "$k" "$W/repo/" || die "copy $k"; IDS+=(-b "$(bid "$k")"); done
chown -R root:wheel "$W/repo"; chmod -R go-w "$W/repo"
/usr/bin/kmutil create -n aux --allow-missing-kdk --kernel "$K/Kernels/kernel" -B "$K/KernelCollections/BootKernelExtensions.kc" \
  -S "$K/KernelCollections/SystemKernelExtensions.kc" --repository "$W/repo" --explicit-only "${IDS[@]}" -A "$W/aux.kc" > "$W/kmutil.log" 2>&1 \
  || { tail -n 15 "$W/kmutil.log"; die "the kexts did not link against macOS 27: nothing changed"; }
/usr/bin/kmutil inspect -A "$W/aux.kc" 2>/dev/null | grep -E '^(com|org|as)\.' || true
# Metal bundle
/usr/bin/ditto "$SB" "$W/Navi48Metal.bundle" && cp "$PL/Navi48Metal27" "$W/Navi48Metal.bundle/Contents/MacOS/Navi48Metal" || die "Metal bundle"
chown -R root:wheel "$W/Navi48Metal.bundle"; xattr -cr "$W/Navi48Metal.bundle"
/usr/bin/codesign --force --sign - "$W/Navi48Metal.bundle" >/dev/null 2>&1 && /usr/bin/codesign --verify "$W/Navi48Metal.bundle" || die "Metal bundle did not seal: nothing changed"

# --- 2. backup
BK="$DATA/Library/RDNA4-27-backup/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$BK" || die "backup folder"
[ -f "$AUX" ] && cp -p "$AUX" "$BK/AuxiliaryKernelExtensions.kc"
G="$DATA/Library/GPUBundles"; [ -d "$G/Navi48Metal.bundle" ] && /usr/bin/ditto "$G/Navi48Metal.bundle" "$BK/Navi48Metal.bundle"
[ -d "$DATA/usr/local/navi48" ] && /usr/bin/ditto "$DATA/usr/local/navi48" "$BK/navi48"
for p in com.navi48.translate.plist com.rdna4.apps27.plist; do [ -f "$DATA/Library/LaunchDaemons/$p" ] && cp -p "$DATA/Library/LaunchDaemons/$p" "$BK/"; done
CD="$DATA/Library/Preferences/com.apple.CoreDisplay.plist"; [ -f "$CD" ] && cp -p "$CD" "$BK/"
echo "backup: $BK"

# markers that exist now (uninstall keeps them)
for m in "$DATA/Library/Application Support/Navi48/allow-root-27" "$DATA/private/var/tmp/n48m-noshadow"; do [ -e "$m" ] && echo "$m" >> "$BK/markers.txt"; done

# --- 3. place
mkdir -p "$DATA/Library/KernelCollections"
cp -X "$W/aux.kc" "$AUX.new" && chown root:wheel "$AUX.new" && chmod 744 "$AUX.new" && mv -f "$AUX.new" "$AUX" || die "aux collection (backup: $BK)"
mkdir -p "$G"; rm -rf "$G/Navi48Metal.bundle.new" && /usr/bin/ditto "$W/Navi48Metal.bundle" "$G/Navi48Metal.bundle.new" && rm -rf "$G/Navi48Metal.bundle" && mv "$G/Navi48Metal.bundle.new" "$G/Navi48Metal.bundle" || die "Metal bundle (backup: $BK)"
for m in Navi48Metal.metal4-family Navi48Metal.metal4-on; do : > "$G/$m"; chown root:wheel "$G/$m"; chmod 644 "$G/$m"; done
mkdir -p "$DATA/Library/Application Support/Navi48"; : > "$DATA/Library/Application Support/Navi48/allow-root-27"; chown root:wheel "$DATA/Library/Application Support/Navi48/allow-root-27"
T="$DATA/usr/local/navi48"; mkdir -p "$T/apps"
for f in pc-translate.py pc-translate.sh n48-translate-one n48-translate.sb spirv-val; do cp -p "$N/$f" "$T/$f" || die "copy $f"; done
cp -p "$N/apps/n48appallow" "$T/apps/"; rm -rf "$T/python"; /usr/bin/ditto "$N/python" "$T/python" || die "copy python"
cp "$G/Navi48Metal.bundle/Contents/Resources/libn48xlate.dylib" "$T/libn48xlate.dylib"; chmod 755 "$T/libn48xlate.dylib"
cp "$HERE/apps27/n48apps27.sh" "$HERE/apps27/names27.txt" "$T/apps/"; chmod 755 "$T/apps/n48apps27.sh"
chown -R root:wheel "$T"
LD="$DATA/Library/LaunchDaemons"; mkdir -p "$LD"
cp "$HERE/services/com.navi48.translate.plist" "$HERE/apps27/com.rdna4.apps27.plist" "$LD/" && chown root:wheel "$LD/com.navi48.translate.plist" "$LD/com.rdna4.apps27.plist" && chmod 644 "$LD/com.navi48.translate.plist" "$LD/com.rdna4.apps27.plist" || die "launchd files"
V="$DATA/private/var/tmp"; mkdir -p "$V/n48m-spv" "$V/n48m-translate-state"
[ -d /private/var/tmp/n48m-spv ] && cp -Rn /private/var/tmp/n48m-spv/. "$V/n48m-spv/" 2>/dev/null
chown -R nobody:wheel "$V/n48m-spv" "$V/n48m-translate-state"; : > "$V/n48m-noshadow"; chown root:wheel "$V/n48m-noshadow"
[ -f "$CD" ] && /usr/libexec/PlistBuddy -c 'Delete :useIOP_onAMD' "$CD" >/dev/null 2>&1 && echo "CoreDisplay useIOP_onAMD removed"
# Liberator's lw-gate.sh: loginwindow and what launchd starts after it get N48M_ALLOW=1 (our Metal device for every app of the session)
LG="$DATA/Library/NullMoth/bringup/lw-gate.sh"
LW_OLD='start_loginwindow() { exec "$LW" "$@"; }'
LW_NEW='start_loginwindow() { export N48M_ALLOW=1; /bin/launchctl setenv N48M_ALLOW 1; exec "$LW" "$@"; }   # RDNA4: our Metal device for loginwindow and its children'
if [ -f "$LG" ] && ! grep -q 'N48M_ALLOW' "$LG"; then
  if grep -qF "$LW_OLD" "$LG"; then cp -p "$LG" "$BK/lw-gate.sh"; /usr/bin/python3 -I -c 'import sys;p,o,n=sys.argv[1:4];s=open(p).read();open(p,"w").write(s.replace(o,n,1))' "$LG" "$LW_OLD" "$LW_NEW" \
    && /bin/bash -n "$LG" && echo "lw-gate.sh: N48M_ALLOW line added" || { cp -p "$BK/lw-gate.sh" "$LG"; echo "WARNING: lw-gate.sh not changed"; }
  else echo "WARNING: lw-gate.sh has no stock start_loginwindow line: not changed (some apps may draw blank)"; fi
fi
# --- 6. the macOS 27 helper (com.rdna4.fix27): after a Liberator update made ON macOS 27 it links the driver again without macOS 26.
# macOS 27's kmutil cannot build an Intel collection, so it gets a private copy of THIS Mac's Tahoe kmutil + collection builder (made the way
# Liberator does it on macOS 27, with Liberator's own ggmacho tool from its kit on this Mac).
# The helper always gets its folder, its script and the video plug-in (this Mac's macOS 26 copy, RDNA4 0.1.2: Safari / browser AV1 + VP9
# on the card); it puts the plug-in on the macOS 27 system volume at its first boot. The link tool below is made only when it can be.
HK="$DATA/Library/RDNA4/k"; mkdir -p "$HK"; cp -f "$HERE/install/fix27.sh" "$HK/fix27.sh"
VP=/System/Library/Video/Plug-Ins/Navi48AV1Decoder.bundle
if [ -f "$VP/Contents/MacOS/Navi48AV1Decoder" ]; then rm -rf "$HK/Navi48AV1Decoder.bundle" && /usr/bin/ditto "$VP" "$HK/Navi48AV1Decoder.bundle" && echo "video plug-in $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$VP/Contents/Info.plist" 2>/dev/null) kept for macOS 27"
else echo "WARNING: no $VP on this macOS 26 (RDNA4 0.1.2 AV1 part not installed): videos on macOS 27 decode on the CPU"; fi
chown -R root:wheel "$DATA/Library/RDNA4"; chmod 755 "$DATA/Library/RDNA4" "$HK" "$HK/fix27.sh"
cp "$HERE/services/com.rdna4.fix27.plist" "$LD/" && chown root:wheel "$LD/com.rdna4.fix27.plist" && chmod 644 "$LD/com.rdna4.fix27.plist"
GG=""; for g in /Library/NullMoth/v3-kit/driver_apple/ggmacho /Library/NullMothKit/*/driver_apple/ggmacho; do [ -x "$g" ] && { [ -z "$GG" ] || [ "$g" -nt "$GG" ]; } && GG=$g; done
DC=""; for c in /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64 /System/Volumes/Preboot/Cryptexes/OS/System/Library/dyld/dyld_shared_cache_x86_64h; do [ -f "$c" ] && { DC=$c; break; }; done
if [ -n "$GG" ] && [ -n "$DC" ]; then
  KT="$W/k"; mkdir -p "$KT"
  if "$GG" rebuild "$DC" /usr/lib/libKernelCollectionBuilder.dylib "$KT/kcb.dylib" >/dev/null && "$GG" relink /usr/bin/kmutil "$KT/kmutil" /usr/lib/libKernelCollectionBuilder.dylib /Library/RDNA4/k/kcb.dylib >/dev/null; then
    codesign -d --entitlements - --xml /usr/bin/kmutil > "$KT/ents.plist" 2>/dev/null
    codesign -f -s - "$KT/kcb.dylib" >/dev/null 2>&1 && codesign -f -s - --entitlements "$KT/ents.plist" "$KT/kmutil" >/dev/null 2>&1
    for x in kmutil kcb.dylib; do cp -f "$KT/$x" "$HK/$x"; done
    rm -rf "$HK/RDNA4FB.kext" "$HK/Navi48Accel.kext"; cp -RX "$FB" "$AC" "$HK/"
    rm -rf "${HK:?}/extra"; mkdir "$HK/extra"; for k in "${ADD[@]+"${ADD[@]}"}"; do cp -RX "$k" "$HK/extra/"; done   # NMXAudio...: fix27 links them again
    chown -R root:wheel "$DATA/Library/RDNA4"; chmod 755 "$HK/kmutil"
    echo "macOS 27 helper com.rdna4.fix27 set up (link tools from this Mac's Tahoe, $(basename "$DC"))"
  else echo "WARNING: the macOS 27 helper was not set up (ggmacho failed): after a Liberator update made on macOS 27, boot macOS 26 once"; fi
else echo "WARNING: the macOS 27 helper was not set up (no Liberator kit with ggmacho on this Mac): after a Liberator update made on macOS 27, boot macOS 26 once"; fi
echo "installed: aux collection $(stat -f %z "$AUX") bytes, Metal $(v "$G/Navi48Metal.bundle") (macOS 27 build), services translate + apps27"
# the kit stays on this Mac for the keeper (com.rdna4.keep27 re-applies the driver when something replaced it on macOS 27)
KIT="/Library/Application Support/RDNA4-27"; mkdir -p "$KIT"
if [ "$HERE" != "$KIT/kit" ]; then rm -rf "$KIT/kit.new" && /usr/bin/ditto "$HERE" "$KIT/kit.new" && rm -rf "$KIT/kit" && mv "$KIT/kit.new" "$KIT/kit"; fi
vu() { diskutil info "$1" 2>/dev/null | sed -n 's/^ *Volume UUID: *//p'; }
{ grep -v -E '^(SYS_UUID|DATA_UUID)=' "$KIT/state" 2>/dev/null; printf 'SYS_UUID=%s\nDATA_UUID=%s\n' "$(vu "$SYS")" "$(vu "$DATA")"; } > "$KIT/state.new" && mv -f "$KIT/state.new" "$KIT/state"   # other keys (ESP_UUID, LIBERATOR) kept
echo "next: the EFI part (install/efi-27.sh), then boot macOS 27"
