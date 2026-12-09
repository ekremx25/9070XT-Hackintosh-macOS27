#!/bin/bash
# Puts Apple's original Dock back: runs the undo script install-dock-route.sh wrote next to its backup (it knows which
# Dock was saved). Run as root, then: killall Dock
BK=/Library/NullMoth/backups/dock-route-20261204
[ -x "$BK/rollback.sh" ] || { echo "no $BK/rollback.sh: the Dock route was not installed by install-dock-route.sh"; exit 1; }
exec /bin/bash "$BK/rollback.sh"
