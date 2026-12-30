#!/usr/bin/env bash
# Run with Godot, OpenGL and FFmpeg. Use Xvfb on a headless Linux machine.
set -euo pipefail
cd "$(dirname "$0")/.."
version="$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)"
mkdir -p build
touch build/.gdignore
out="$PWD/build/ChochodileJump-v$version.mp4"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
# Set the window size before Movie Maker initializes. The scene and
# gameplay code are identical to the APK build.
cp -R assets scripts resources shaders scenes tests project.godot "$work/"
cd "$work"
sed -i 's/window_width_override=540/window_width_override=720/;s/window_height_override=960/window_height_override=1280/' project.godot
godot --headless --import >import.log 2>&1
if grep -E '^(SCRIPT )?ERROR:' import.log; then exit 1; fi
godot --disable-vsync --fixed-fps 30 --write-movie "$work/partie.avi" -s tests/replay.gd 2>&1 | tee replay.log
if grep -E '^(SCRIPT )?ERROR:' replay.log; then exit 1; fi
grep -q 'Validation true' replay.log
frames="$(sed -n 's/^Reprise .* \([0-9]*\) images. Validation true$/\1/p' replay.log)"
[[ "$frames" =~ ^[0-9]+$ && "$frames" -gt 900 ]]
duration="$(awk -v n="$frames" 'BEGIN {printf "%.3f",n/30}')"
fade="$(awk -v n="$frames" 'BEGIN {printf "%.3f",n/30-0.60}')"
ffmpeg -v error -y -i partie.avi -t "$duration" \
    -vf "scale=720:1280:in_range=pc:out_range=tv:out_color_matrix=bt709,format=yuv420p,fade=t=in:st=0:d=0.16,fade=t=out:st=$fade:d=0.58" \
    -c:v libx264 -preset fast -crf 18 -pix_fmt yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 \
    -af "afade=t=in:st=0:d=0.15,afade=t=out:st=$fade:d=0.58" -c:a aac -b:a 160k \
    -metadata title="Chochodile Jump — v$version — Pure Arcade" -movflags +faststart "$out"
ffmpeg -v error -xerror -i "$out" -f null -
ffprobe -v error -show_entries stream=codec_name,width,height,avg_frame_rate,nb_frames,duration -of compact "$out"
sha256sum "$out"
