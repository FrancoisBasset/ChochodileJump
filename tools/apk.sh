#!/usr/bin/env bash
# Builds one APK. Never persist signing credentials in project files or logs.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ANDROID_HOME:?Définir ANDROID_HOME}"
: "${JAVA_HOME:?Définir JAVA_HOME}"
version="$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
if [[ "${GITHUB_REF_TYPE:-}" == tag && "${GITHUB_REF_NAME}" != "v$version" ]]; then
    echo "La version de project.godot doit correspondre au tag." >&2
    exit 1
fi
grep -qxF "version/name=\"$version\"" export_presets.cfg
mkdir -p build
touch build/.gdignore
sdk="$ANDROID_HOME/build-tools/36.0.0"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
suffix=""
if [[ -n "${ANDROID_KEYSTORE_BASE64:-}" ]]; then
    : "${ANDROID_KEYSTORE_PASSWORD:?}" "${ANDROID_KEY_ALIAS:?}"
    printf '%s' "$ANDROID_KEYSTORE_BASE64" | base64 --decode > "$work/signing.keystore"
    export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$work/signing.keystore"
    export GODOT_ANDROID_KEYSTORE_RELEASE_USER="$ANDROID_KEY_ALIAS"
    export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$ANDROID_KEYSTORE_PASSWORD"
elif [[ -z "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:-}" ]]; then
    # Export an optimized, non-debuggable binary, signed with a local test key.
    suffix="-test"
    key="${XDG_DATA_HOME:-$HOME/.local/share}/godot/keystores/debug.keystore"
    mkdir -p "$(dirname "$key")"
    if [[ ! -s "$key" ]]; then
        "$JAVA_HOME/bin/keytool" -genkeypair -keystore "$key" -storepass android \
          -alias androiddebugkey -keypass android -keyalg RSA -keysize 2048 \
          -validity 10000 -dname "CN=Android Debug,O=Android,C=US"
    fi
    export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$key"
    export GODOT_ANDROID_KEYSTORE_RELEASE_USER=androiddebugkey
    export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=android
fi
apk="ChochodileJump-v${version}${suffix}.apk"
godot --headless --export-release Android "build/$apk"
cd build
"$sdk/apksigner" verify --verbose --print-certs "$apk"
"$sdk/zipalign" -c -P 16 4 "$apk"
"$sdk/aapt" dump badging "$apk" > "$work/manifest.txt"
grep -F "package: name='com.francoisbasset.chochodilejump'" "$work/manifest.txt"
version_code="$(sed -n 's|^version/code=\([0-9][0-9]*\)$|\1|p' ../export_presets.cfg)"
grep -F "versionCode='$version_code'" "$work/manifest.txt"
grep -F "versionName='$version'" "$work/manifest.txt"
grep -F "native-code:" "$work/manifest.txt" | grep -F 'arm64-v8a' | grep -F 'x86_64'
if grep -E "android.permission.INTERNET|application-debuggable" "$work/manifest.txt"; then
    echo "APK de diffusion invalide" >&2
    exit 1
fi
unzip -Z1 "$apk" > "$work/files.txt"
grep -Fx 'assets/assets/sprites/atlas.png.import' "$work/files.txt"
if grep -E '^assets/(tests|build|docs|tools)/|/(tir[.]png|fire[.]wav|(fire|flame|magnet|rocket|shield)[.]svg)[.-]' "$work/files.txt"; then
    echo "Ressources inattendues dans l’APK" >&2
    exit 1
fi
sha256sum "$apk" > "$apk.sha256"
sha256sum --check "$apk.sha256"
if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
    echo "apk=$apk" >> "$GITHUB_OUTPUT"
fi
