# Chochodile Jump v1.3.0 · Mesures de difficulté

**Question testée** — Peut-on rendre les réceptions plus exigeantes dès les premiers mètres tout en gardant un parcours franchissable avec les commandes du jeu ?

Les essais distinguent la géométrie des parcours, la réussite d’un pilote précis et les erreurs d’un pilote volontairement imprécis. Tous utilisent le code du jeu sous Godot 4.7.2, à 60 pas physiques par seconde. Les distances sont exprimées en pixels logiques sur une largeur de 540 pixels.

## 1. Évolution du parcours

[Les dix tranches en CSV](parcours-v1.3.0.csv) · [Programme de mesure](../tests/terrain.gd)

Sur 100 cartes, le générateur a produit 283 969 étages entre 0 et 100 000 m. Tous les contrôles géométriques ont réussi. Les tranches servent à comparer les résultats. Le générateur utilise une fonction continue de l’altitude, y compris au-delà du dernier décor.

| Altitude en m | Largeur moyenne | Écart latéral | Hauteur du saut à franchir | Appuis par 1 000 px | Surfaces techniques |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0 à 150 | 134,7 | 119,3 | 124,2 | 8,72 | 20,5 % |
| 150 à 500 | 114,0 | 125,4 | 136,9 | 7,60 | 38,9 % |
| 500 à 1 000 | 98,7 | 129,7 | 146,8 | 6,96 | 43,9 % |
| 1 000 à 1 500 | 89,5 | 132,8 | 152,8 | 6,61 | 50,7 % |
| 1 500 à 3 000 | 80,8 | 135,8 | 158,5 | 6,33 | 59,6 % |
| 3 000 à 5 000 | 72,9 | 139,4 | 163,9 | 6,10 | 65,8 % |
| 5 000 à 10 000 | 66,0 | 142,5 | 168,7 | 5,93 | 73,6 % |
| 10 000 à 20 000 | 59,7 | 146,1 | 173,0 | 5,78 | 79,9 % |
| 20 000 à 50 000 | 54,2 | 149,4 | 176,9 | 5,65 | 85,3 % |
| 50 000 à 100 000 | 50,9 | 151,3 | 179,3 | 5,58 | 88,9 % |

L’écart latéral est la distance la plus courte entre les centres au repos, en tenant compte du passage d’un bord à l’autre. Les moyennes donnent un poids égal à chaque étage. La densité dénombre aussi les éventuelles plateformes supplémentaires. Les surfaces techniques regroupent radeaux, roches fissurées, glace et nuages. Les moyennes évoluent dans le sens attendu à chacune des dix tranches. Chaque saut individuel garde une part de hasard.

Un saut monte à environ 213 pixels. Une plateforme voisine reste sous ce sommet et deux écarts cumulés le dépassent. Le temps de vol moyen avant la prochaine réception passe de 795 à 675 ms. Le générateur limite la distance horizontale selon le temps disponible, la largeur de la cible, la course totale des radeaux et la glisse. Il réserve de la place pour freiner avant une arrivée sur glace.

## 2. Parcours par commandes réelles du jeu

[Simulation](../tests/simulation.gd) · [Contrôle des réceptions](../tests/paths.gd) · [Pilote](../tests/pilot.gd)

Le pilote vise la prochaine plateforme visible, attend neuf pas physiques après chaque départ, puis corrige sa direction en fonction de sa vitesse et de la position de la cible. Il ignore les phases des radeaux et les positions futures. Les commandes tactiles utilisent les trois états gauche, neutre et droite. L’autre essai passe par le filtre du jeu avec des valeurs d’accéléromètre synthétiques. En présence de deux cibles, les deux modes choisissent des côtés différents.

Les 100 graines de 1 à 100 sont jouées avec chaque commande, sur des hauteurs d’écran de 960 et 1 200 pixels. L’essai échoue si le pilote manque sa cible, chute ou ne progresse plus.

**Les 200 ascensions ont atteint 100 000 m sans manquer leur cible.** La simulation a traité 23 593 342 pas, 568 348 rebonds et 120 364 traversées de bord. La plus petite marge mesurée à la réception était de 8,76 pixels. Le jeu a alloué au plus 17 plateformes par partie dans ces essais.

Ce test vérifie les parcours échantillonnés. Il ne garantit pas la réussite après une mauvaise réception ou pour toutes les suites de nombres aléatoires.

## 3. Sensibilité aux erreurs de visée

[Les 5 000 essais en CSV](precision-v1.3.0.csv) · [Programme de mesure](../tests/benchmark.gd)

Chaque série commence sur une vraie plateforme proche de l’altitude choisie. Les mêmes 500 graines sont reprises à chaque altitude, même après une chute plus bas. Les commandes alternent entre inclinaison et tactile. La réaction prend de 7 à 14 pas physiques. L’erreur de visée suit une loi normale d’écart-type 27 pixels, bornée à ±90 pixels. Un essai s’arrête après huit sauts ou dès la chute.

| Départ en m | Sauts | Sauts manqués | Chutes pour 100 sauts | Marge médiane en px |
| --- | ---: | ---: | ---: | ---: |
| 0 | 3 999 | 0,20 % | 0,03 | 64,3 |
| 150 | 3 967 | 0,58 % | 0,25 | 57,8 |
| 500 | 3 959 | 0,96 % | 0,33 | 50,5 |
| 1 000 | 3 874 | 1,70 % | 0,93 | 45,7 |
| 1 500 | 3 810 | 1,99 % | 1,26 | 42,9 |
| 3 000 | 3 628 | 3,31 % | 2,62 | 39,0 |
| 5 000 | 3 537 | 4,58 % | 3,68 | 36,4 |
| 10 000 | 3 226 | 6,29 % | 5,92 | 33,0 |
| 20 000 | 2 939 | 9,32 % | 9,25 | 30,2 |
| 50 000 | 2 682 | 11,89 % | 11,82 | 27,5 |

Un saut est manqué si la partie se termine ou si Chochodile se rattrape à la même hauteur ou plus bas. La marge mesure le déplacement horizontal supplémentaire qui aurait fait rater une réception réussie, en tenant compte de la largeur des pieds. Ces taux sont propres au pilote simulé. Ils permettent de suivre la difficulté à précision égale.

## 4. Commandes, rendu et APK

- 68 vérifications d’interface, dont la priorité au tactile en bas de l’écran, la pause, le retour Android et la relance au premier nouvel appui. Relâcher un doigt déjà posé ne relance rien.
- 248 vérifications du sens, de la zone neutre, du lissage, du calibrage et des préférences d’inclinaison.
- 420 vérifications de rendu avec OpenGL logiciel sur six décors, trois niveaux de qualité, les transitions et différents formats d’écran. Le test compare la projection des maillages avec la position physique des plateformes.
- La démonstration parcourt les cinq surfaces sur la graine 402. Les sections entre les extraits continuent à 60 pas par seconde en simulation. La fin montre une chute et une nouvelle partie.
- Le [workflow Android](https://github.com/FrancoisBasset/ChochodileJump/actions/workflows/android.yml) vérifie la signature, le manifeste, l’alignement, l’absence des anciennes ressources de tir et de bonus et la somme SHA-256. L’émulateur Android 14 contrôle les écrans, la direction du capteur virtuel, le calibrage, le déplacement tactile, la pause, une chute et la reprise.
- Aucun téléphone physique n’a été utilisé. Le confort des commandes et la fluidité sur un appareil réel restent à évaluer.

## Reproduire les essais

Depuis la racine du dépôt avec Godot 4.7.2, exécuter les commandes suivantes. Le premier essai long demande plusieurs minutes. La vérification de rendu nécessite un affichage OpenGL.

```bash
godot --headless --import
godot --headless -s tests/simulation.gd -- 100 100000
godot --headless -s tests/terrain.gd
godot --headless -s tests/benchmark.gd -- 500
godot --headless --fixed-fps 30 -s tests/interface.gd
godot --headless --fixed-fps 30 -s tests/tilt.gd
godot --headless --fixed-fps 30 -s tests/replay.gd
godot --disable-vsync --audio-driver Dummy -s tests/rendering.gd
```

Le contrôle standard de GitHub Actions utilise 100 graines et deux commandes jusqu’à 15 000 m. Le contrôle géométrique porte sur 100 000 m. Le test long ci-dessus pousse également le pilote jusqu’à 100 000 m.
