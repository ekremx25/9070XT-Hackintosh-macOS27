#!/bin/bash
# Called by "RDNA4 macOS 27 Install.app" as root: install|uninstall|liberator <system> <data> <EFI device> [<Liberator kit .tar.gz>]. Log: /Library/Logs/RDNA4-macOS27.log
set -u
L=/Library/Logs/RDNA4-macOS27.log; exec >>"$L" 2>&1; echo "== $(date) $*"
H=$(cd "$(dirname "$0")" && pwd); act=$1; SYS=$2; DATA=$3; ESP=$4
# the keeper (com.rdna4.keep27) takes the same lock: it must not run install-27 while this one works
KL="/Library/Application Support/RDNA4-27"; mkdir -p "$KL"; exec 9>"$KL/.lock"; /usr/bin/lockf -t 600 9 || { echo "STOP: the keeper is busy"; exit 1; }
mounted=0; E=$(diskutil info "$ESP" 2>/dev/null | sed -n 's/^ *Mount Point: *//p')
[ -n "$E" ] || { diskutil mount "$ESP" >/dev/null && mounted=1; E=$(diskutil info "$ESP" | sed -n 's/^ *Mount Point: *//p'); }
[ -n "$E" ] || { echo "STOP: the EFI partition $ESP did not mount"; exit 1; }
rc=0
if [ "$act" = install ]; then
  extra=(); [ -n "${RDNA4_ADD_KEXT:-}" ] && extra=(--add-kext "$RDNA4_ADD_KEXT")
  /bin/bash "$H/install-27.sh" "$SYS" "$DATA" "${extra[@]+"${extra[@]}"}" && /bin/bash "$H/efi-27.sh" "$E" || rc=1
elif [ "$act" = liberator ]; then
  /bin/bash "$H/liberator-update.sh" "$SYS" "$DATA" "$E" "${5:?kit}" || rc=1
else
  /bin/bash "$H/uninstall-27.sh" "$DATA"; /bin/bash "$H/efi-27.sh" "$E" --undo || rc=1
fi
if { [ "$act" = install ] || [ "$act" = liberator ]; } && [ $rc = 0 ]; then
  K="/Library/Application Support/RDNA4-27"; pu=$(diskutil info "$ESP" | sed -n 's/^ *Disk \/ Partition UUID: *//p')
  grep -v '^ESP_UUID=' "$K/state" > "$K/state.new" 2>/dev/null; echo "ESP_UUID=$pu" >> "$K/state.new"; mv -f "$K/state.new" "$K/state"
  cp "$H/../services/com.rdna4.keep27.plist" /Library/LaunchDaemons/ && chown root:wheel /Library/LaunchDaemons/com.rdna4.keep27.plist && chmod 644 /Library/LaunchDaemons/com.rdna4.keep27.plist
  launchctl bootout system/com.rdna4.keep27 2>/dev/null; launchctl bootstrap system /Library/LaunchDaemons/com.rdna4.keep27.plist && echo "keeper on"
fi
if [ "$act" = uninstall ]; then launchctl bootout system/com.rdna4.keep27 2>/dev/null; rm -f /Library/LaunchDaemons/com.rdna4.keep27.plist; rm -rf "/Library/Application Support/RDNA4-27"; echo "keeper off"; fi
sync; [ $mounted = 1 ] && diskutil unmount "$ESP" >/dev/null
echo "== rc $rc"; exit $rc
