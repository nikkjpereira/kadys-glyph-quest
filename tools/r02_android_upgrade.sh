#!/usr/bin/env bash
# Run only on a disposable CI emulator. Both APKs use the same temporary key.
set -euo pipefail
pkg=com.nefariousmedia.kadysglyphquest
save=files/glyph_quest_v2.json
adb install --no-incremental build/r02-prior.apk
adb shell run-as "$pkg" mkdir -p files
adb exec-in run-as "$pkg" tee "$save" < build/upgrade-fixture.json >/dev/null
launch() {
  adb logcat -c
  adb shell monkey -p "$pkg" 1
  sleep 12
  adb shell pidof "$pkg"
  adb exec-out run-as "$pkg" cat "$save" > "build/r02-$1-save.json"
  adb exec-out screencap -p > "build/r02-$1.png"
  adb logcat -d > "build/r02-$1.log"
  if grep -E 'SCRIPT ERROR|FATAL EXCEPTION' "build/r02-$1.log"; then exit 1; fi
  adb shell am force-stop "$pkg"
}
launch before
adb install --no-incremental -r build/runefall-v0.7.5-debug.apk
launch after
python3 - <<'PY'
import json
def read(path):
    with open(path) as f:
        return json.load(f)
seed=read("build/upgrade-fixture.json")
before=read("build/r02-before-save.json")
after=read("build/r02-after-save.json")
for field in ("schema","levels","relics","relic_seen","pending_rewards","achievements","restoration","prefs","current","unlocked"):
    assert seed[field]==before[field]==after[field], field
assert after["schema"]==4 and after["current"]["bonus_rescue_used"]
assert 3 in after["current"]["powers"]
print("PASS: R02 same-key Android upgrade preserves save, relics, effects and quest progress")
PY
