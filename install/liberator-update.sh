#!/bin/bash
# Liberator update for a macOS 27 that runs the RDNA4 driver, done from macOS 26 (Tahoe) of the same Mac, as root:
#   sudo ./install/liberator-update.sh "/Volumes/<macOS 27>" "/Volumes/<macOS 27> - Data" <EFI mount point> <kit .tar.gz or kit folder>
# The kit is Liberator's "nullmoth-v3-kit-<version>.tar.gz" from its GitHub release (the big file next to the app zip).
# Why not the Liberator app's Install on macOS 27: on the "apple" graphics path it links Tahoe's Apple graphics drivers into a new
# auxiliary kernel collection, which removes RDNA4FB + Navi48Accel. This script does what that update changes, and keeps the driver:
#  1. Liberator's system installer (a2x interpreter, start-up scripts, daemons) --dry-run, then --apply against the macOS 27 volumes
#  2. Liberator's own kexts in the EFI that boots macOS 27 replaced by the kit's when they differ (only the a2x / platform ones that
#     are already there; Lilu, Bluetooth, NVIDIA and every other kext are left alone; old copies in EFI/RDNA4-pre-<kit>)
#  3. install-27.sh again: the auxiliary collection linked with the kit's NMXAudio (audio driver) + RDNA4FB + Navi48Accel, the
#     lw-gate line, Metal bundle, services; then efi-27.sh (our EFI entry + the owner's fan setting in the boot-args, unchanged when already there)
# The kit's OpenCore config changes are NOT applied: check the release notes; Beta 8 -> Beta 9 and Beta 9 -> Beta 10 had none (Beta 10 changed only the a2x interpreter).
# Backups: <Data>/Library/RDNA4-27-backup-liberator/<kit>-<time>/ (bringup folder), Liberator's own run backup, install-27's backup.
set -u
die() { echo "STOP: $*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || die "run with sudo"
[ "$(sw_vers -productVersion | cut -d. -f1)" = 26 ] || die "run this on macOS 26"
[ $# -eq 4 ] || die "usage: sudo $0 \"/Volumes/<macOS 27>\" \"/Volumes/<macOS 27> - Data\" <EFI mount point> <kit .tar.gz or folder>"
SYS=${1%/}; DATA=${2%/}; E=${3%/}; SRC=${4%/}
HERE=$(cd "$(dirname "$0")" && pwd)
[ "$(plutil -extract ProductBuildVersion raw "$SYS/System/Library/CoreServices/SystemVersion.plist" 2>/dev/null)" = 26B123 ] || die "$SYS is not macOS 27.2 (26B123)"
[ -d "$DATA/Library/NullMoth/bringup" ] || die "$DATA has no Liberator install (Library/NullMoth/bringup)"
[ -f "$E/EFI/OC/config.plist" ] || die "$E is not an OpenCore EFI"

# --- the kit: unpacked root-owned into /Library/NullMothKit/<name> (Liberator keeps its kits there too)
case "$SRC" in
  *.tar.gz|*.tgz)
    [ -f "$SRC" ] || die "$SRC not found"
    name=$(basename "$SRC"); name=${name%.tar.gz}; name=${name%.tgz}; name=${name#nullmoth-}
    case "$name" in v3-kit-*) ;; *) die "$SRC is not a Liberator v3 kit (nullmoth-v3-kit-<version>.tar.gz)";; esac
    KD=/Library/NullMothKit/$name
    if [ ! -f "$KD/v3-kit.json" ]; then
      mkdir -p /Library/NullMothKit; T=$(mktemp -d /Library/NullMothKit/.unpack.XXXXXX) || die "no work folder"
      echo "unpacking $(basename "$SRC") ..."
      tar -xzf "$SRC" -C "$T" || { rm -rf "${T:?}"; die "the kit did not unpack"; }
      top="$T/v3-kit"; [ -f "$top/v3-kit.json" ] || { rm -rf "${T:?}"; die "no v3-kit/v3-kit.json in $SRC"; }
      rm -rf "${KD:?}" && mv "$top" "$KD" && rm -rf "${T:?}" || die "could not place the kit in $KD"
      chown -R root:wheel "$KD"; chmod -R go-w "$KD"
    fi;;
  *) [ -f "$SRC/v3-kit.json" ] || die "$SRC is not a kit folder (no v3-kit.json)"; KD=$SRC; name=$(basename "$SRC");;
esac
mf() { /usr/bin/python3 -I -c 'import json,sys;d=json.load(open(sys.argv[1]));print(d.get(sys.argv[2],""))' "$KD/v3-kit.json" "$1"; }
[ "$(mf kit)" = nullmoth-v3-macos27 ] && [ "$(mf darwin)" = 27 ] || die "$KD is not a macOS 27 Liberator kit"
SI="$KD/system/install-system.sh"; NA="$KD/driver_apple/payload/Library/Extensions/NMXAudio.kext"
[ -f "$SI" ] && [ -d "$NA" ] || die "the kit has no system installer or NMXAudio"
echo "kit: $KD"

# --- backup of what the system installer rewrites and we changed (lw-gate.sh)
BK="$DATA/Library/RDNA4-27-backup-liberator/$name-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$BK" || die "backup folder"
/usr/bin/ditto "$DATA/Library/NullMoth/bringup" "$BK/bringup" || die "backup of the bringup folder"
echo "backup: $BK"

# --- 1. Liberator's system package
cd "$KD/system" || die "kit system folder"
bash ./install-system.sh --system "$SYS" --data "$DATA" --dry-run >/dev/null || die "Liberator's system installer refused its dry run: nothing changed"
bash ./install-system.sh --system "$SYS" --data "$DATA" --apply || die "Liberator's system installer stopped (its own backup is on the macOS 27 Data volume; ours: $BK)"
cd / || true
echo "Liberator system package $name applied"

# --- 2. Liberator's kexts in the EFI
P="$E/EFI/RDNA4-pre-$name"; n_rep=0
for k in A2XACPIPlatform a2x_exec_hook efinvram efiruntime smbios NetArm2x86IOAPIC NativeUSBHIDRoute NMXRTC A2XCPUPM; do
  t="$E/EFI/OC/Kexts/$k.kext"; s="$KD/Kexts/$k.kext"
  [ -d "$t" ] && [ -d "$s" ] || continue
  diff -rq "$s" "$t" >/dev/null 2>&1 && continue
  mkdir -p "$P"; [ -e "$P/$k.kext" ] || /usr/bin/ditto "$t" "$P/$k.kext"
  rm -rf "${t:?}" && /usr/bin/ditto "$s" "$t" && n_rep=$((n_rep+1)) && echo "EFI: $k.kext replaced (old copy: EFI/RDNA4-pre-$name)"
done
echo "EFI: $n_rep Liberator kext(s) replaced"

# --- 3. our driver again, with the kit's audio driver
/bin/bash "$HERE/install-27.sh" "$SYS" "$DATA" --add-kext "$NA" || die "install-27 stopped after the Liberator update: see above (backup $BK)"
/bin/bash "$HERE/efi-27.sh" "$E" || die "efi-27 stopped"
K="/Library/Application Support/RDNA4-27"
[ -f "$K/state" ] && { grep -v '^LIBERATOR=' "$K/state" > "$K/state.new"; echo "LIBERATOR=$name" >> "$K/state.new"; mv -f "$K/state.new" "$K/state"; }
echo "Liberator $name + RDNA4 ready on macOS 27: restart and boot macOS 27"
