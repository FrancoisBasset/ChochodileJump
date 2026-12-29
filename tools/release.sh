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
if [[ "$tag" == v1.2.0 ]]; then
    title="$title — À toi de choisir la voie"
    media+=(docs/{bifurcation,tir,aide,collection,defaite,dent,visages-droite,visages-gauche}.png)
    media+=(docs/{comparaison-v1.2.0.csv,tests-v1.2.0.md})
    cat >> "$notes" <<'NOTE'
> **Installation depuis la v1.1.0 de GitHub**
> La clé de signature a changé. Android demande de désinstaller la v1.1.0 avant d’installer la v1.2.0. **La désinstallation efface le record, les statistiques et les réglages locaux.**

NOTE
elif [[ "$tag" == v1.1.0 ]]; then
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
printf '\n### Empreinte SHA-256 de l’APK\n\n`%s`\n' "$(cut -d' ' -f1 "$APK.sha256")" >> "$notes"
gh release create "$tag" "$APK" "$APK.sha256" "${media[@]}" \
    --verify-tag --title "$title" --notes-file "$notes"
