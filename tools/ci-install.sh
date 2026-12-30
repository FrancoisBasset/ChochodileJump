#!/usr/bin/env bash
# Run only on a fresh Linux x86_64 CI runner with Java and the Android SDK.
set -euo pipefail
version=4.7.2
url="https://github.com/godotengine/godot-builds/releases/download/$version-stable"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"
curl -fsSL --retry 3 "$url/Godot_v${version}-stable_linux.x86_64.zip" -o godot.zip
echo 'cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4  godot.zip' | sha256sum --check
mkdir -p "$HOME/.local/bin" "$HOME/.config/godot" "$HOME/.local/share/godot/export_templates/$version.stable"
unzip -q godot.zip
install -m 755 "Godot_v${version}-stable_linux.x86_64" "$HOME/.local/bin/godot"
echo "$HOME/.local/bin" >> "$GITHUB_PATH"
if [[ "${1:-}" == --editor-only ]]; then exit 0; fi
curl -fsSL --retry 3 "$url/Godot_v${version}-stable_export_templates.tpz" -o templates.tpz
echo 'f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011  templates.tpz' | sha256sum --check
unzip -qj templates.tpz 'templates/android*apk' -d "$HOME/.local/share/godot/export_templates/$version.stable"
"$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" "platform-tools" "build-tools;36.0.0" "platforms;android-36"
cat > "$HOME/.config/godot/editor_settings-4.7.tres" <<SETTINGS
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/java_sdk_path = "$JAVA_HOME"
export/android/android_sdk_path = "$ANDROID_HOME"
SETTINGS
"$HOME/.local/bin/godot" --version
