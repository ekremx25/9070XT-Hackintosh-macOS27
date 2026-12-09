RDNA4 for macOS 27.2 (Golden Gate, build 26B123), package 0.1.4 - RX 9070 / 9070 XT, experimental
=============================================================================================

Needs: macOS 26 with RDNA4 0.1.2 or 0.1.3 installed and working (this installer runs there), macOS 27.2 (26B123) installed with
NullMoth Liberator Beta 8, Beta 9 or Beta 10 (graphics path "apple"), and the OpenCore EFI that boots macOS 27.

Install
1. Boot macOS 26, mount the macOS 27 volume and its Data volume (Disk Utility).
2. Open "RDNA4 macOS 27 Install", check the disk and EFI it found, choose "Install / repair RDNA4", enter your password.
3. Restart and boot macOS 27. After its first boot quit and reopen Safari once.

This package (0.1.4, 9 Dec 2026): the kernel driver 0.1.160 and the Metal driver for macOS 27 are built from the main repo's 0.1.3
source (published in the repository's source/ folder); they work as in 0.1.3. Liberator Beta 10 is supported. The Liberator update
check on macOS 26 now recognises Beta 10 (before, it would have asked "Update?" again after updating). Already installed: open the
installer again and choose "Install / repair RDNA4".

Liberator update: just update Liberator.
- On macOS 26: when a new Liberator is out a window asks "Update?" - one click downloads and installs it with the driver. Preferred
  for Beta 10.
- On macOS 27 with Liberator's own app (Install, restart): at the next boot the RDNA4 helper links the driver in again and restarts the
  Mac once by itself (checked with Beta 8 -> Beta 9; Beta 10's Install also renews the EFI startup files, not tried). If the driver is
  gone afterwards, run "Install / repair RDNA4" on macOS 26.
- After booting macOS 26 wait one minute before restarting into macOS 27.

Do not update macOS 27 itself: the driver knows only build 26B123.
Uninstall: open the installer again and choose Uninstall. Log: /Library/Logs/RDNA4-macOS27.log
More: https://github.com/ekremx25/9070XT-Hackintosh-macOS27
