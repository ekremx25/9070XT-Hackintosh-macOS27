#!/bin/bash
# Tests install/efi-27.sh on a made-up EFI folder (no Mac disk, no root, no NVRAM): runs it twice, then --undo, and checks
# config.plist each time. Needs bash and a PlistBuddy: macOS has one; on Linux tests/plistbuddy.py stands in for it.
#   tests/efi-27-test.sh
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); W=$(mktemp -d); trap 'rm -rf "$W"' EXIT
fail() { echo "FAIL: $*"; exit 1; }
# A copy of the repo's install/ next to a stub payload kext, with root, PlistBuddy, plutil and nvram replaced
mkdir -p "$W/repo/install" "$W/repo/payload/Navi48Bringup27.kext/Contents/MacOS" "$W/bin"
cp "$R/install/efi-27.sh" "$W/repo/install/"
cp "$R/source/kernel/navi48-bringup/Info-macos27.plist" "$W/repo/payload/Navi48Bringup27.kext/Contents/Info.plist"
echo stub > "$W/repo/payload/Navi48Bringup27.kext/Contents/MacOS/Navi48Bringup"
if [ -x /usr/libexec/PlistBuddy ] && [ "$(uname)" = Darwin ]; then PB=/usr/libexec/PlistBuddy
else PB="$W/bin/PlistBuddy"; printf '#!/bin/sh\nexec python3 "%s" "$@"\n' "$R/tests/plistbuddy.py" > "$PB"; chmod 755 "$PB"; fi
sed -e "s|^P=/usr/libexec/PlistBuddy;|P=\"$PB\";|" -e 's/\[ "\$(id -u)" = 0 \] || die "run with sudo"/:/' "$R/install/efi-27.sh" > "$W/repo/install/efi-27.sh"
grep -q "^P=\"$PB\";" "$W/repo/install/efi-27.sh" || fail "could not point the script at the test PlistBuddy"
# nvram: the owner's fan setting from macOS 26, nothing else
cat > "$W/bin/nvram" <<'N'
#!/bin/sh
case "$1" in navi48-fan-curve) printf 'navi48-fan-curve\t40:30,70:60,85:100\n';; *) echo "nvram: Error getting variable - '$1'" >&2; exit 1;; esac
N
command -v plutil >/dev/null 2>&1 || printf '#!/bin/sh\n[ "$1" = -lint ] && shift; [ "$1" = -s ] && shift; python3 -c "import plistlib,sys; plistlib.load(open(sys.argv[1],\\"rb\\"))" "$1"\n' > "$W/bin/plutil"
chmod 755 "$W/bin/"*
export PATH="$W/bin:$PATH"
# The EFI: a macOS 26 Navi48Bringup entry with an empty MaxKernel (OpenCore writes every key) and boot-args with an old navi48 entry
E="$W/EFI"; mkdir -p "$E/EFI/OC/Kexts/Navi48Bringup.kext"; C="$E/EFI/OC/config.plist"
cat > "$C" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Kernel</key><dict><key>Add</key><array>
<dict><key>Arch</key><string>Any</string><key>BundlePath</key><string>Lilu.kext</string><key>Enabled</key><true/><key>MaxKernel</key><string></string><key>MinKernel</key><string></string></dict>
<dict><key>Arch</key><string>Any</string><key>BundlePath</key><string>Navi48Bringup.kext</string><key>Enabled</key><true/><key>MaxKernel</key><string></string><key>MinKernel</key><string></string></dict>
</array></dict>
<key>NVRAM</key><dict><key>Add</key><dict><key>7C436110-AB2A-4BBB-A880-FE41995C9F82</key><dict>
<key>boot-args</key><string>-v keepsyms=1 navi48-fan-curve=50:40,90:100</string>
</dict></dict></dict>
</dict></plist>
P
cp "$C" "$W/config.before"
get() { "$PB" -c "Print :$1" "$C" 2>/dev/null; }
check_run() {
  [ "$(get Kernel:Add:1:MaxKernel)" = 26.99.99 ] || fail "macOS 26 entry has no MaxKernel 26.99.99"
  n=0; i=0; while get "Kernel:Add:$i:BundlePath" >/dev/null; do [ "$(get Kernel:Add:$i:BundlePath)" = Navi48Bringup27.kext ] && { n=$((n+1)); j=$i; }; i=$((i+1)); done
  [ "$n" = 1 ] || fail "$n Navi48Bringup27.kext entries (want 1)"
  [ "$(get Kernel:Add:$j:MinKernel)" = 27.0.0 ] || fail "macOS 27 entry MinKernel"
  [ "$(get Kernel:Add:$j:Enabled)" = true ] || fail "macOS 27 entry not enabled"
  [ "$(get NVRAM:Add:7C436110-AB2A-4BBB-A880-FE41995C9F82:boot-args)" = "-v keepsyms=1 navi48-fan-curve=40:30,70:60,85:100" ] \
    || fail "boot-args: $(get NVRAM:Add:7C436110-AB2A-4BBB-A880-FE41995C9F82:boot-args)"
  [ -f "$E/EFI/OC/Kexts/Navi48Bringup27.kext/Contents/Info.plist" ] || fail "kext not copied"
  [ -f "$C.rdna4-27-orig" ] && [ -f "$C.rdna4-27-last" ] || fail "backups missing"
}
bash "$W/repo/install/efi-27.sh" "$E" > "$W/run1.log" 2>&1 || { cat "$W/run1.log"; fail "first run"; }
check_run; echo "ok: first run"
bash "$W/repo/install/efi-27.sh" "$E/" > "$W/run2.log" 2>&1 || { cat "$W/run2.log"; fail "second run"; }
check_run; cmp -s "$C.rdna4-27-orig" "$W/config.before" || fail "second run changed the original backup"; echo "ok: second run (no duplicate entry)"
bash "$W/repo/install/efi-27.sh" "$E" --undo > "$W/undo.log" 2>&1 || { cat "$W/undo.log"; fail "--undo"; }
cmp -s "$C" "$W/config.before" || fail "--undo did not put the original config.plist back"
[ ! -e "$E/EFI/OC/Kexts/Navi48Bringup27.kext" ] && [ ! -e "$C.rdna4-27-orig" ] || fail "--undo left files"
echo "ok: --undo"
bash "$W/repo/install/efi-27.sh" "$W/nowhere" > /dev/null 2>&1 && fail "ran without a config.plist"; echo "ok: refuses a folder without EFI/OC/config.plist"
echo "efi-27 tests: ok"
