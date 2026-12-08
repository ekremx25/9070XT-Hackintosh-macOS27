#!/bin/bash
# RDNA4 driver for macOS 27 - EFI part (OpenCore). Run as root on macOS 26 with the EFI partition that boots macOS 27 mounted:
#   sudo ./install/efi-27.sh /Volumes/EFI            add / update
#   sudo ./install/efi-27.sh /Volumes/EFI --undo     put back the config.plist and kext from before the first run
# What it does in EFI/OC:
#  - Kexts/Navi48Bringup27.kext = payload/Navi48Bringup27.kext (kernel 0.1.160 = macOS 26's 0.1.158 + patches/kernel-0.1.158-to-0.1.160.patch:
#    on macOS 27 the switches it needs are the driver's defaults and the text switches are read from boot-args too; its Info.plist without
#    the two Apple AMD personalities macOS 27 does not have)
#  - config.plist Kernel > Add: an entry for Navi48Bringup27.kext with MinKernel 27.0.0; the macOS 26 Navi48Bringup.kext entry gets
#    MaxKernel 26.99.99 if it has none (only one of the two may load)
#  - boot-args: since 0.1.160 the driver needs none on macOS 27 (navi48-nativeboot=1 navi48-dp2boot=1 navi48-bootrates=1 navi48-dp2idle=1
#    navi48-dp2hidpi=1 navi48-dp2hdmi=1 navi48-surfalign=1 navi48-vcnrt=2 are its defaults there; entries an older kit wrote stay and do
#    no harm, and an entry of the same name still wins, e.g. navi48-nativeboot=0). Only the owner's own settings are copied from this
#    Mac's macOS 26 NVRAM, which macOS 27 cannot read at start: navi48-fan-zero / navi48-fan-curve (the fan setting; with none the
#    driver keeps the card's own fan policy) and navi48-vcnrt when it is not 2 (an old value of the same name is replaced)
# Backups next to the files: config.plist.rdna4-27-orig + Kexts/Navi48Bringup27.kext.rdna4-27-orig (before the first run; --undo goes
# back to them), config.plist.rdna4-27-last (before the newest run).
set -u
die() { echo "STOP: $*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || die "run with sudo"
E=${1:-}; E=${E%/}; C="$E/EFI/OC/config.plist"; [ -f "$C" ] || die "usage: sudo $0 /Volumes/EFI [--undo]  (no EFI/OC/config.plist there)"
P=/usr/libexec/PlistBuddy; KD="$E/EFI/OC/Kexts"; T="$KD/Navi48Bringup27.kext"; G=7C436110-AB2A-4BBB-A880-FE41995C9F82
if [ "${2:-}" = --undo ]; then   # back to the state before the FIRST run (the keeper may have run it again since)
  [ -f "$C.rdna4-27-orig" ] || die "no original config.plist backup (config.plist.rdna4-27-orig)"
  cp -p "$C.rdna4-27-orig" "$C" && echo "config.plist back to the original"
  rm -rf "$T"; if [ -d "$T.rdna4-27-orig" ]; then cp -R "$T.rdna4-27-orig" "$T" && echo "original kext back"; else echo "kext removed (there was none)"; fi
  rm -rf "$C.rdna4-27-orig" "$T.rdna4-27-orig"; exit 0
fi
HERE=$(cd "$(dirname "$0")/.." && pwd); NK=$HERE/payload/Navi48Bringup27.kext
[ "$($P -c 'Print :CFBundleVersion' "$NK/Contents/Info.plist")" = 0.1.160 ] || die "payload kext is not 0.1.160"
plutil -lint -s "$C" || die "config.plist is not valid"
if [ ! -f "$C.rdna4-27-orig" ]; then cp -p "$C" "$C.rdna4-27-orig" || die "backup"; [ -d "$T" ] && { cp -R "$T" "$T.rdna4-27-orig" || die "kext backup"; }; fi
cp -p "$C" "$C.rdna4-27-last" || die "backup"
rm -rf "$T" && cp -R "$NK" "$T" || die "kext copy (backup: $C.rdna4-27-last)"
i=0; n26=""; n27=""
while $P -c "Print :Kernel:Add:$i:BundlePath" "$C" >/dev/null 2>&1; do
  case "$($P -c "Print :Kernel:Add:$i:BundlePath" "$C")" in Navi48Bringup.kext) n26=$i;; Navi48Bringup27.kext) n27=$i;; esac; i=$((i+1)); done
if [ -n "$n26" ] && [ -z "$($P -c "Print :Kernel:Add:$n26:MaxKernel" "$C" 2>/dev/null)" ]; then $P -c "Set :Kernel:Add:$n26:MaxKernel 26.99.99" "$C"; echo "Navi48Bringup.kext: MaxKernel 26.99.99"; fi
if [ -z "$n27" ]; then
  $P -c "Add :Kernel:Add:$i dict" -c "Add :Kernel:Add:$i:Arch string Any" -c "Add :Kernel:Add:$i:BundlePath string Navi48Bringup27.kext" \
     -c "Add :Kernel:Add:$i:Comment string RDNA4 kernel driver for macOS 27" -c "Add :Kernel:Add:$i:Enabled bool true" \
     -c "Add :Kernel:Add:$i:ExecutablePath string Contents/MacOS/Navi48Bringup" -c "Add :Kernel:Add:$i:MaxKernel string" \
     -c "Add :Kernel:Add:$i:MinKernel string 27.0.0" -c "Add :Kernel:Add:$i:PlistPath string Contents/Info.plist" "$C" || die "config entry"
  echo "config entry $i added (MinKernel 27.0.0)"
else $P -c "Set :Kernel:Add:$n27:Enabled true" -c "Set :Kernel:Add:$n27:MinKernel 27.0.0" "$C"; echo "config entry $n27 kept, enabled"; fi
ba=$($P -c "Print :NVRAM:Add:$G:boot-args" "$C" 2>/dev/null) || ba=""
# macOS 26's NVRAM values of the owner's settings macOS 27 reads from boot-args (same list in keep27.sh): only a value NVRAM holds is
# written; navi48-vcnrt=2 is the driver's default on macOS 27 and is left out
for n in navi48-vcnrt navi48-fan-zero navi48-fan-curve; do
  val=$(nvram "$n" 2>/dev/null | cut -f2-)
  case "$val" in ""|*[!A-Za-z0-9:,._-]*) continue;; esac
  ba=$(echo " $ba " | sed -E "s/ $n=[^ ]*//g"); [ "$n=$val" = navi48-vcnrt=2 ] || ba="$ba $n=$val"
done
ba=$(echo "$ba" | tr -s ' ' | sed 's/^ *//; s/ *$//'); $P -c "Set :NVRAM:Add:$G:boot-args $ba" "$C" 2>/dev/null || $P -c "Add :NVRAM:Add:$G:boot-args string $ba" "$C"
plutil -lint -s "$C" || { cp -p "$C.rdna4-27-last" "$C"; die "config.plist became invalid: the backup was put back"; }
echo "boot-args: $ba"
echo "done (original: $C.rdna4-27-orig)"
