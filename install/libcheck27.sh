#!/bin/bash
# Liberator update check with a one-click update (root, macOS 26). Started by the keeper com.rdna4.keep27, at most every 6 hours.
# When NullMoth publishes a newer Liberator kit than the one on macOS 27, the logged-in user gets ONE question: "Update?" ->
# the kit is downloaded from github.com/nullmoth/liberator, checked against the release's SHA256SUMS, checked to be a kit that
# changes nothing in the OpenCore setup / macOS build (else: "wait for a new RDNA4 package", nothing changed), then installed with
# one-click.sh liberator (Liberator's system package + EFI kexts, then RDNA4 again). No password, no file to pick.
# Off: touch "/Library/Application Support/RDNA4-27/liberator-auto-off". Check now: sudo RDNA4_LIBCHECK_NOW=1 bash libcheck27.sh
set -u
PATH=/usr/bin:/bin:/usr/sbin:/sbin
K="/Library/Application Support/RDNA4-27"; L=/Library/Logs/RDNA4-macOS27.log; H=$(cd "$(dirname "$0")" && pwd)
[ -f "$K/state" ] && [ ! -e "$K/liberator-auto-off" ] || exit 0
exec 8>"$K/.liblock"; /usr/bin/lockf -t 0 8 2>/dev/null || exit 0
. "$K/state"
log() { echo "$(date '+%F %T') liberator-check: $*" >> "$L"; }
mp() { [ -n "$1" ] && diskutil info "$1" 2>/dev/null | sed -n 's/^ *Mount Point: *//p'; }
SYS=$(mp "${SYS_UUID:-}"); DATA=$(mp "${DATA_UUID:-}")
[ -n "$SYS" ] && [ -n "$DATA" ] || exit 0
[ "$(plutil -extract ProductBuildVersion raw "$SYS/System/Library/CoreServices/SystemVersion.plist" 2>/dev/null)" = 26B123 ] || exit 0
u=$(stat -f %u /dev/console); [ "$u" -gt 0 ] 2>/dev/null || exit 0          # nobody logged in: ask later
ST="$K/.libcheck"
if [ -z "${RDNA4_LIBCHECK_NOW:-}" ] && [ -e "$ST" ] && [ $(( $(date +%s) - $(stat -f %m "$ST") )) -lt 21600 ]; then exit 0; fi
touch "$ST"

# --- newest Liberator release that carries a kit
J=$(curl -fsSL --max-time 25 -H 'Accept: application/vnd.github+json' 'https://api.github.com/repos/nullmoth/liberator/releases?per_page=10' 2>/dev/null) || exit 0
R=$(printf '%s' "$J" | /usr/bin/python3 -I -c '
import json,sys,re
for r in json.load(sys.stdin):
    if r.get("draft"): continue
    a={x["name"]:x["browser_download_url"] for x in r.get("assets",[])}
    k=[n for n in a if re.fullmatch(r"nullmoth-v3-kit-[0-9A-Za-z.\-]+\.tar\.gz",n)]
    s=a.get("SHA256SUMS.txt") or a.get("SHA256SUMS")
    if k and s: print(r["tag_name"], k[0], a[k[0]], s); break
' 2>/dev/null) || exit 0
[ -n "$R" ] || exit 0
read -r TAG ASSET KURL SURL <<< "$R"
case "$KURL$SURL" in https://github.com/nullmoth/liberator/releases/download/*https://github.com/nullmoth/liberator/releases/download/*) ;; *) exit 0;; esac
NAME=${ASSET%.tar.gz}; NAME=${NAME#nullmoth-}

# --- which Liberator macOS 27 has now
# the interpreter (a2xhost-cat) tells Beta 9 from Beta 10 (same launcher); the launcher line is the fallback for older kits
mc=$(md5 -q "$SYS/usr/libexec/a2x/a2xhost-cat" 2>/dev/null); m=$(md5 -q "$SYS/usr/libexec/a2x/a2xlaunch" 2>/dev/null)
CUR=$(awk -v m="cat:$mc" '$1==m{print $2; exit}' "$H/liberator-known.txt" 2>/dev/null)
[ -n "$CUR" ] || CUR=$(awk -v m="$m" '$1==m{print $2; exit}' "$H/liberator-known.txt" 2>/dev/null); [ -n "$CUR" ] || CUR=${LIBERATOR:-}
[ "$CUR" = "$NAME" ] && exit 0
[ -e "$K/.refused-$NAME" ] && exit 0
if [ -e "$K/.later-$NAME" ] && [ $(( $(date +%s) - $(stat -f %m "$K/.later-$NAME") )) -lt 86400 ]; then exit 0; fi
log "new Liberator $TAG ($NAME), macOS 27 has ${CUR:-unknown}"

# --- the question, in the user's language (Turkish or English)
lang=$(launchctl asuser "$u" sudo -u "#$u" defaults read -g AppleLanguages 2>/dev/null | sed -n '2p')
ask() { launchctl asuser "$u" sudo -u "#$u" /usr/bin/osascript - "$@" <<'OSA' 2>/dev/null
on run argv
	set t to item 1 of argv
	if (count of argv) > 2 then
		set r to display dialog t buttons {item 2 of argv, item 3 of argv} default button 2 with title "RDNA4 macOS 27" giving up after 3600
		return button returned of r
	else
		display dialog t buttons {item 2 of argv} default button 1 with title "RDNA4 macOS 27" giving up after 86400
		return ""
	end if
end run
OSA
}
case "$lang" in *tr*) TR=1;; *) TR=0;; esac
if [ $TR = 1 ]; then
  Q="Liberator'ın yeni sürümü çıktı: $TAG (macOS 27'de: ${CUR:-bilinmiyor}).

Güncelle'ye basınca indirilir, macOS 27'ye kurulur ve RDNA4 sürücüsü yeniden yerine konur (birkaç dakika). Sonra macOS 27'yi açın."; B1="Sonra"; B2="Güncelle"
else
  Q="A new Liberator is out: $TAG (macOS 27 has: ${CUR:-unknown}).

Update downloads it, installs it on macOS 27 and puts the RDNA4 driver back (a few minutes). Then boot macOS 27."; B1="Later"; B2="Update"
fi
a=$(ask "$Q" "$B1" "$B2")
[ "$a" = "$B2" ] || { touch "$K/.later-$NAME"; log "user: later"; exit 0; }
note() { launchctl asuser "$u" osascript -e "display notification \"$1\" with title \"RDNA4 macOS 27\"" >/dev/null 2>&1; }
fail() { log "FAILED: $1"; if [ $TR = 1 ]; then ask "Liberator güncellemesi yapılamadı: $1

macOS 27 değişmedi. Kayıt: $L" "Tamam"; else ask "The Liberator update did not finish: $1

Log: $L" "OK"; fi; exit 1; }
[ $TR = 1 ] && note "Liberator $TAG indiriliyor ve kuruluyor..." || note "Downloading and installing Liberator $TAG..."

# --- download + checksum
DL="$K/dl"; mkdir -p "$DL"; chmod 700 "$DL"
curl -fsSL --max-time 3600 -o "$DL/$ASSET.part" "$KURL" || fail "download"
curl -fsSL --max-time 60 -o "$DL/SHA256SUMS" "$SURL" || fail "download (SHA256SUMS)"
want=$(awk -v n="$ASSET" '$2==n || $2=="*"n {print $1}' "$DL/SHA256SUMS" | head -1)
[ -n "$want" ] && [ "$(shasum -a 256 "$DL/$ASSET.part" | awk '{print $1}')" = "$want" ] || { rm -f "$DL/$ASSET.part"; fail "checksum"; }
mv -f "$DL/$ASSET.part" "$DL/$ASSET"

# --- only a kit that leaves the OpenCore setup and macOS build as the RDNA4 package expects
tar -xzOf "$DL/$ASSET" v3-kit/v3-kit.json > "$DL/v3-kit.json" 2>/dev/null || fail "the kit has no v3-kit.json"
if ! /usr/bin/python3 -I - "$DL/v3-kit.json" "$H/liberator-ref.json" <<'PY'
import json,sys
SKIP={'may_27','try_27','driver','driver_test','gfx_27','gpu_ids','graphics','driver_apple'}
n=json.load(open(sys.argv[1])); r=json.load(open(sys.argv[2]))
sys.exit(0 if {k:v for k,v in n.items() if k not in SKIP}==r else 1)
PY
then
  touch "$K/.refused-$NAME"; rm -f "$DL/$ASSET"; log "kit $NAME changes the OpenCore setup or macOS build: not installed"
  if [ $TR = 1 ]; then ask "Liberator $TAG, OpenCore ayarlarını veya macOS 27 sürümünü değiştiriyor: bu RDNA4 paketiyle kurulamaz. Hiçbir şey değişmedi.

RDNA4'ün yeni paketini bekleyin (github.com/ekremx25/9070XT-Hackintosh-macOS27). Liberator'ın kendi güncellemesini şimdilik kurmayın." "Tamam"
  else ask "Liberator $TAG changes the OpenCore setup or the macOS 27 build: it cannot be installed with this RDNA4 package. Nothing changed.

Wait for a new RDNA4 package (github.com/ekremx25/9070XT-Hackintosh-macOS27) and do not run Liberator's own update meanwhile." "OK"; fi
  exit 0
fi

# --- install
ESPDEV=$(diskutil info "${ESP_UUID:-none}" 2>/dev/null | sed -n 's/^ *Device Identifier: *//p'); [ -n "$ESPDEV" ] || fail "the EFI partition that boots macOS 27 was not found"
if /bin/bash "$H/one-click.sh" liberator "$SYS" "$DATA" "/dev/$ESPDEV" "$DL/$ASSET"; then
  rm -f "$DL/$ASSET"; log "Liberator $NAME installed"
  if [ $TR = 1 ]; then ask "Liberator $TAG ve RDNA4 macOS 27'ye kuruldu. Yeniden başlatıp macOS 27'yi açabilirsiniz." "Tamam"
  else ask "Liberator $TAG and RDNA4 are installed on macOS 27. Restart and boot macOS 27 when you like." "OK"; fi
else
  fail "installer error"
fi
