#!/usr/bin/env bash
# Target a dedicated 540 x 960 test device only.
set -euo pipefail
apk="${1:?Indiquer le chemin de l’APK}"
package=com.francoisbasset.chochodilejump
adb wait-for-device
until [[ "$(adb shell getprop sys.boot_completed | tr -d '\r')" == 1 ]]; do sleep 3; done
adb shell input keyevent KEYCODE_WAKEUP
adb shell wm dismiss-keyguard
adb install -r "$apk"
adb shell am start -W -n "$package/com.godot.game.GodotAppLauncher"
sleep 8
check_game() {
    local pid
    pid="$(adb shell pidof "$package" | tr -d '\r')"
    [[ -n "$pid" ]]
    adb shell dumpsys activity activities | grep -E "mResumedActivity.*$package|topResumedActivity.*$package"
    adb logcat -d --pid="$pid" > build/android.log
    if grep -E 'SCRIPT ERROR:|FATAL EXCEPTION|Failed to load|Fatal signal' build/android.log; then exit 1; fi
}
check_game
adb exec-out screencap -p > build/android-menu.png
adb shell input tap 270 713
sleep 2
check_game
adb exec-out screencap -p > build/android-jeu.png
adb shell input keyevent KEYCODE_BACK
sleep 1
check_game
adb exec-out screencap -p > build/android-pause.png
