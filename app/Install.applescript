-- RDNA4 macOS 27 Install: one-click installer for the RDNA4 driver on macOS 27.2 (Golden Gate). Runs on macOS 26 with RDNA4 0.1.2 or 0.1.3.
on run
	set inst to (POSIX path of (path to me)) & "Contents/Resources/Installer/install/"
	set found to do shell script "/bin/bash " & quoted form of (inst & "find-27.sh")
	if found is "" then
		display dialog "No macOS 27.2 (build 26B123) disk is mounted." & return & return & "Open Disk Utility, mount the macOS 27 volume (and its Data volume), then open this installer again." buttons {"OK"} default button 1 with title "RDNA4 macOS 27" with icon caution
		return
	end if
	set rows to paragraphs of found
	set labels to {}
	repeat with r in rows
		set AppleScript's text item delimiters to "|"
		set f to text items of r
		set AppleScript's text item delimiters to ""
		set end of labels to (item 1 of f) & "  (disk: " & (item 4 of f) & ", EFI: " & (item 3 of f) & ")"
	end repeat
	if (count of rows) is 1 then
		set pick to item 1 of rows
	else
		set c to choose from list labels with title "RDNA4 macOS 27" with prompt "Which macOS 27?" default items {item 1 of labels}
		if c is false then return
		repeat with i from 1 to count of labels
			if item i of labels is (item 1 of c) then set pick to item i of rows
		end repeat
	end if
	set AppleScript's text item delimiters to "|"
	set f to text items of pick
	set AppleScript's text item delimiters to ""
	set sysV to item 1 of f
	set dataV to item 2 of f
	set esp to item 3 of f
	if esp is "-" then
		display dialog "No EFI partition was found on the macOS 27 disk. Install the EFI part by hand (see README: install/efi-27.sh)." buttons {"OK"} default button 1 with title "RDNA4 macOS 27" with icon caution
		return
	end if
	set msg to "macOS 27: " & sysV & return & "EFI that boots it: " & esp & " (" & (item 4 of f) & ")" & return & return & ¬
		"Install: kernel 0.1.160, RDNA4FB 0.0.60, Navi48Accel 0.0.25, Metal 286 (macOS 27 build), shader + app services, the video plug-in (Safari AV1 / VP9 on the card), and a keeper on this Mac that puts the driver back if a Liberator update replaces it." & return & return & ¬
		"Update Liberator: Liberator's new system package and EFI kexts, then the RDNA4 driver again (instead of Liberator's own Install on macOS 27, which removes the driver)." & return & return & "Everything replaced is backed up. macOS 26 itself is not changed."
	set opts to {"Install / repair RDNA4 on macOS 27", "Update Liberator on macOS 27 (choose its kit .tar.gz)", "Uninstall RDNA4 from macOS 27"}
	set c to choose from list opts with title "RDNA4 macOS 27" with prompt msg default items {item 1 of opts}
	if c is false then return
	set kitArg to ""
	if (item 1 of c) is item 1 of opts then
		set act to "install"
	else if (item 1 of c) is item 2 of opts then
		set act to "liberator"
		set kf to choose file with prompt "Choose Liberator's kit: nullmoth-v3-kit-<version>.tar.gz (from the Liberator release on GitHub, not the app zip)"
		set kp to POSIX path of kf
		if kp does not end with ".tar.gz" then
			display dialog "That is not a nullmoth-v3-kit-<version>.tar.gz file." buttons {"OK"} default button 1 with title "RDNA4 macOS 27" with icon caution
			return
		end if
		set kitArg to " " & quoted form of kp
	else
		set act to "uninstall"
	end if
	try
		do shell script "/bin/bash " & quoted form of (inst & "one-click.sh") & " " & act & " " & quoted form of sysV & " " & quoted form of dataV & " /dev/" & esp & kitArg with administrator privileges
		display dialog "Done (" & act & "). Restart and boot macOS 27 from the boot menu." & return & return & "Log: /Library/Logs/RDNA4-macOS27.log" buttons {"OK"} default button 1 with title "RDNA4 macOS 27"
	on error e
		set t to do shell script "tail -n 12 /Library/Logs/RDNA4-macOS27.log 2>/dev/null; true"
		display dialog "Not finished: " & e & return & return & t buttons {"OK"} default button 1 with title "RDNA4 macOS 27" with icon stop
	end try
end run
