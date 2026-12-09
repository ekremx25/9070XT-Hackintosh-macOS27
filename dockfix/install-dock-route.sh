#!/bin/bash
# Makes the Dock a Golden Gate route (Intel slice = a2x interpreter), keeping Apple's original.
set -u
D=/System/Library/CoreServices/Dock.app/Contents/MacOS/Dock
NEW=$(mktemp /tmp/Dock.routed.XXXXXX) || exit 1; trap "rm -f \"$NEW\"" EXIT
BK=/Library/NullMoth/backups/dock-route-20261204
LOG=$BK/install.log
mkdir -p "$BK" || exit 1
say() { echo "$(date '+%H:%M:%S') $*" | tee -a "$LOG"; }

/usr/bin/file "$D" | grep -q x86_64 && { say "STOP: Dock already has an Intel slice"; exit 1; }
/bin/bash /usr/libexec/a2x/mkroute.sh /usr/libexec/a2x/a2xhost-mac.unsigned "$D" "$NEW" .a2xhost-mac || { say "STOP: mkroute failed"; exit 1; }

# 1. keep the original, named by its hash (an update brings a new Dock and gets its own backup)
ORIG="$BK/Dock.orig-$(shasum -a 256 "$D" | cut -c1-12)"
[ -f "$ORIG" ] || cp -p "$D" "$ORIG" || { say "STOP: backup failed"; exit 1; }
cmp -s "$D" "$ORIG" || { say "STOP: backup does not match the live Dock"; exit 1; }
say "original kept: $ORIG"

# 2. undo script
cat > "$BK/rollback.sh" <<EOF
#!/bin/bash
# Puts Apple's original Dock back. Run as root, then: killall Dock
mount -uw / || exit 1
cp -p "$ORIG" "$D.orig-restore" && chown root:wheel "$D.orig-restore" && chmod 755 "$D.orig-restore" && mv -f "$D.orig-restore" "$D" && echo "original Dock restored"
EOF
chmod 755 "$BK/rollback.sh"

# 3. install
mount -uw / || { say "STOP: could not make the system volume writable"; exit 1; }
cp "$NEW" "$D.a2xnew" && chown root:wheel "$D.a2xnew" && chmod 755 "$D.a2xnew" && mv -f "$D.a2xnew" "$D" \
  || { say "FAILED to place the routed Dock"; rm -f "$D.a2xnew"; exit 1; }
cmp -s "$NEW" "$D" || { say "FAILED: placed file differs, rolling back"; bash "$BK/rollback.sh"; exit 1; }
say "routed Dock installed ($(shasum -a 256 "$D" | cut -c1-16))"
exit 0
