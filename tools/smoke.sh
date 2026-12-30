#!/usr/bin/env bash
# Target a dedicated 540 x 960 test device only.
set -euo pipefail
apk="${1:?Indiquer le chemin de l’APK}"
package=com.francoisbasset.chochodilejump
mkdir -p build
adb wait-for-device
until [[ "$(adb shell getprop sys.boot_completed | tr -d '\r')" == 1 ]]; do sleep 3; done
adb shell input keyevent KEYCODE_WAKEUP
adb shell wm dismiss-keyguard
adb install -r "$apk"
# Wait until the launcher has processed the package and configuration changes.
if [[ "$(adb shell getprop ro.build.version.sdk | tr -d '\r')" -ge 34 ]]; then
    timeout 60 adb shell am wait-for-broadcast-idle
fi
adb shell am start -W -n "$package/com.godot.game.GodotAppLauncher"
sleep 14
check_game() {
    local screen="$1" pid
    adb exec-out screencap -p > "build/android-$screen.png"
    adb logcat -d -t 3000 | grep -Ei 'Godot|chochodilejump|FATAL EXCEPTION|Fatal signal|AndroidRuntime|EGL_emulation' > build/android.log || true
    tail -25 build/android.log
    adb shell dumpsys window | grep -E 'mCurrentFocus|mFocusedApp' || true
    pid="$(adb shell pidof "$package" | tr -d '\r' || true)"
    if [[ -z "$pid" ]]; then
        echo "Processus du jeu introuvable pendant l’écran $screen."
        exit 1
    fi
    echo "Processus $pid, écran $screen."
    adb logcat -d --pid="$pid" > build/android-game.log
    if grep -E 'SCRIPT ERROR:|FATAL EXCEPTION|Fatal signal|Program linking failed' build/android-game.log; then exit 1; fi
    # Check rendered pixels instead of relying on dumpsys's version-specific text.
    adb exec-out screencap | python3 tools/check_screen.py "$screen"
}
check_game menu
if [[ "${TEST_SENSORS:-0}" == 1 ]]; then
    # Android reports proper acceleration, opposite to the direction of
    # gravity. Godot negates it once in InputEventRunnable.
    adb shell input tap 331 838
    sleep 3
    check_game options
    adb emu sensor set acceleration -4.5:8.7:0
    sleep 3
    check_game droite
    adb emu sensor set acceleration 4.5:8.7:0
    sleep 3
    check_game gauche
    adb shell input tap 417 269
    sleep 3
    check_game inverse
    adb shell input tap 417 269
    adb emu sensor set acceleration 1.6:9.7:0
    sleep 2
    adb shell input tap 362 414
    sleep 3
    check_game neutre
    # Restore a neutral phone for the gameplay check.
    adb emu sensor set acceleration 0:9.81:0
    sleep 1
    adb shell input tap 362 414
    sleep 3
    adb shell input keyevent KEYCODE_BACK
    sleep 2
fi
adb shell input tap 270 713
sleep 3
check_game jeu
# The bottom of the screen is now entirely available for steering.
adb shell input swipe 380 896 380 896 290
sleep 2
check_game tactile
adb shell input keyevent KEYCODE_BACK
sleep 2
check_game pause
# Start another run, go left into open sky, then retry with a single
# tap outside the main button. Old held directions must not survive.
adb shell input tap 270 682
sleep 2
adb shell input tap 270 713
sleep 3
adb shell input swipe 155 896 155 896 470
sleep 4
check_game defaite
adb shell input tap 173 814
sleep 3
check_game reprise
