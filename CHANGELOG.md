# Historique

## 1.3.0 · Pure Arcade

- La hauteur devient l’unique objectif. Suppression des objets, des pouvoirs, des tirs, des tremplins, des défis, des combos et des jauges.
- Parcours aléatoires avec progression continue dès les premières plateformes. Largeur et densité décroissantes, écarts verticaux et horizontaux croissants. Chaque saut réserve une marge pour le déplacement et le freinage.
- Les radeaux, les roches fissurées, la glace puis les nuages éphémères apparaissent dès les premières centaines de mètres. Les nuages jouables se distinguent du ciel par une base violette.
- Interface de jeu réduite à la hauteur, au record et à la pause. Les deux côtés de l’écran restent disponibles pour le tactile. Un appui après une chute relance immédiatement la partie.
- Les rebonds sur l’île de départ laissent le score à zéro. Le profil conserve le record et les options si les données sont encore présentes.
- Six décors en 3D, inclinaison par défaut et commandes tactiles. Android `versionCode` 4, paquet `com.francoisbasset.chochodilejump`. La signature de test change par rapport à la v1.2.0 publiée. La désinstallation efface les données locales.
- [Mesures et contrôles](docs/tests-v1.3.0.md) · [Notes de version](docs/releases/v1.3.0.md).

## 1.2.0 · À toi de choisir la voie

- Dent inférieure replacée sur la lèvre en fonction de chaque pose et de la perspective. Icônes Android actualisées.
- Bifurcations dès la cinquième réception, appuis mobiles, braises doubles et raccourcis volcaniques. Les voies se rejoignent sur une île stable.
- Tir à une braise, capsules destructibles et quatre poses de tir. Le tir respecte la direction tactile. Le clavier utilise F.
- Sept paliers de difficulté. La largeur, le rythme et la densité des appuis techniques évoluent jusqu’à l’espace. Les combinaisons changent tous les 1 000 m après 10 000 m.
- Éruption de 171 m et fusée de 75 m de poussée. La réception indiquée tient compte des appuis du dessus et du freinage.
- Défi par partie, séries centrées, six couleurs de traînée et écran de défaite avec progression et prochain objectif.
- Les six paysages 3D, l’inclinaison activée par défaut, le calibrage et le fonctionnement hors ligne sont conservés.
- Android `versionCode` 3, paquet `com.francoisbasset.chochodilejump`. La signature de test change par rapport à la v1.1.0 publiée. La désinstallation nécessaire efface le profil local.
- [Comparaison des deux versions et contrôles](docs/tests-v1.2.0.md) · [Notes de version](docs/releases/v1.2.0.md).

## 1.1.0 · 3D Update

- Inclinaison activée par défaut, sens gauche et droite corrigé, réponse progressive et zone neutre. Ajout du calibrage, de l’inversion manuelle et du réglage de la sensibilité.
- Six paysages en 3D avec changements d’ambiance progressifs. Nouvelles plateformes en relief, ombre du personnage, fragments de roche et effets de vol.
- Seconde dent inférieure sur les poses de Chochodile, refonte des menus, des pictogrammes et de l’icône Android.
- Trois niveaux de qualité et sélection initiale selon l’appareil. Les commandes tactiles restent disponibles.
- Migration du profil si les données locales sont présentes. La v1.0.0 de GitHub utilisait une autre clé de test. La désinstallation nécessaire pour la remplacer efface les données locales.
- Nouveaux contrôles des capteurs et des commandes, vérification des projections en 3D, relecture automatisée d’une partie dépassant les 10 000 m et essais d’inclinaison sur émulateur Android 14.
- Android `versionCode` 2. Le nom de paquet reste `com.francoisbasset.chochodilejump`.

## 1.0.0

Première version Android de Chochodile Jump.

- Ascension infinie dans six zones, de la prairie à l’espace.
- Sept types de plateformes et quatre bonus à attraper en vol.
- Éruption activable après huit braises.
- Commandes tactiles, inclinaison facultative et clavier.
- Records, statistiques, options audio et vibrations sauvegardés hors ligne.
- Compilation et essais Android automatisés, publication de l’APK avec son empreinte SHA-256.
