#!/usr/bin/env bash
# For an ephemeral KVM-enabled GitHub-hosted Linux runner.
set -euo pipefail
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
sdkmanager "emulator" "platform-tools" "system-images;android-34;default;x86_64"
# Modern avdmanager and emulator can choose different default AVD roots.
export ANDROID_AVD_HOME="$RUNNER_TEMP/chochodile-avds"
mkdir -p "$ANDROID_AVD_HOME"
device="$ANDROID_AVD_HOME/jump.avd"
echo no | avdmanager create avd --force --name jump --package "system-images;android-34;default;x86_64" --device pixel_4 --path "$device"
printf 'avd.ini.encoding=UTF-8\npath=%s\ntarget=android-34\n' "$device" > "$ANDROID_AVD_HOME/jump.ini"
avd="$device/config.ini"
test -s "$avd"
emulator -list-avds | grep -Fx jump
sed -i -E '/^(hw.lcd.(width|height|density)|skin.(name|path)|hw.ramSize|hw.cpu.ncore)[[:space:]]*=/d' "$avd"
cat >> "$avd" <<'OPTIONS'
hw.lcd.width=540
hw.lcd.height=960
hw.lcd.density=240
hw.ramSize=2048
hw.cpu.ncore=2
skin.name=540x960
skin.path=540x960
OPTIONS
if [[ ! -w /dev/kvm ]]; then
    sudo chown "$USER" /dev/kvm
fi
emulator -accel-check
adb start-server
log="$RUNNER_TEMP/emulator.log"
emulator @jump -accel on -no-window -no-snapshot -no-boot-anim -no-audio -no-metrics \
  -camera-back none -camera-front none -gpu swangle > "$log" 2>&1 &
emu=$!
cleanup() {
    tail -60 "$log"
    timeout 10 adb emu kill || true
}
trap cleanup EXIT
for i in {1..90}; do
    if ! kill -0 "$emu" 2>/dev/null; then
        echo "Arrêt prématuré de l’émulateur."
        exit 1
    fi
    if [[ "$(timeout 5 adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" == 1 ]]; then
        # Do not reconfigure a matching display. A delayed density change
        # can destroy the app's first surface while Godot is starting.
        if ! adb shell wm size | grep -q '540x960'; then
            adb shell wm size 540x960
        fi
        if ! adb shell wm density | grep -q 'density: 240'; then
            adb shell wm density 240
        fi
        adb shell settings put secure immersive_mode_confirmations confirmed
        timeout 90 adb shell am wait-for-broadcast-idle
        adb shell wm size
        adb shell wm density
        sleep 10
        TEST_SENSORS=1 timeout 235 tools/smoke.sh "build/$APK"
        exit 0
    fi
    if (( i % 10 == 0 )); then
        adb devices
        tail -4 "$log"
    fi
    sleep 3
done
echo "Démarrage d’Android trop long."
exit 1
