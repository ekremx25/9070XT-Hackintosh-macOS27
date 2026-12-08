#!/bin/bash
# RDNA4 on macOS 27, run at every boot of macOS 27 by com.rdna4.fix27 (root). Needs no macOS 26.
# When a Liberator update made on macOS 27 itself (Liberator's own Install) replaced the auxiliary kernel collection, the RDNA4
# driver (RDNA4FB + Navi48Accel) is linked into a new one together with the other non-Apple kexts that were there (NMXAudio...),
# with the private copy of Tahoe's kmutil in /Library/RDNA4/k (made by install-27.sh on macOS 26: macOS 27's own kmutil cannot
# build an Intel collection), and the Mac restarts ONCE. Also puts back the lw-gate N48M_ALLOW line and removes CoreDisplay
# useIOP_onAMD when Liberator wrote them again, and puts the video plug-in (Safari AV1 / VP9 on the card) on the system volume. Off: touch /Library/RDNA4/k/off. Test (relink + restart once): touch /Library/RDNA4/k/test-relink. Log: /Library/Logs/RDNA4-fix27.log
set -u
PATH=/usr/bin:/bin:/usr/sbin:/sbin
D=/Library/RDNA4/k; L=/Library/Logs/RDNA4-fix27.log
exec >>"$L" 2>&1; echo "== $(date) fix27"
[ "$(sw_vers -productVersion | cut -d. -f1)" = 27 ] || exit 0
[ -e "$D/off" ] && { echo "off"; exit 0; }
[ "$(sw_vers -buildVersion)" = 26B123 ] || { echo "macOS 27 build $(sw_vers -buildVersion): the driver knows only 26B123, nothing done"; exit 0; }
reboot=0
# --- lw-gate: N48M_ALLOW for loginwindow and the apps of the session
LG=/Library/NullMoth/bringup/lw-gate.sh
LW_OLD='start_loginwindow() { exec "$LW" "$@"; }'
LW_NEW='start_loginwindow() { export N48M_ALLOW=1; /bin/launchctl setenv N48M_ALLOW 1; exec "$LW" "$@"; }   # RDNA4: our Metal device for loginwindow and its children'
if [ -f "$LG" ] && ! grep -q N48M_ALLOW "$LG" && grep -qF "$LW_OLD" "$LG"; then
  cp -p "$LG" "$D/lw-gate.sh.stock"
  c=$(cat "$LG"; printf x); c=${c%x}; printf '%s' "${c/"$LW_OLD"/"$LW_NEW"}" > "$LG.new" && /bin/bash -n "$LG.new" && grep -q N48M_ALLOW "$LG.new" \
    && cat "$LG.new" > "$LG" && { echo "lw-gate.sh: N48M_ALLOW line back"; reboot=1; }; rm -f "$LG.new"
fi
CD=/Library/Preferences/com.apple.CoreDisplay.plist
[ -f "$CD" ] && /usr/libexec/PlistBuddy -c 'Print :useIOP_onAMD' "$CD" >/dev/null 2>&1 && /usr/libexec/PlistBuddy -c 'Delete :useIOP_onAMD' "$CD" && { echo "CoreDisplay useIOP_onAMD removed"; reboot=1; }

# --- the VideoToolbox plug-in (Safari / browser AV1 + VP9 on the card): install-27.sh left macOS 26's copy in $D. It belongs on the
# system volume, which only macOS 27 itself can write (Liberator disables authenticated-root: mount -uw /). A Liberator update may
# remove it: put back when missing or different. No restart: quit and open Safari.
VP=/System/Library/Video/Plug-Ins/Navi48AV1Decoder.bundle; VS="$D/Navi48AV1Decoder.bundle"
if [ -f "$VS/Contents/MacOS/Navi48AV1Decoder" ] && ! cmp -s "$VS/Contents/MacOS/Navi48AV1Decoder" "$VP/Contents/MacOS/Navi48AV1Decoder"; then
  if mount -uw / 2>/dev/null && rm -rf "$VP.new" && /usr/bin/ditto "$VS" "$VP.new" && chown -R root:wheel "$VP.new" && rm -rf "$VP" && mv "$VP.new" "$VP"; then
    echo "video plug-in placed: $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$VP/Contents/Info.plist" 2>/dev/null)"
  else rm -rf "$VP.new"; echo "WARNING: video plug-in not placed (system volume not writable?): videos decode on the CPU"; fi
fi

# --- the auxiliary collection
AUX=/Library/KernelCollections/AuxiliaryKernelExtensions.kc; KM="$D/kmutil"
nokm=0; [ -x "$KM" ] || { echo "no link tool in $D (install-27.sh could not make one): the collection is not checked"; nokm=1; }
B=/System/Library/KernelCollections/BootKernelExtensions.kc; S=/System/Library/KernelCollections/SystemKernelExtensions.kc
v() { /usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$1/Contents/Info.plist" 2>/dev/null; }
bid() { /usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$1/Contents/Info.plist" 2>/dev/null; }
inside=$([ -f "$AUX" ] && "$KM" inspect -A "$AUX" -B "$B" -S "$S" 2>/dev/null | awk -F'\t' '{print $1" "$2}')
want_fb="com.hackintosh.RDNA4FB $(v "$D/RDNA4FB.kext")"; want_ac="com.navi48.accelprobe $(v "$D/Navi48Accel.kext")"
force=0; [ -e "$D/test-relink" ] && { rm -f "$D/test-relink"; force=1; echo "test: relink forced"; }
if [ $nokm = 1 ]; then
  :
elif [ $force = 0 ] && [ -n "$inside" ] && echo "$inside" | grep -qx "$want_fb" && echo "$inside" | grep -qx "$want_ac"; then
  echo "aux collection has the driver"
else
  [ -z "$inside" ] && [ -f "$AUX" ] && { "$KM" inspect -A "$AUX" -B "$B" -S "$S" 2>&1 | tail -3; }
  # do not loop: one try per collection that came from somewhere else
  sum=$(md5 -q "$AUX" 2>/dev/null || echo none)
  if [ $force = 0 ] && [ -e "$D/.tried-$sum" ]; then echo "already tried once on this collection ($sum): nothing done; see above"; exit 1; fi
  : > "$D/.tried-$sum"
  echo "aux collection lacks the driver: linking it again"
  W=$(mktemp -d /var/tmp/r4k.XXXXXX) || exit 1; trap 'rm -rf "$W"' EXIT
  mkdir "$W/repo"; cp -RX "$D/RDNA4FB.kext" "$D/Navi48Accel.kext" "$W/repo/" || exit 1
  IDS=(-b com.hackintosh.RDNA4FB -b com.navi48.accelprobe)
  for id in $(echo "$inside" | awk '{print $1}'); do
    case "$id" in com.hackintosh.RDNA4FB|com.navi48.accelprobe|com.apple.*|"") continue;; esac
    hit=""; best=0
    while IFS= read -r c; do [ "$(bid "$c")" = "$id" ] || continue
      t=$(stat -f %m "$c/Contents/Info.plist" 2>/dev/null || echo 0); [ "$t" -gt "$best" ] && { best=$t; hit=$c; }
    done < <(find /Library/Extensions /Library/NullMoth -maxdepth 7 -name '*.kext' -type d 2>/dev/null)
    # no copy on the disk (Liberator links from a work folder): the one install-27 kept next to this script
    [ -z "$hit" ] && for c in "$D"/extra/*.kext; do [ "$(bid "$c")" = "$id" ] && { hit=$c; break; }; done
    if [ -n "$hit" ]; then echo "keeping $id from $hit"; cp -RX "$hit" "$W/repo/"; IDS+=(-b "$id"); else echo "WARNING: $id not found on disk: left out"; fi
  done
  chown -R root:wheel "$W/repo"; chmod -R go-w "$W/repo"
  "$KM" create -n aux -a x86_64 --allow-missing-kdk --build 26B123 -z --no-authentication --kernel /System/Library/Kernels/kernel \
    -B "$B" -S "$S" --repository "$W/repo" -x "${IDS[@]}" -A "$W/aux.kc" > "$W/kmutil.log" 2>&1 \
    || { tail -n 15 "$W/kmutil.log"; echo "link FAILED: nothing changed"; exit 1; }
  "$KM" inspect -A "$W/aux.kc" -B "$B" -S "$S" 2>/dev/null | grep -E '^(com|org|as)\.' || true
  [ -f "$AUX" ] && { cp -p "$AUX" "$D/aux-before-$(date +%Y%m%d-%H%M%S).kc"; ls -t "$D"/aux-before-*.kc | tail -n +3 | while IFS= read -r o; do rm -f "$o"; done; }
  mkdir -p /Library/KernelCollections
  cp -X "$W/aux.kc" "$AUX.new" && chown root:wheel "$AUX.new" && chmod 744 "$AUX.new" && mv -f "$AUX.new" "$AUX" || { echo "could not place the collection"; exit 1; }
  echo "aux collection replaced ($(stat -f %z "$AUX") bytes)"; reboot=1
fi
if [ $reboot = 1 ]; then
  # never a restart loop: at most one restart by this script per 20 minutes
  if [ -e "$D/.restarted" ] && [ $(( $(date +%s) - $(stat -f %m "$D/.restarted") )) -lt 1200 ]; then echo "restarted less than 20 min ago: not again (restart by hand)"; exit 0; fi
  : > "$D/.restarted"; sync; echo "restarting once so the driver loads"; /sbin/shutdown -r now
fi
exit 0
