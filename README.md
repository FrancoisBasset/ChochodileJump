# Chochodile Jump · Pure Arcade

Monte le plus haut possible. Chochodile rebondit tout seul. À toi de viser la prochaine plateforme, de freiner au bon moment et de passer d’un bord de l’écran à l’autre.

[**Télécharger l’APK v1.3.0**](https://github.com/FrancoisBasset/ChochodileJump/releases/download/v1.3.0/ChochodileJump-v1.3.0-test.apk) · [Voir la partie de démonstration](https://github.com/FrancoisBasset/ChochodileJump/releases/download/v1.3.0/ChochodileJump-v1.3.0.mp4) · [Notes de version](https://github.com/FrancoisBasset/ChochodileJump/releases/tag/v1.3.0) · [Historique](CHANGELOG.md)

<p align="center">
  <img src="docs/menu.png" alt="Accueil de Chochodile Jump" width="30%">
  <img src="docs/prairie.png" alt="Premiers rebonds dans la prairie" width="30%">
  <img src="docs/zone5.png" alt="Plateformes étroites après douze mille mètres" width="30%">
</p>

## Installer sur Android

> **Si tu as installé la v1.2.0 de GitHub**, Android te demandera de la désinstaller pour accepter la nouvelle signature de test. **La désinstallation efface ton record, tes statistiques et tes réglages locaux.**

1. Télécharge le fichier `ChochodileJump-v1.3.0-test.apk` sur ton téléphone.
2. Ouvre-le. Si Android le demande, autorise temporairement l’installation depuis le navigateur ou le gestionnaire de fichiers utilisé.
3. Lance **Chochodile Jump** en mode portrait et touche **Jouer**.

Android 7.0 ou supérieur, OpenGL ES 3.0 et processeur ARM 32 bits, ARM 64 bits ou x86-64. Le jeu fonctionne en français, hors ligne, sans compte, publicité ou achat intégré. Il utilise uniquement la permission de vibrer. Les records et les réglages sont enregistrés sur l’appareil.

Le suffixe `-test.apk` désigne la clé de signature temporaire. L’APK est optimisée pour la diffusion, avec le débogage désactivé. Pour en vérifier le téléchargement sous Linux, place [le fichier SHA-256](https://github.com/FrancoisBasset/ChochodileJump/releases/download/v1.3.0/ChochodileJump-v1.3.0-test.apk.sha256) à côté de l’APK et lance `sha256sum -c ChochodileJump-v1.3.0-test.apk.sha256`.

## Jouer

| Action | Téléphone | Ordinateur |
| --- | --- | --- |
| Se diriger | Incline l’appareil ou maintiens un côté de l’écran | ← et →, Q et D ou A et D |
| Rebondir | Automatique à la descente | Automatique |
| Faire une pause ou reprendre | Pause en haut à droite ou Retour Android | P ou Échap |
| Rejouer après une chute | Touche l’écran, sauf **Menu principal** | Espace ou Entrée |

L’inclinaison est activée par défaut. Baisse le bord droit pour aller à droite. Le tactile prend le dessus pendant l’appui, même tout en bas de l’écran. Glisse le doigt de l’autre côté pour changer de direction. Tu peux aussi sortir par un bord et réapparaître à l’opposé.

Dans **Options**, tiens le téléphone comme tu le souhaites, touche **Calibrer** puis reste immobile une demi-seconde. Le repère turquoise indique la direction mesurée. Tu peux inverser les côtés, adapter la sensibilité ou jouer uniquement au toucher. Le tactile reste disponible sans accéléromètre.

En partie, le trophée rappelle le record à battre. Le nombre au centre indique ta meilleure hauteur depuis le départ. Rebondir sur l’île de départ laisse le score à zéro. Un nouvel appui après la chute lance immédiatement un autre parcours.

### Cinq surfaces à maîtriser

| Surface | Première apparition | Conseil |
| --- | --- | --- |
| Herbe | Départ | Profite des premières îles pour apprendre à freiner. |
| Radeau | À partir de 85 m | Vise l’endroit où le radeau se trouvera à la réception. |
| Roche fissurée | À partir de 210 m | Repère la suite avant de sauter. La roche se brise et les appuis inférieurs disparaissent. |
| Glace | À partir de 385 m | Ralentis avant le contact. Chochodile conserve davantage son élan après le rebond. |
| Nuage violet | À partir de 660 m | Le nuage se dissipe dès que tu le traverses. Si tu le rates et rebondis plus bas, il se reforme. |

La hauteur seule compte. Les objets, tremplins, tirs, défis, combos et jauges ont été retirés. Les appuis se font plus étroits et plus rares. Les distances augmentent et les changements de direction se combinent avec la glisse, le mouvement et les surfaces fragiles. L’ascension reste infinie après le dernier paysage.

### Six décors en 3D

La prairie laisse place à la forêt tropicale à 500 m, aux montagnes à 1 500 m, au volcan à 3 000 m, à la mer de nuages à 5 000 m et à l’espace à 10 000 m. La difficulté évolue aussi entre les changements de décor.

<p align="center">
  <img src="docs/zone1.png" alt="Forêt tropicale et cascade" width="23%">
  <img src="docs/zone2.png" alt="Montagnes enneigées" width="23%">
  <img src="docs/zone3.png" alt="Volcan" width="23%">
  <img src="docs/zone4.png" alt="Mer de nuages" width="23%">
</p>

[Guide des surfaces](docs/aide.png) · [Options](docs/options.png) · [Fin de partie](docs/defaite.png) · [Mesures de difficulté et tests](docs/tests-v1.3.0.md)

## Développement

Ouvre `project.godot` avec Godot 4.7.2 standard et lance la scène principale avec F5. Pour reproduire les contrôles depuis la racine du dépôt, place Godot dans le PATH.

```bash
godot --headless --import
for test in simulation terrain interface tilt replay; do
    godot --headless --fixed-fps 30 -s "tests/$test.gd" || exit 1
done
godot --headless -s tests/benchmark.gd
```

- `resources/rules.gd` fixe la physique et la courbe de progression continue. `scripts/route.gd` construit un parcours par graine et recycle les plateformes sorties de l’écran.
- `scripts/run.gd` calcule le mouvement à 60 Hz. `tests/simulation.gd` vérifie les surfaces, la sauvegarde et les ascensions dans les deux modes de commande. `tests/terrain.gd` contrôle les distances jusqu’à 100 000 m.
- `scripts/main.gd` gère les entrées, la pause et la navigation. `scripts/tilt.gd` applique la zone neutre, la sensibilité et le lissage.
- `scripts/profile.gd` met à jour `user://profil.cfg`. Si Android conserve le profil, le jeu reprend le record, les statistiques et les réglages, puis retire les anciennes données de récompenses.
- `scripts/scene/stage.gd` utilise une caméra orthographique pour aligner les modèles 3D et les collisions. Le décor comporte trois niveaux de qualité. Le personnage et les menus conservent la résolution de l’écran.
- `scripts/art.gd` dessine la dent inférieure dans le repère de chaque pose. `world.gd` anime Chochodile et les réceptions, `hud.gd` affiche les menus et `sound.gd` gère la musique et les sons.

### Contrôler le rendu

Sur une machine avec affichage et OpenGL, ces commandes contrôlent les décors, les changements de zone et les formats d’écran. Les images sont enregistrées dans `build/screens/`.

```bash
godot --audio-driver Dummy -s tests/rendering.gd
godot --audio-driver Dummy -s tests/captures.gd
godot --audio-driver Dummy -s tests/poses.gd
tools/preview.sh
```

Le dernier script utilise FFmpeg sous Linux et produit la vidéo de démonstration à 720 × 1 280 pixels. La partie sur la graine 402 continue en simulation entre les extraits. Pour régénérer les quatre images du lanceur Android, lance `godot -s tools/icons.gd` puis réimporte le projet.

## Compiler un APK

1. Installe Godot 4.7.2 et ses modèles d’export, un JDK 21, les Android Platform Tools, la plateforme Android 36 et les Build Tools 36.0.0.
2. Dans **Éditeur → Paramètres de l’éditeur → Export → Android**, indique les chemins du JDK et du SDK. Définis également `JAVA_HOME` et `ANDROID_HOME`.
3. Exécute les tests ci-dessus, puis `tools/apk.sh` sous Linux. Il produit dans `build/` un APK optimisé et son fichier SHA-256 et valide la signature, le manifeste et l’alignement.
4. Pour le test Android, utilise un émulateur dédié de 540 × 960 pixels avec ADB dans le PATH. Exécute `tools/smoke.sh chemin/vers/le.apk`. Les captures et le journal sont dans `build/`. Sur un émulateur Android 14 dédié avec un profil vierge, ajoute `TEST_SENSORS=1` devant la commande pour vérifier les deux directions, l’inversion et le calibrage par injection de valeurs dans l’accéléromètre.

## Publier une version

Le [workflow Android](.github/workflows/android.yml) compile les changements sur `master`, vérifie l’APK sur un émulateur Android 14 et publie les tags `v*` après les contrôles de rendu et la création de la vidéo. L’APK testé est celui joint à la release. Seul le travail de publication demande l’écriture sur le dépôt.

Pour une signature de production, conserve la même clé au fil des versions. Enregistre ces trois secrets dans **Settings → Secrets and variables → Actions**.

| Secret | Contenu |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Keystore de production encodé en Base64 sans retour à la ligne |
| `ANDROID_KEY_ALIAS` | Alias de la clé de signature |
| `ANDROID_KEYSTORE_PASSWORD` | Mot de passe commun au keystore et à la clé |

Garde le keystore et sa sauvegarde hors du dépôt. Sans keystore, le workflow produit un APK de test. Pour publier la version suivante, incrémente `version/code` dans `export_presets.cfg`, mets à jour `version/name` dans ce même fichier et `config/version` dans `project.godot`, puis pousse le tag correspondant, par exemple `v1.3.1`.

## Crédits

Projet de fans indépendant de François Basset. Le personnage est une adaptation de la planche fournie par le porteur du projet. Les droits sur Chochodile et les marques associées restent à leurs titulaires. Les décors ont été créés pour ce jeu, et la musique instrumentale et les effets sonores avec Sound. Les modèles 3D sont générés par le jeu et les pictogrammes utilisent des tracés vectoriels.

[Godot](assets/Godot-LICENSE.txt) et [composants tiers](assets/Godot-COPYRIGHT.txt) · [Lilita One](assets/fonts/lilitaone-OFL.txt) · [Nunito](assets/fonts/nunito-OFL.txt).
