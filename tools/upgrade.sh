set -euo pipefail
pkg=com.nefariousmedia.runefall.preview
save=files/glyph_quest_v2.json
adb shell wm size 1080x2160
adb install --no-incremental previous.apk
adb shell run-as "$pkg" mkdir -p files
adb exec-in run-as "$pkg" tee "$save" < fixture.json > /dev/null
launch() {
  adb shell monkey -p "$pkg" 1
  sleep 12
  adb shell pidof "$pkg"
  adb shell input tap 540 1074
  sleep 3
  adb shell input keyevent 4
  sleep 2
  adb shell pidof "$pkg"
  adb exec-out run-as "$pkg" cat "$save" > "$1.json"
  adb exec-out screencap -p > "$1.png"
  adb shell am force-stop "$pkg"
}
launch before
adb install --no-incremental -r preview.apk
adb shell dumpsys package "$pkg" | grep -F 'versionName=0.8.0-rescue.2'
launch after
python3 - <<'PY'
import json
seed, before, after = [json.load(open(name+'.json')) for name in ('fixture','before','after')]
for field in ('levels','relics','prefs','current','unlocked'):
    assert seed[field] == before[field] == after[field], field
assert after['current']['bonus_rescue_used']
assert 3 in after['current']['powers']
print('Verified saved progress across APK update')
PY
# Probe the optional ad separately on a second, unsolvable quest position.
python3 - <<'PY'
import json
data=json.load(open('fixture.json'))
data['current'].update(board=[(i//8+i%8)%6 if i%8<3 else -1 for i in range(64)],
    start_gems=60, locks=[0]*64, powers=[0]*64, seal_types=[0]*64, bonus_rescue_used=False)
json.dump(data, open('deadlock.json','w'))
PY
adb exec-in run-as "$pkg" tee "$save" < deadlock.json > /dev/null
adb logcat -c
adb shell monkey -p "$pkg" 1
sleep 12
adb shell input tap 540 1074
sleep 3
adb exec-out screencap -p > rescue.png
adb shell input tap 540 1185
sleep 15
adb shell pidof "$pkg"
adb exec-out screencap -p > ad.png
adb logcat -d > device.log
grep -Ei 'Ads +:|Godot.*error|SCRIPT ERROR|FATAL EXCEPTION' device.log | tail -20 || true
if grep -E 'SCRIPT ERROR|FATAL EXCEPTION|Invalid call.*Rescue' device.log; then exit 1; fi
