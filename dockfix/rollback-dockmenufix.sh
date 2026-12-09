#!/bin/bash
# Removes DockMenuFix: puts DockHelper's original Info.plist back. Run as root, then: killall Dock
mount -uw / || exit 1
cp -p "/Library/NullMoth/backups/dock-route-20261204/DockHelper-Info.plist.orig" "/System/Library/CoreServices/Dock.app/Contents/XPCServices/DockHelper.xpc/Contents/Info.plist" && echo "DockHelper Info.plist restored"
rm -f "/usr/local/lib/nullmoth-dockfix/DockMenuFix.dylib" && rmdir "/usr/local/lib/nullmoth-dockfix" 2>/dev/null; echo "library removed"
