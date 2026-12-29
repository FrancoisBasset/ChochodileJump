# Chochodile Jump 🔥

Fais rebondir Chochodile de la prairie jusqu’aux étoiles. Ramasse huit braises, déclenche une éruption et essaie de battre ton record d’altitude.

[**Télécharger la dernière version Android**](https://github.com/FrancoisBasset/ChochodileJump/releases/latest) · [Historique](CHANGELOG.md) · [Compilation et tests](https://github.com/FrancoisBasset/ChochodileJump/actions/workflows/android.yml)

<p align="center">
  <img src="docs/menu.png" alt="Accueil de Chochodile Jump" width="30%">
  <img src="docs/prairie.png" alt="Premier bond dans la prairie" width="30%">
  <img src="docs/zone3.png" alt="Ascension volcanique avec le bouclier" width="30%">
</p>

## Installer sur Android

1. Ouvre la [page des versions](https://github.com/FrancoisBasset/ChochodileJump/releases) et télécharge la pièce jointe qui se termine par `.apk`.
2. Ouvre le fichier sur ton téléphone. Si Android le demande, autorise temporairement l’installation depuis le navigateur ou le gestionnaire de fichiers utilisé.
3. Lance **Chochodile Jump** en mode portrait et touche **Jouer**.

Android 7.0 ou plus récent, OpenGL ES 3.0 et processeur ARM 32 bits, ARM 64 bits ou x86-64. Le jeu fonctionne hors ligne, sans compte, publicité ou achat intégré. Il utilise uniquement la permission de vibrer. Les records et les réglages sont enregistrés sur l’appareil.

Un nom de fichier terminé par `-test.apk` indique une **signature de test**. Une nouvelle compilation peut employer une clé différente. Android demandera alors de désinstaller la version précédente, ce qui efface le profil local. La somme SHA-256 accompagne chaque APK. Sur Linux, enregistre les deux fichiers dans le même dossier puis lance `sha256sum -c *.apk.sha256`.

## Jouer

| Action | Téléphone | Ordinateur |
| --- | --- | --- |
| Aller à gauche ou à droite | Maintiens le côté voulu ou glisse le doigt | ← et →, Q et D ou A et D |
| Rebondir | Automatique à la descente | Automatique |
| Activer Éruption | Touche la jauge pleine | Espace |
| Faire une pause ou reprendre | Bouton pause ou Retour Android | P ou Échap |
| Commencer ou rejouer | Jouer ou Rejouer | Entrée |

Active **Options → Inclinaison** pour utiliser l’accéléromètre. Le tactile fonctionne aussi dans ce mode. Traverser un bord de l’écran fait réapparaître Chochodile de l’autre côté. Le menu de pause contient une aide et les réglages audio.

- **Herbe et glace** offrent un appui stable. Sur la glace, laisse plus de temps pour freiner.
- **Bois** se déplace latéralement. **Pierre fissurée et nuage** ne servent qu’une fois.
- **Roche volcanique** propulse très haut. Évite les pointes de **magma**.
- **Flammèche** renforce les sauts pendant 6 secondes. **Propulsion** permet un vol de 1,65 seconde. **Aimant** attire les objets proches pendant 8 secondes. **Bouclier** absorbe un contact avec le magma.
- **Éruption** consomme huit braises et donne 2,35 secondes de vol invincible. Tu peux te diriger pendant le vol. Les braises ramassées pendant une éruption comptent dans les statistiques et la jauge se recharge après le vol.

## Les six zones

| Prairie | Forêt tropicale | Montagnes |
| :---: | :---: | :---: |
| [![Prairie](docs/prairie.png)](docs/prairie.png) | [![Forêt tropicale](docs/zone1.png)](docs/zone1.png) | [![Montagnes](docs/zone2.png)](docs/zone2.png) |
| Départ | 500 m | 1 500 m |
| **Volcan** | **Mer de nuages** | **Espace** |
| [![Volcan](docs/zone3.png)](docs/zone3.png) | [![Mer de nuages](docs/zone4.png)](docs/zone4.png) | [![Espace](docs/zone5.png)](docs/zone5.png) |
| 3 000 m | 5 000 m | 10 000 m |

Les images de cette galerie sont rendues par Godot avec des positions de test reproductibles.

## Développement

Le projet utilise Godot 4.7.2 standard et GDScript. Importe `project.godot` et lance la scène principale avec F5. En ligne de commande, depuis la racine du dépôt avec Godot dans le PATH, utilise les commandes suivantes.

```bash
godot --headless --import
godot --headless -s tests/simulation.gd
godot --headless -s tests/interface.gd
godot
```

- `resources/rules.gd` regroupe le pas physique, les vitesses, les seuils et les bonus.
- `scripts/route.gd` génère les rangées et réutilise les plateformes sorties de l’écran. Chaque rangée possède un appui stable accessible sans bonus.
- `scripts/run.gd` calcule le mouvement à 60 Hz. Les tests simulent cinq parcours de 600 rebonds et contrôlent 100 graines de génération.
- `scripts/main.gd` gère les entrées, la pause et la navigation. `scripts/profile.gd` écrit `user://profil.cfg`.
- `scripts/art.gd`, `world.gd` et `hud.gd` dessinent le monde et l’interface. `scripts/sound.gd` gère les volumes et les effets.
- `godot -s tests/captures.gd` génère les captures dans `build/screens/` sur une machine disposant d’un affichage. `godot --headless -s tools/pixel_art.gd` régénère plateformes, objets et icônes.

## Compiler un APK

1. Installe Godot 4.7.2 et ses modèles d’export, un JDK 21, les Android Platform Tools, la plateforme Android 36 et les Build Tools 36.0.0.
2. Dans **Éditeur → Paramètres de l’éditeur → Export → Android**, indique les chemins du JDK et du SDK. Définis également `JAVA_HOME` et `ANDROID_HOME`.
3. Exécute les tests ci-dessus, puis `tools/apk.sh` sous Linux. Il produit dans `build/` un APK optimisé et son fichier SHA-256 et valide la signature, le manifeste et l’alignement.
4. Pour le test Android, utilise un émulateur dédié de 540 × 960 pixels avec ADB dans le PATH. Exécute `tools/smoke.sh chemin/vers/le.apk`. Les captures et le journal sont dans `build/`.

## Publier une version

Le [workflow Android](.github/workflows/android.yml) compile les changements sur `master`, vérifie l’APK sur un émulateur Android 14 et publie les tags `v*`. L’APK testé est celui joint à la release. Seul le travail de publication demande l’écriture sur le dépôt.

Pour une signature de production, conserve la même clé au fil des versions. Enregistre ces trois secrets dans **Settings → Secrets and variables → Actions**.

| Secret | Contenu |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Keystore de production encodé en Base64 sans retour à la ligne |
| `ANDROID_KEY_ALIAS` | Alias de la clé de signature |
| `ANDROID_KEYSTORE_PASSWORD` | Mot de passe commun au keystore et à la clé |

Garde le keystore et sa sauvegarde hors du dépôt. Sans keystore, le workflow produit un APK de test. Pour publier la version suivante, incrémente `version/code` dans `export_presets.cfg`, mets à jour `version/name` dans ce même fichier et `config/version` dans `project.godot`, puis pousse le tag correspondant, par exemple `v1.0.1`.

## Crédits

Projet de fans indépendant de François Basset. Le personnage est une adaptation de la planche fournie par le porteur du projet. Les droits sur Chochodile et les marques associées restent à leurs titulaires. Les décors ont été créés pour ce jeu, et la musique instrumentale et les effets sonores avec Sound. Les plateformes et objets sont dessinés en pixel art dans `tools/pixel_art.gd`.

[Godot](assets/Godot-LICENSE.txt) et [composants tiers](assets/Godot-COPYRIGHT.txt) · [Lilita One](assets/fonts/lilitaone-OFL.txt) · [Nunito](assets/fonts/nunito-OFL.txt).
