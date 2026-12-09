#!/bin/bash
# com.rdna4.keep27 (macOS 26, root; at boot, every 30 min and when a volume mounts). Checks that the macOS 27 install still has the RDNA4
# driver (aux collection with RDNA4FB + Navi48Accel, the macOS 27 Metal executable, the services, the EFI kext + entry). When something
# replaced it (a Liberator update re-laying its files, ...) the driver is installed again from the kit kept in
# /Library/Application Support/RDNA4-27/kit, with backups as always. It never installs on a macOS 27 build the driver does not know.
# Off: sudo launchctl bootout system/com.rdna4.keep27 ; or touch "/Library/Application Support/RDNA4-27/keeper-off"
set -u
PATH=/usr/bin:/bin:/usr/sbin:/sbin
K="/Library/Application Support/RDNA4-27"; L=/Library/Logs/RDNA4-macOS27.log
[ -f "$K/state" ] && [ -d "$K/kit" ] && [ ! -e "$K/keeper-off" ] || exit 0
# a newer Liberator: ask the user once and update (install/libcheck27.sh, at most every 6 h), before the driver check below
[ -f "$K/kit/install/libcheck27.sh" ] && /bin/bash "$K/kit/install/libcheck27.sh"
exec 9>"$K/.lock"; /usr/bin/lockf -t 0 9 2>/dev/null || exit 0
. "$K/state"
mp() { [ -n "$1" ] && diskutil info "$1" 2>/dev/null | sed -n 's/^ *Mount Point: *//p'; }
SYS=$(mp "${SYS_UUID:-}"); DATA=$(mp "${DATA_UUID:-}")
[ -n "$SYS" ] && [ -n "$DATA" ] || exit 0          # macOS 27 disk not mounted: nothing to check
note() { echo "$(date '+%F %T') keeper: $*" >> "$L"
  u=$(stat -f %u /dev/console); [ "$u" -gt 0 ] 2>/dev/null && launchctl asuser "$u" osascript -e "display notification \"$*\" with title \"RDNA4 macOS 27\"" >/dev/null 2>&1; }
b=$(plutil -extract ProductBuildVersion raw "$SYS/System/Library/CoreServices/SystemVersion.plist" 2>/dev/null)
if [ "$b" != 26B123 ]; then [ -e "$K/.warned-$b" ] || { note "macOS 27 is now build $b: the driver knows only 26B123, nothing changed"; : > "$K/.warned-$b"; }; exit 0; fi
v() { /usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$1/Contents/Info.plist" 2>/dev/null; }
why=""
EXP_FB=0.0.60; EXP_AC=0.0.25   # the versions this kit links (RDNA4 0.1.2 and 0.1.3)
if [ "$(v /Library/Extensions/RDNA4FB.kext)" != $EXP_FB ] || [ "$(v /Library/Extensions/Navi48Accel.kext)" != $EXP_AC ]; then
  [ -e "$K/.warned-26" ] || { note "the macOS 26 driver is no longer 0.1.2 or 0.1.3: get the matching macOS 27 package; nothing changed"; : > "$K/.warned-26"; }; exit 0; fi
inside=$(/usr/bin/kmutil inspect -A "$DATA/Library/KernelCollections/AuxiliaryKernelExtensions.kc" 2>/dev/null | awk -F'\t' '{print $1" "$2}')
echo "$inside" | grep -qx "com.hackintosh.RDNA4FB $EXP_FB" || why="$why aux-collection"
echo "$inside" | grep -qx "com.navi48.accelprobe $EXP_AC" || why="$why aux-collection"
[ "$(dwarfdump --uuid "$DATA/Library/GPUBundles/Navi48Metal.bundle/Contents/MacOS/Navi48Metal" 2>/dev/null | awk '{print $2}')" = \
  "$(dwarfdump --uuid "$K/kit/payload/Navi48Metal27" | awk '{print $2}')" ] || why="$why metal"
for f in Library/LaunchDaemons/com.navi48.translate.plist Library/LaunchDaemons/com.rdna4.apps27.plist usr/local/navi48/pc-translate.py \
         usr/local/navi48/apps/n48apps27.sh "Library/Application Support/Navi48/allow-root-27"; do [ -e "$DATA/$f" ] || { why="$why services"; break; }; done
LG="$DATA/Library/NullMoth/bringup/lw-gate.sh"; [ -f "$LG" ] && ! grep -q N48M_ALLOW "$LG" && grep -q 'start_loginwindow() { exec' "$LG" && why="$why services"
efi=0; E=""; m=0
if [ -n "${ESP_UUID:-}" ]; then
  E=$(mp "$ESP_UUID"); [ -n "$E" ] || { diskutil mount "$ESP_UUID" >/dev/null 2>&1 && m=1; E=$(mp "$ESP_UUID"); }
  if [ -n "$E" ]; then
    [ "$(v "$E/EFI/OC/Kexts/Navi48Bringup27.kext")" = "$(v "$K/kit/payload/Navi48Bringup27.kext")" ] || efi=1
    grep -q '<string>Navi48Bringup27.kext</string>' "$E/EFI/OC/config.plist" 2>/dev/null || efi=1
    # macOS 26's NVRAM values that macOS 27 reads from boot-args (the list of efi-27.sh): a changed fan setting is copied again
    # (0.1.160: the macOS 27 switches themselves are driver defaults and are no longer looked for in the boot-args)
    for n in navi48-vcnrt navi48-fan-zero navi48-fan-curve; do
      val=$(nvram "$n" 2>/dev/null | cut -f2-)
      case "$val" in ""|*[!A-Za-z0-9:,._-]*) continue;; esac
      [ "$n=$val" = navi48-vcnrt=2 ] && continue
      grep -qF "$n=$val" "$E/EFI/OC/config.plist" 2>/dev/null || efi=1
    done
  fi
fi
[ $efi = 1 ] && why="$why efi"
if [ -z "$why" ]; then [ $m = 1 ] && diskutil unmount "$ESP_UUID" >/dev/null 2>&1; exit 0; fi
if [ -e "$K/.failed" ] && [ $(( $(date +%s) - $(stat -f %m "$K/.failed") )) -lt 86400 ]; then [ $m = 1 ] && diskutil unmount "$ESP_UUID" >/dev/null 2>&1; exit 0; fi
note "driver missing or replaced on macOS 27 ($why): installing it again"
rc=0
case "$why" in *aux-collection*|*metal*|*services*) /bin/bash "$K/kit/install/install-27.sh" "$SYS" "$DATA" >> "$L" 2>&1 || rc=1;; esac
[ $efi = 1 ] && [ -n "$E" ] && { /bin/bash "$K/kit/install/efi-27.sh" "$E" >> "$L" 2>&1 || rc=1; }
sync; [ $m = 1 ] && diskutil unmount "$ESP_UUID" >/dev/null 2>&1
if [ $rc = 0 ]; then rm -f "$K/.failed"; note "macOS 27: driver installed again"; else : > "$K/.failed"; note "macOS 27: re-install FAILED (next try in 24 h), see $L"; fi
