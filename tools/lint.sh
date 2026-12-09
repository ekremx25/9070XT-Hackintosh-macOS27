#!/bin/bash
# Static checks of this repository's own files (no Mac, no GPU needed): shell syntax, shellcheck errors, property lists, JSON.
set -uo pipefail
cd "$(dirname "$0")/.."
rc=0
for f in install/*.sh apps27/*.sh tools/*.sh tests/*.sh dockfix/*.sh; do
  sh=bash; head -1 "$f" | grep -q '/bin/sh$' && sh=sh
  $sh -n "$f" || { echo "syntax: $f"; rc=1; }
done
if command -v shellcheck >/dev/null; then shellcheck -S error install/*.sh apps27/*.sh tools/*.sh tests/*.sh dockfix/*.sh || rc=1; else echo "shellcheck not installed: skipped"; fi
python3 - <<'PY' || rc=1
import glob, json, plistlib, sys
bad = 0
for p in glob.glob('services/*.plist') + glob.glob('apps27/*.plist') + ['source/kernel/navi48-bringup/Info-macos27.plist']:
    try: plistlib.load(open(p, 'rb'))
    except Exception as e: print('plist:', p, e); bad = 1
try: json.load(open('install/liberator-ref.json'))
except Exception as e: print('json: install/liberator-ref.json', e); bad = 1
sys.exit(bad)
PY
[ $rc = 0 ] && echo "lint: ok"
exit $rc
