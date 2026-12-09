# Dock fixes (macOS 27 on an x86 Hackintosh with NullMoth Liberator)

Two fixes for Dock context menus (right-click) under Liberator's a2x interpreter, made on 4 Dec 2026. They are separate from
the RDNA4 driver: install them only if Dock right-click does nothing or the menu opens in the wrong place. "Golden Gate" below
means macOS 27 with Liberator. Both change files on the system volume: keep a bootable macOS 26 to undo them from if needed.

## 1. Dock route: the menu opens at all

launchd records an interpreted Dock with originator `/usr/libexec/a2x` instead of `Dock.app`, so the Dock's own
XPC services (`com.apple.dock.helper`) are never registered and every right-click fails with
`bootstrap look-up: No such process`. Golden Gate's own `mkroute.sh` gives the Dock an Intel slice (the interpreter
signed with the Dock's identity), as Golden Gate already does for NotificationCenter; launchd then sees `Dock.app`.

- Install: `sudo ./install-dock-route.sh`, then `killall Dock`
- Undo: `sudo ./rollback-dock-route.sh` (runs the undo script the install wrote next to its backup), then `killall Dock`
- Check: `launchctl print pid/$(pgrep -x Dock) | grep originator` must say `Dock.app`
- A Liberator update puts Apple's Dock back (seen with Beta 9 and Beta 10): run the install again. Check with
  `file /System/Library/CoreServices/Dock.app/Contents/MacOS/Dock | grep x86_64`.

## 2. DockMenuFix: the menu opens above the icon

DockHelper anchors each menu to a `TransparentWindow` over the clicked tile. Under a2x the tile rect arrives broken,
`(x, 1440, -x, -(x + 47))`, so AppKit drops it and the menu opens in the bottom-left corner. `DockMenuFix.dylib`
(x86_64, loaded into DockHelper only through `DYLD_INSERT_LIBRARIES` in its XPCService `Info.plist`) rebuilds the tile
rect from the surviving x range and re-centres the menu window over it.

- Build first: `./build.sh` (the library is not in the repository; it uses the Command Line Tools of the macOS 26 disk, or
  `CLT=/path/to/CommandLineTools`)
- Install: `sudo ./install-dockmenufix.sh`, then `kill -9 $(pgrep -f DockHelper.xpc)` (it ignores SIGTERM)
- Update the library only: `sudo ./update-lib.sh`, then the same kill
- Undo: `sudo ./rollback-dockmenufix.sh`, then `killall Dock`
- Horizontal nudge (points, read on every menu, no restart): `defaults write nullmoth.dockmenufix XOffset -float 80`
- Logs: `log stream --predicate 'subsystem == "nullmoth.dockmenufix"'`
- `menu-watch.js`: records where DockHelper's windows really are on screen for 90 s
  (`osascript -l JavaScript menu-watch.js`).

Known limit: the nudge was tuned by eye; menus of very different widths may sit a few points apart.

Backups of everything replaced: `/Library/NullMoth/backups/dock-route-20261204/`.
