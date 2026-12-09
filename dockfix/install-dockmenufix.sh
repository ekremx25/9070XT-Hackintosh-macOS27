#!/bin/bash
# Installs DockMenuFix: loads a small library into DockHelper that re-anchors Dock menus above the Dock.
set -u
SRC="$(cd "$(dirname "$0")" && pwd)/DockMenuFix.dylib"
LIBDIR=/usr/local/lib/nullmoth-dockfix
LIB=$LIBDIR/DockMenuFix.dylib
PL=/System/Library/CoreServices/Dock.app/Contents/XPCServices/DockHelper.xpc/Contents/Info.plist
BK=/Library/NullMoth/backups/dock-route-20261204
PB=/usr/libexec/PlistBuddy
mkdir -p "$BK" || exit 1
say() { echo "$(date '+%H:%M:%S') $*" | tee -a "$BK/install.log"; }

[ -f "$SRC" ] || { say "STOP: library missing"; exit 1; }

# 1. the library
mkdir -p "$LIBDIR" && cp "$SRC" "$LIB" && chown root:wheel "$LIB" && chmod 755 "$LIB" || { say "STOP: library copy failed"; exit 1; }
say "library placed: $LIB ($(shasum -a 256 "$LIB" | cut -c1-16))"

# 2. keep DockHelper's original Info.plist
[ -f "$BK/DockHelper-Info.plist.orig" ] || cp -p "$PL" "$BK/DockHelper-Info.plist.orig" || { say "STOP: plist backup failed"; exit 1; }
say "original kept: $BK/DockHelper-Info.plist.orig"

# 3. undo script
cat > "$BK/rollback-dockmenufix.sh" <<EOF
#!/bin/bash
# Removes DockMenuFix: puts DockHelper's original Info.plist back. Run as root, then: killall Dock
mount -uw / || exit 1
cp -p "$BK/DockHelper-Info.plist.orig" "$PL" && echo "DockHelper Info.plist restored"
rm -f "$LIB" && rmdir "$LIBDIR" 2>/dev/null; echo "library removed"
EOF
chmod 755 "$BK/rollback-dockmenufix.sh"

# 4. tell launchd to load the library into DockHelper
mount -uw / || { say "STOP: could not make the system volume writable"; exit 1; }
cp -p "$PL" "$PL.a2xnew" || exit 1
$PB -c "Delete :XPCService:EnvironmentVariables" "$PL.a2xnew" >/dev/null 2>&1
$PB -c "Add :XPCService:EnvironmentVariables dict" "$PL.a2xnew" \
 && $PB -c "Add :XPCService:EnvironmentVariables:DYLD_INSERT_LIBRARIES string $LIB" "$PL.a2xnew" \
 && /usr/bin/plutil -lint "$PL.a2xnew" >/dev/null \
 && mv -f "$PL.a2xnew" "$PL" || { say "FAILED to edit DockHelper Info.plist"; rm -f "$PL.a2xnew"; exit 1; }
say "DockHelper Info.plist: DYLD_INSERT_LIBRARIES=$LIB"
exit 0
