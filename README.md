# Chochodile Jump 🔥 · À toi de choisir la voie

Incline ton téléphone pour guider Chochodile de la prairie jusqu’aux étoiles. Emprunte les îles larges ou tente le détour étoilé. Dépense une braise pour ouvrir une capsule ou garde les huit pour une Éruption. Jusqu’où monteras-tu ?

[**Télécharger la dernière version Android**](https://github.com/FrancoisBasset/ChochodileJump/releases/latest) · [Historique](CHANGELOG.md) · [Compilation et tests](https://github.com/FrancoisBasset/ChochodileJump/actions/workflows/android.yml)

<p align="center">
  <img src="docs/menu.png" alt="Accueil de Chochodile Jump" width="30%">
  <img src="docs/bifurcation.png" alt="Deux voies dans la prairie" width="30%">
  <img src="docs/tir.png" alt="Une capsule dans le viseur" width="30%">
</p>

## Installer sur Android

> **Passage de la v1.1.0 de GitHub à la v1.2.0**
>
> Android exige une désinstallation de la v1.1.0, car la clé de signature a changé. **La désinstallation efface ton record, tes statistiques et tes réglages locaux.**

1. Ouvre la [page des versions](https://github.com/FrancoisBasset/ChochodileJump/releases) et télécharge la pièce jointe qui se termine par `.apk`.
2. Ouvre le fichier sur ton téléphone. Si Android le demande, autorise temporairement l’installation depuis le navigateur ou le gestionnaire de fichiers utilisé.
3. Lance **Chochodile Jump** en mode portrait et touche **Jouer**.

Android 7.0 ou plus récent, OpenGL ES 3.0 et processeur ARM 32 bits, ARM 64 bits ou x86-64. Le jeu fonctionne hors ligne, sans compte, publicité ou achat intégré. Il utilise uniquement la permission de vibrer. Les records et les réglages sont enregistrés sur l’appareil.

Un nom de fichier terminé par `-test.apk` indique une **signature de test**. Une nouvelle compilation peut employer une clé différente. Android demandera alors de désinstaller la version précédente, ce qui efface le profil local. La somme SHA-256 accompagne chaque APK. Sur Linux, enregistre les deux fichiers dans le même dossier puis lance `sha256sum -c *.apk.sha256`.

## Jouer

| Action | Téléphone | Ordinateur |
| --- | --- | --- |
| Aller à gauche ou à droite | Incline le téléphone ou maintiens un côté de l’écran | ← et →, Q et D ou A et D |
| Rebondir | Automatique à la descente | Automatique |
| Lancer une boule de feu | Touche **Tir** quand le viseur est doré | F |
| Activer Éruption | Touche la jauge pleine | Espace |
| Faire une pause ou reprendre | Bouton pause ou Retour Android | P ou Échap |
| Commencer ou rejouer | Jouer ou Rejouer | Entrée |

### Régler la direction

L’inclinaison est activée par défaut. Abaisse le bord droit pour partir à droite ou le bord gauche pour partir à gauche. Redresse le téléphone pour freiner. Le toucher a toujours la priorité. Tu peux aussi glisser d’un côté à l’autre sans lever le doigt. Chochodile réapparaît à l’autre bord quand il traverse l’écran.

Dans **Options**, observe le repère turquoise en inclinant le téléphone. Si le personnage dérive, tiens le téléphone dans ta position de jeu, touche **Calibrer** puis reste immobile une demi-seconde. La zone verte marque le centre. La sensibilité se règle de 50 à 150 %. **Inverser gauche et droite** permet d’échanger les deux directions. Si le capteur est absent, joue au toucher.

Le jeu sélectionne une qualité au premier lancement. Essaie **Éco** si l’animation ralentit, **Normal** pour un compromis ou **Élevé** pour les ombres et les contours lissés. Les réglages sont accessibles depuis l’accueil et la pause.

### Choisir une voie

Le premier choix arrive après cinq réceptions. À gauche, trois îles larges. À droite, du bois mobile, deux braises et un tremplin qui saute un étage. Les deux voies se rejoignent sur une île stable. Ensuite, le côté du détour et les appuis changent. Les étoiles dorées indiquent la voie qui rapporte le plus.

- **Tir** dépense une braise pour casser la capsule dans le viseur. Récupère ensuite le bonus libéré. Garde un doigt sur la direction pendant le tir. Sans cible, tu conserves toutes tes braises.
- **Éruption** dépense huit braises et te propulse de 171 m. La fusée donne une poussée de 75 m. À la coupure de la poussée, les flèches turquoise indiquent où te poser. Tu gardes la direction. Le prochain vol est possible après trois réceptions.
- **Précision** rapporte une braise tous les trois atterrissages consécutifs au centre de plateformes distinctes. Les braises récoltées pendant une poussée comptent dans les statistiques. La jauge se recharge après le vol.

### Gagner des couleurs

Chaque partie te propose un défi. Pose-toi au centre de trois appuis différents, termine deux détours ou ramasse dix braises dans la même zone. Termine un défi pour débloquer une traînée, puis choisis ta couleur dans **Stats**. Tu peux conserver six couleurs, dont celle de départ. Le record correspond toujours à l’altitude maximale atteinte.

[Voir les couleurs](docs/collection.png) · [Voir la fin de partie](docs/defaite.png) · [Consulter l’aide](docs/aide.png)

### Plateformes et bonus

- **Herbe et glace** offrent un appui stable. Sur la glace, laisse plus de temps pour freiner.
- **Bois** se déplace latéralement. **Pierre fissurée et nuage** ne servent qu’une fois.
- **Tremplin volcanique** saute un étage. Évite les pointes de **magma** signalées par un point d’exclamation.
- **Flammèche** renforce les sauts pendant cinq secondes. **Aimant** attire les braises proches pendant sept secondes. **Bouclier** absorbe un contact avec le magma.

## Les six zones

| Prairie | Forêt tropicale | Montagnes |
| :---: | :---: | :---: |
| [![Prairie](docs/prairie.png)](docs/prairie.png) | [![Forêt tropicale](docs/zone1.png)](docs/zone1.png) | [![Montagnes](docs/zone2.png)](docs/zone2.png) |
| Départ | 500 m | 1 500 m |
| **Volcan** | **Mer de nuages** | **Espace** |
| [![Volcan](docs/zone3.png)](docs/zone3.png) | [![Mer de nuages](docs/zone4.png)](docs/zone4.png) | [![Espace](docs/zone5.png)](docs/zone5.png) |
| 3 000 m | 5 000 m | 10 000 m |

Ces captures utilisent des positions de test reproductibles rendues par Godot. [Voir les options](docs/options.png) · [Lire les notes de la v1.2.0](docs/releases/v1.2.0.md)

La difficulté commence à évoluer dès 150 m. Après 10 000 m, les combinaisons changent tous les 1 000 m. [Voir les mesures et la comparaison avec la v1.1.0](docs/tests-v1.2.0.md) · [Comparer la dent avant et après correction](docs/dent.png)

## Développement

Le projet utilise Godot 4.7.2 standard et GDScript. Importe `project.godot` et lance la scène principale avec F5. En ligne de commande, depuis la racine du dépôt avec Godot dans le PATH, utilise les commandes suivantes.

```bash
godot --headless --import
godot --headless -s tests/simulation.gd
godot --headless -s tests/flights.gd
godot --headless -s tests/interface.gd
godot --headless -s tests/tilt.gd
godot --headless --fixed-fps 30 -s tests/replay.gd
godot
```

- `resources/rules.gd` regroupe le pas physique, les vitesses, les seuils et les bonus.
- `scripts/route.gd` génère les rangées et réutilise les plateformes sorties de l’écran. Les voies se rejoignent après deux ou trois étages sur une île stable.
- `scripts/run.gd` calcule le mouvement à 60 Hz. Les tests suivent les deux voies sur 100 graines jusqu’à la première jonction à partir de 15 000 m. Un test dédié contrôle 3 240 sorties de vol.
- `scripts/main.gd` gère les entrées, la pause et la navigation. `scripts/tilt.gd` applique la zone neutre, la sensibilité et le lissage. Godot renvoie déjà l’accélération selon les axes de l’écran en portrait.
- `scripts/profile.gd` écrit `user://profil.cfg`. Si le profil de la v1.0 est encore disponible, la migration conserve les scores et active l’inclinaison une fois. Le choix de la désactiver est ensuite respecté. Cette migration concerne les installations qui gardent leurs données, par exemple deux APK signées avec la même clé.
- `scripts/scene/stage.gd` place les modèles 3D dans le plan du jeu grâce à une caméra orthographique. `geometry.gd` mutualise les maillages. `landscape.gd` regroupe le décor par profondeur dans des MultiMesh et `islands.gd` construit les plateformes réutilisées pendant la montée.
- `scripts/art.gd` ajoute la dent dans le repère de chaque pose de la planche. `world.gd` dessine le personnage, les bonus et les effets. `hud.gd` affiche les menus. `scripts/sound.gd` gère la musique et les sons.
- La simulation avance à 60 Hz. Les trois niveaux de détail adaptent la résolution du décor, les maillages, les particules et les ombres. Le personnage et les menus conservent la résolution de l’écran. La fréquence d’affichage dépend de l’appareil.

### Contrôler le rendu

Sur une machine avec affichage et OpenGL, ces commandes contrôlent l’alignement des plateformes, les changements de zone et les formats d’écran. Elles génèrent aussi les captures dans `build/screens/` et un aperçu de la partie de démonstration.

```bash
godot --audio-driver Dummy -s tests/rendering.gd
godot --audio-driver Dummy -s tests/captures.gd
godot --audio-driver Dummy -s tests/poses.gd
godot --disable-vsync --fixed-fps 30 --write-movie build/apercu.avi -s tests/replay.gd
```

La vidéo montre les deux voies de la même bifurcation, puis des extraits de la seconde ascension sur la graine 402. Le pilote utilise les directions, le tir et l’Éruption. La simulation continue entre les extraits. Pour régénérer les quatre images du lanceur Android, lance `godot -s tools/icons.gd` puis réimporte le projet.

## Compiler un APK

1. Installe Godot 4.7.2 et ses modèles d’export, un JDK 21, les Android Platform Tools, la plateforme Android 36 et les Build Tools 36.0.0.
2. Dans **Éditeur → Paramètres de l’éditeur → Export → Android**, indique les chemins du JDK et du SDK. Définis également `JAVA_HOME` et `ANDROID_HOME`.
3. Exécute les tests ci-dessus, puis `tools/apk.sh` sous Linux. Il produit dans `build/` un APK optimisé et son fichier SHA-256 et valide la signature, le manifeste et l’alignement.
4. Pour le test Android, utilise un émulateur dédié de 540 × 960 pixels avec ADB dans le PATH. Exécute `tools/smoke.sh chemin/vers/le.apk`. Les captures et le journal sont dans `build/`. Sur un émulateur Android 14 dédié avec un profil vierge, ajoute `TEST_SENSORS=1` devant la commande pour vérifier les deux directions, l’inversion et le calibrage par injection de valeurs dans l’accéléromètre.

## Publier une version

Le [workflow Android](.github/workflows/android.yml) compile les changements sur `master`, vérifie l’APK sur un émulateur Android 14 et publie les tags `v*`. L’APK testé est celui joint à la release. Seul le travail de publication demande l’écriture sur le dépôt.

Pour une signature de production, conserve la même clé au fil des versions. Enregistre ces trois secrets dans **Settings → Secrets and variables → Actions**.

| Secret | Contenu |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Keystore de production encodé en Base64 sans retour à la ligne |
| `ANDROID_KEY_ALIAS` | Alias de la clé de signature |
| `ANDROID_KEYSTORE_PASSWORD` | Mot de passe commun au keystore et à la clé |

Garde le keystore et sa sauvegarde hors du dépôt. Sans keystore, le workflow produit un APK de test. Pour publier la version suivante, incrémente `version/code` dans `export_presets.cfg`, mets à jour `version/name` dans ce même fichier et `config/version` dans `project.godot`, puis pousse le tag correspondant, par exemple `v1.2.1`.

## Crédits

Projet de fans indépendant de François Basset. Le personnage est une adaptation de la planche fournie par le porteur du projet. Les droits sur Chochodile et les marques associées restent à leurs titulaires. Les décors ont été créés pour ce jeu, et la musique instrumentale et les effets sonores avec Sound. Les modèles 3D sont générés par le jeu et les pictogrammes utilisent des tracés vectoriels.

[Godot](assets/Godot-LICENSE.txt) et [composants tiers](assets/Godot-COPYRIGHT.txt) · [Lilita One](assets/fonts/lilitaone-OFL.txt) · [Nunito](assets/fonts/nunito-OFL.txt).
