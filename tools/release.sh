#!/usr/bin/env bash
# The publish job downloads the exact artifact that passed the emulator job.
set -euo pipefail
: "${APK:?}" "${GITHUB_REF_NAME:?}" "${GH_REPO:?}"
sha256sum -c "$APK.sha256"
tag="$GITHUB_REF_NAME"
title="Chochodile Jump 🔥 — $tag"
notes="$(mktemp)"
trap 'rm -f "$notes"' EXIT
printf '[**Télécharger Chochodile Jump pour Android**](https://github.com/%s/releases/download/%s/%s)\n\n' "$GH_REPO" "$tag" "$APK" > "$notes"
if [[ "$tag" == v1.1.0 ]]; then
    title="$title — 3D Update"
    cat >> "$notes" <<'NOTE'
> **Si tu as installé la v1.0.0 de GitHub**, désinstalle-la avant d’installer cette version. La clé de signature a changé. La désinstallation efface les records et réglages locaux.

NOTE
fi
if [[ "$APK" == *-test.apk ]]; then
    printf 'Cette APK optimisée porte une **signature de test** temporaire. Tout changement de clé exige une réinstallation.\n\n' >> "$notes"
fi
if [[ -f "docs/releases/$tag.md" ]]; then
    cat "docs/releases/$tag.md" >> "$notes"
else
    printf 'Jeu Android en français, hors ligne. Android 7.0 ou supérieur.\n' >> "$notes"
fi
gh release create "$tag" "$APK" "$APK.sha256" docs/{menu,prairie,zone1,zone2,zone3,zone4,zone5,options}.png \
    --verify-tag --title "$title" --notes-file "$notes"
