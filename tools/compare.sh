#!/usr/bin/env bash
# Run from a clone containing the v1.1.0 tag, with Godot 4.7.2 on PATH.
# Use a private copy for the baseline, never replace the active worktree.
set -euo pipefail
cd "$(dirname "$0")/.."
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p build "$work/old"
touch build/.gdignore
git archive v1.1.0 | tar -xf - -C "$work/old"
cp tests/{pilot,benchmark}.gd "$work/old/tests/"
for version in old new; do
    project="$PWD"
    if [[ "$version" == old ]]; then project="$work/old"; fi
    godot --headless --path "$project" --import >"$work/import-$version.log" 2>&1
    godot --headless --path "$project" -s tests/benchmark.gd -- "${1:-300}" 2>&1 | tee "$work/$version.log"
    if grep -Eq '^(SCRIPT )?ERROR:' "$work/$version.log"; then exit 1; fi
    [[ "$(grep -cE '^1\.[12]\.0;' "$work/$version.log")" == 8 ]]
done
{
    grep '^version;' "$work/old.log"
    grep '^1\.1\.0;' "$work/old.log"
    grep '^1\.2\.0;' "$work/new.log"
} >build/comparaison.csv
