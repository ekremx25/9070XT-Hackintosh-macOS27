#!/bin/bash
# Lists mounted macOS 27.2 (26B123) systems with their Data volume and the EFI partition on the same disk:
#   <system mount>|<data mount>|<EFI device or ->|<disk name>
for sv in /Volumes/*/System/Library/CoreServices/SystemVersion.plist; do
  [ -f "$sv" ] || continue
  [ "$(plutil -extract ProductBuildVersion raw "$sv" 2>/dev/null)" = 26B123 ] || continue
  sys=${sv%/System/Library/CoreServices/SystemVersion.plist}
  ct=$(diskutil info "$sys" 2>/dev/null | sed -n 's/^ *APFS Container: *//p'); [ -n "$ct" ] || continue
  data=""
  for d in /Volumes/*; do [ "$d" = "$sys" ] && continue; [ -d "$d/private/var" ] && [ -d "$d/Library" ] || continue
    [ "$(diskutil info "$d" 2>/dev/null | sed -n 's/^ *APFS Container: *//p')" = "$ct" ] && { data=$d; break; }; done
  [ -n "$data" ] || continue
  phys=$(diskutil info "$ct" 2>/dev/null | sed -n 's/^ *APFS Physical Store: *//p' | head -1); pd=${phys%s[0-9]*}
  esp=$(diskutil list "/dev/$pd" 2>/dev/null | awk '/EFI/ {print $NF; exit}')
  name=$(diskutil info "/dev/$pd" 2>/dev/null | sed -n 's/^ *Device \/ Media Name: *//p')
  echo "$sys|$data|${esp:--}|$name"
done
