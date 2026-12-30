# Chochodile Jump · Essais de la v1.2.0

## Ce qui change en jouant

Dans la prairie, le premier choix arrive après cinq réceptions. Sur la partie filmée, la voie large mène à l’île commune au neuvième rebond avec sept braises. Le détour y arrive dès le huitième, avec neuf braises ramassées. La jauge en stocke huit. Le joueur peut en dépenser une pour ouvrir une capsule ou garder la jauge pleine pour l’Éruption.

À 300 m, il faut déjà viser une planche mobile ou choisir la voie large. À 2 000 m, une réception sur glace prolonge le freinage. Vers 6 000 m, les appuis à usage unique s’enchaînent avec les planches. Passé 10 000 m, le rythme et le type d’appui dominant évoluent tous les 1 000 m. Dès 12 000 m, une série peut comporter quatre difficultés avant une récupération.

[Voir la première bifurcation](https://github.com/FrancoisBasset/ChochodileJump/blob/v1.2.0/docs/bifurcation.png) · [Voir le tir](https://github.com/FrancoisBasset/ChochodileJump/blob/v1.2.0/docs/tir.png) · [Comparer la dent](https://github.com/FrancoisBasset/ChochodileJump/blob/v1.2.0/docs/dent.png) · [Données de la comparaison](comparaison-v1.2.0.csv)

## Les deux voies sont-elles praticables ?

**200 ascensions réussies sur 200** avec la physique du jeu à 60 Hz. Pour chaque graine de 0 à 99, un pilote vise la voie large et l’autre les appuis étroits. Chacun prend les décisions à partir des appuis visibles. Les pilotes alternent le tactile simulé et des valeurs brutes d’accéléromètre injectées dans le filtre du jeu. Ils attendent 150 ms après chaque réception avant de corriger la direction. Les objets sont retirés, le tir et l’Éruption restent inutilisés. Les tremplins font partie du terrain.

Le contrôle s’arrête à la première jonction située à 15 000 m ou au-dessus. Il compare, pour chaque graine, les coordonnées de toutes les jonctions atteintes par les deux voies. Les 9 167 jonctions correspondent. Les 200 parcours totalisent 104 972 rebonds et 4 868 830 pas de simulation. Le pilote a traversé les bords 50 fois. Sa plus petite marge de réception a été de 35,26 unités. Le jeu a alloué au plus 29 plateformes à la fois sur les formats testés. Un échec entraîne une nouvelle exécution avec les huit dernières réceptions dans le journal.

### Mesures du générateur

Le tableau couvre les appuis principaux des 100 graines jusqu’à 15 000 m, hors socle de départ, magma et détours. Le bois, la glace, les roches fissurées et les nuages comptent comme appuis techniques. Le repère logique mesure 540 unités de large.

| Altitude en m | Appuis | Largeur moyenne | Part technique | Série technique maximale |
| --- | ---: | ---: | ---: | ---: |
| 0 à 150 | 500 | 143,72 | 0 % | 0 |
| 150 à 500 | 1 400 | 131,84 | 9,93 % | 1 |
| 500 à 1 500 | 3 774 | 118,25 | 19,98 % | 1 |
| 1 500 à 3 000 | 5 530 | 108,30 | 30,02 % | 2 |
| 3 000 à 5 000 | 7 222 | 100,31 | 39,73 % | 2 |
| 5 000 à 10 000 | 17 661 | 92,22 | 50,04 % | 3 |
| 10 000 à 15 000 | 17 332 | 89,51 | 56,53 % | 4 |

### Réglages après les essais

- La poussée seule couvre 171 m pour l’Éruption et 75 m pour la fusée. La trajectoire libre continue ensuite. Il faut trois réceptions avant un autre vol.
- Le premier calcul de sortie de vol manquait l’appui indiqué dans 248 cas sur 1 260, dont 14 échecs mortels. Le calcul actuel tient compte de l’inertie, de la distance horizontale et de la hauteur libre avant l’étage suivant. Les 1 260 cas rejoués ont réussi. **3 240 essais supplémentaires** sur neuf hauteurs, avec 150 ms de réaction, ont tous rejoint l’appui désigné. Le test vise cet appui après la coupure de la poussée et ne collecte aucun autre objet.
- En altitude, la caméra montre davantage du parcours à venir. Les appuis de secours quittent progressivement le bas de l’écran. Dans un essai intermédiaire de 120 départs par tranche, les chutes entre 5 000 et 10 000 m sont passées de 0,51 à 0,80 pour 100 décisions de saut. La gravité et les commandes restent constantes.

## Comparaison à pilotage identique

**Les valeurs de chaque case vont de la v1.1.0 vers la v1.2.0.** Le second pilote vise volontairement avec moins de précision. Ce test estime la sensibilité aux erreurs. Il ne prédit pas le taux de réussite d’une personne.

| Altitude en m | Chutes pour 100 sauts | Marge médiane | Temps en poussée | Choix pour 100 sauts | Dont détours avec gain visible |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0 à 150 | 0 → 0 | 64,80 → 71,35 | 0 → 0 % | 24,69 → 16,67 | 1,91 → 16,67 |
| 150 à 500 | 0 → 0,029 | 61,60 → 63,76 | 7,71 → 0,62 % | 27,24 → 15,35 | 4,46 → 14,63 |
| 500 à 1 500 | 0,234 → 0,117 | 60,86 → 57,20 | 13,42 → 5,35 % | 25,74 → 18,92 | 4,61 → 18,05 |
| 1 500 à 3 000 | 0,237 → 0,223 | 56,98 → 52,15 | 16,23 → 5,68 % | 25,42 → 18,99 | 5,56 → 17,98 |
| 3 000 à 5 000 | 0,445 → 0,458 | 51,71 → 48,25 | 15,27 → 5,89 % | 25,10 → 19,01 | 10,09 → 17,52 |
| 5 000 à 10 000 | 0,594 → 0,706 | 48,02 → 45,00 | 17,99 → 5,75 % | 25,42 → 18,64 | 11,59 → 17,17 |
| 10 000 à 12 000 | 0,754 → 0,757 | 48,16 → 43,80 | 15,03 → 5,53 % | 26,12 → 18,73 | 13,57 → 17,42 |
| 12 000 à 15 000 | 0,755 → 1,036 | 47,76 → 42,67 | 16,50 → 5,52 % | 25,63 → 18,58 | 12,22 → 16,99 |

Les premières réceptions sont plus tolérantes. Les deux appuis possibles sont moins fréquents, mais la voie étroite offre plus souvent un bénéfice visible. Au-dessus de 12 000 m, le temps en poussée passe de 16,50 % à 5,52 %. La marge de réception continue de se réduire après 5 000 m. Les taux de chute autour de 10 000 m restent proches entre les versions.

### Protocole et limites

- Les deux versions exécutent les mêmes fichiers `tests/pilot.gd` et `tests/benchmark.gd`. Le pilote ne lit ni le marqueur `on_route`, ni les identifiants des bifurcations, ni l’avenir des plateformes. Il choisit parmi les appuis visibles qu’il peut atteindre en hauteur. La géométrie des appuis et les commandes du personnage restent accessibles.
- Il y a 300 départs indépendants par tranche et par version, soit 4 800 essais. Les graines vont de 7 463 à 7 762. Le départ se fait sur l’appui herbeux visible le plus proche de la hauteur de référence de la tranche. La hauteur de départ est réinitialisée pour mesurer les zones tardives. Chaque tranche constitue donc un échantillon local.
- Un essai sur trois privilégie l’appui étroit. La moitié des essais utilisent le filtre d’inclinaison, les autres la commande gauche, droite ou relâchée. Le temps de réaction varie entre 7 et 14 pas. Le décalage latéral de visée suit une loi normale d’écart-type 27 unités, bornée à 90 unités de part et d’autre. La jauge est activée dès que possible. Le pilote comparatif n’utilise pas le tir.
- L’essai finit à la sortie de la tranche, à la défaite, après 45 réceptions, après 55 secondes ou après cinq rebonds sans gain notable. Les stagnations sont comptées séparément dans le fichier CSV. Chaque saut engagé compte une fois, même si une fusée s’active en vol. La défaite regroupe la chute et le magma.
- La marge mesure la distance horizontale restante avant de manquer l’appui, en tenant compte du pied et du passage par les bords. Le temps en poussée est la fraction des pas pendant lesquels le moteur propulse le personnage. Le vol balistique qui suit en est exclu.
- Un choix commence à l’entrée d’une série de rangées avec deux appuis visibles sans magma dans la même fenêtre verticale de 40 unités, distants horizontalement d’au moins 135 unités. Le détour est compté comme rémunérateur si l’appui le plus étroit porte un objet, une capsule ou un tremplin. Cette mesure géométrique ne garantit pas que le pilote puisse rejoindre les deux appuis depuis chaque position.

## Affichage, commandes et Android

Le rendu OpenGL a été contrôlé sous Linux avec Mesa llvmpipe. Les 531 vérifications couvrent les six décors, les trois qualités, les transitions, la projection des collisions et plusieurs formats d’écran. Le test d’interface couvre 73 vérifications, dont le tir avec un second doigt, la pause, la sauvegarde, le choix des couleurs et le redémarrage. Le filtre d’inclinaison fait l’objet de 248 vérifications.

Les comparatifs des [neuf poses vers la droite](https://github.com/FrancoisBasset/ChochodileJump/blob/v1.2.0/docs/visages-droite.png) et [vers la gauche](https://github.com/FrancoisBasset/ChochodileJump/blob/v1.2.0/docs/visages-gauche.png) utilisent les deux fonctions de rendu du jeu, avec un agrandissement de la bouche et le personnage à sa taille logique. Les poses de tir ont été adaptées de la planche fournie.

La [première validation sur Android 14](https://github.com/FrancoisBasset/ChochodileJump/actions/runs/52598471479) a confirmé l’installation, le lancement, le sens du capteur virtuel, l’inversion, le calibrage, le déplacement tactile et la pause. Ses captures ont révélé qu’un rebond sur place pouvait déclencher trop tôt le conseil sur le détour. Le déclenchement dépend désormais de la hauteur atteinte. La procédure de publication réexécute les essais sur l’APK jointe. Aucun téléphone physique n’était disponible. Les mesures de simulation et de rendu logiciel ne valident pas la fluidité ni le confort sur un appareil réel.

## Reproduire les essais

Depuis un clone disposant du tag v1.1.0 et de Godot 4.7.2, exécuter les commandes suivantes.

```bash
godot --headless --import
for test in simulation flights interface tilt replay; do
    godot --headless --fixed-fps 30 -s "tests/$test.gd" || exit 1
done
tools/compare.sh
```

Le script de comparaison extrait la version précédente dans un dossier temporaire et crée `build/comparaison.csv`. Les contrôles visuels demandent un affichage OpenGL.

```bash
mkdir -p build
git show v1.1.0:scripts/art.gd > build/art_v11.gd
godot --audio-driver Dummy -s tests/faces.gd
godot --audio-driver Dummy -s tests/rendering.gd
godot --audio-driver Dummy -s tests/captures.gd
```
