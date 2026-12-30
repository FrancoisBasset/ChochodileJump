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
media=(docs/{menu,prairie,zone1,zone2,zone3,zone4,zone5,options}.png)
movie="ChochodileJump-$tag.mp4"
test -s "$movie"
media+=("$movie")
printf '[Voir la partie de démonstration](https://github.com/%s/releases/download/%s/%s) · [Vérifier le SHA-256](https://github.com/%s/releases/download/%s/%s.sha256)\n\n' "$GH_REPO" "$tag" "$movie" "$GH_REPO" "$tag" "$APK" >> "$notes"
if [[ "$tag" == v1.3.0 ]]; then
    title="$title — Pure Arcade"
    media+=(docs/{aide,defaite}.png docs/{parcours-v1.3.0.csv,precision-v1.3.0.csv,tests-v1.3.0.md})
    cat >> "$notes" <<'NOTE'
> **Installation depuis la v1.2.0 de GitHub**
> La clé de signature a changé. Android demande de désinstaller la v1.2.0 avant d’installer la v1.3.0. **La désinstallation efface le record, les statistiques et les réglages locaux.**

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
printf '\n### Empreinte SHA-256 de l’APK\n\n`%s`\n' "$(cut -d' ' -f1 "$APK.sha256")" >> "$notes"
gh release create "$tag" "$APK" "$APK.sha256" "${media[@]}" \
    --verify-tag --title "$title" --notes-file "$notes"
