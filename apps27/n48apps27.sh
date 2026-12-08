#!/bin/sh
# n48apps27.sh (macOS 27, launchd com.rdna4.apps27, root, every boot). macOS 27 has no Navi48 apps service and the
# kernel driver cannot read the early list (NVRAM navi48-applist) there, so without this every application is refused by the driver and draws
# on the CPU (empty Activity Monitor table, no Dock menus). Waits for the driver's desktop, then adds names27.txt and every app in
# /Applications to the kernel's allow-list (n48appallow, the macOS 26 tool). Read-only for everything else.
PATH=/usr/bin:/bin:/usr/sbin:/sbin
B=/usr/local/navi48/apps; T=$B/n48appallow; L=/private/var/log/n48apps27.log
exec >>"$L" 2>&1
echo "== $(date) start"
i=0; while [ $i -lt 180 ]; do ioreg -r -c Navi48Bringup -d1 -w0 2>/dev/null | grep -q '"Navi48,NativeBoot" = "active"' && break; i=$((i+1)); sleep 1; done
echo "driver desktop after ${i}s"
ok=0; bad=0
add() { if out=$("$T" add "$1" 2>&1); then ok=$((ok+1)); else bad=$((bad+1)); [ $bad -le 10 ] && echo "add '$1': $out"; fi; }
while IFS= read -r n; do case "$n" in ''|'#'*) continue;; esac; add "$n"; done < "$B/names27.txt"
for a in /Applications/*.app /Applications/*/*.app /Users/*/Applications/*.app; do
  [ -f "$a/Contents/Info.plist" ] || continue
  x=$(plutil -extract CFBundleExecutable raw -o - "$a/Contents/Info.plist" 2>/dev/null) && [ -n "$x" ] && add "$x"
done
echo "added or already there: $ok, refused: $bad"
"$T" list 2>&1 | head -3
echo "== $(date) done"
