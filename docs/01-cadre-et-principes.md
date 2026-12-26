# 1. Cadre et principes

[← Sommaire](README.md)

## Le jeu
- Un jeu de stratégie en temps réel, vu en isométrique, dans l'esprit d'Age of Empires II.
- On le joue dans le navigateur : chaque fusion sur `main` met en ligne une nouvelle version (GitHub Pages).
- Moteur : Godot 4.3. Écran de référence : 960 × 540, qui s'étire à la taille de la fenêtre.

## Le cadre (décisions du PO)
| Sujet | Décision | Source |
|---|---|---|
| Époque | Le Moyen Âge, du début à la fin. Il n'y a pas de passage d'une époque à l'autre. | #78, #85 |
| Techniques | La recherche débloque des techniques, toujours médiévales, sans anachronisme. | #85 |
| Civilisations | On commence avec les **Bretons** : c'est le jeu actuel. Les **Vikings**, puis le **Japon féodal**, viendront ensuite, toujours au Moyen Âge. | #91 |
| Prénoms | Les Bretons portent uniquement des prénoms bretons. Chaque civilisation aura sa propre liste. | #83, #91 |
| Factions | Trois factions : le **joueur**, les animaux **sauvages** et l'**ennemi**. À terme, des **alliés**, avec les mêmes règles pour tous les camps. | #39, #56, #93 |
| Climat | Un seul climat par carte. Le tempéré vient en premier (🟢 en jeu, sprint 12). | #72 |

Toute cette documentation décrit la civilisation bretonne. Proposition (#91) : les autres civilisations suivront les mêmes règles, et différeront par l'apparence, les prénoms et, au besoin, quelques valeurs de départ.

## Les principes voulus par le PO
1. **Se projeter dans la vraie vie.** Les personnages vieillissent, se fatiguent, ont faim, tombent malades, progressent en pratiquant et ont une humeur. Les bâtiments s'usent.
2. **Tous les humains peuvent tout faire.** Récolter, construire, réparer, combattre, s'entraîner. Les classes (villageois, artisan, soldat, chevalier, sorcière) ne diffèrent que par leurs valeurs de départ (#37, #62).
3. **Une fiche commune.** Tous les personnages partagent la même liste de caractéristiques. Les comportements se calculent à partir de ces valeurs, pas au cas par cas (#62).
4. **Au joueur de s'organiser.** Le jeu ne lui interdit rien : il subit les conséquences de ses choix. Par exemple, un bâtiment construit par des villageois tient moins bien (#53, #55).
5. **Toujours expliquer les conséquences.** Les toasts signalent, le narrateur explique, les personnages disent ce qu'ils ressentent, l'encyclopédie détaille les règles (#61, #82, #83, #84).
6. **Le jeu n'attend pas les dessins.** Une classe qui n'a pas encore son animation utilise une animation générique (#37). Un objet qui n'a pas encore de dessin du tout s'affiche comme un simple **rectangle de la bonne couleur** : brun pour un sanglier, couleur d'équipe pour un ennemi, etc. Le dessin vient le remplacer plus tard, sans changer le jeu.
7. **Tous les dessins passent par l'atelier** (`tools/pixel-editor/`). Claude prépare des ébauches, puis on les retouche et on les valide dans l'atelier.
8. **Des réglages regroupés.** Les chiffres sont rangés dans des constantes, puis dans un fichier de données que le PO peut relire. L'outil d'équilibrage les vérifie sur de longues parties (#62, #67).
9. **Léger pour le navigateur.** On mesure la fluidité avant et après chaque effet visuel (#51, #58).

## Règle de fin de ticket
Depuis le sprint 7, un ticket de jeu n'est fini que s'il apporte :
- les textes du narrateur pour ses événements, dans `resources/recits.cfg` (#82) ;
- les répliques des personnages concernés (#83) ;
- son article d'encyclopédie, dans `resources/encyclopedie/` (#84) ;
- **la mise à jour de cette documentation** : les fiches des objets touchés passent au statut 🟢 avec les valeurs réelles.

## Unités et repères
| Mesure | Unité | Repère |
|---|---|---|
| Échelle | le **mètre** (#124, `resources/echelle.cfg`) | Vraies proportions, « réalisme lisible » (décision du PO, 16/12). Au zoom 1, un mètre fait 30 pixels de haut : un humain de 1,65 m fait 50 pixels. 🟢 |
| Distance | le **mètre** ; la grille compte en **tuiles** de 3 m de côté, des losanges de 128 × 64 pixels | Une distance se mesure au sol, dans la grille, jamais en pixels d'écran. La carte fait 192 × 192 tuiles (576 m) depuis le sprint 15 🟢 ; les tests automatiques jouent sur 32 × 32. |
| Vitesse | mètres par seconde (m/s) au sol, la même dans toutes les directions (#124) | 4 m/s, la vitesse du villageois : une tuile en trois quarts de seconde. Avant #124, la vitesse se comptait en pixels d'écran, et l'on allait deux fois plus vite vers le bas de l'écran que vers la droite. 🟢 |
| Temps court | secondes et minutes de jeu, données en vitesse normale | Récolte, production, fatigue, entraînement. La vitesse de jeu les accélère autant que le calendrier, comme dans Age of Empires II (#57). |
| Temps long | le **mois de jeu** | 30 minutes en vitesse normale, 15 en rapide, 60 en lente (#57). Âge, santé, alimentation. |
| Jauges | pourcentage, de 0 à 100 % | Fatigue, santé, humeur, entretien, fondations. |

Pour la conversion d'une tuile en position à l'écran : la tuile (x, y) se dessine en ((x − y) × 64, (x + y) × 32).

## Glossaire
| Terme | Sens |
|---|---|
| **Abri** | Bâtiment refuge contre la tornade et les météorites (#60). |
| **Alerte, fausse alerte** | Annonce d'une apocalypse par la sorcière ou l'observatoire. Une vraie apocalypse est toujours annoncée ; une alerte peut être fausse (#78). |
| **Anneau de sélection** | Ellipse dessinée au sol sous ce qui est sélectionné. |
| **Apocalypse** | Catastrophe rare : séisme, tornade, tsunami, météorites… (#60). |
| **Atelier** | L'éditeur de pixel art du projet (`tools/pixel-editor/`). |
| **Bulle** | Phrase courte qu'un personnage dit au-dessus de sa tête : un ressenti, une réponse à un ordre (#83). |
| **Carcasse** | Ce que laisse un animal tué. Elle se récolte comme nourriture (#52). |
| **Chantier** | Bâtiment en construction : fondations, échafaudage, puis terminé (#53). |
| **Chronique** | Le journal daté de tous les textes du narrateur (#82). |
| **Coefficient de destruction** | Multiplicateur des dégâts subis par un bâtiment mal entretenu, de ×1 à ×3 (#55). |
| **Emprise** | La surface au sol qu'occupe un bâtiment. |
| **En souffrance** | Un personnage blessé, épuisé ou en mauvaise santé (#68). L'entraînement lui fait alors du mal. |
| **Entretien** | Jauge d'un bâtiment, qui baisse avec le temps et remonte quand on l'entretient (#55). |
| **Faction** | Le camp d'une unité : joueur, sauvage ou ennemi. On n'attaque pas sa propre faction. |
| **Fiche de caractéristiques** | La liste commune des valeurs de chaque personnage (#62). |
| **File de production** | Les unités commandées à un bâtiment, produites l'une après l'autre. |
| **Filon** | Nouveau gisement d'or ou de pierre, ouvert par un séisme (#74). |
| **Fondations** | Qualité d'un bâtiment, de 0 à 100 %, fixée par ceux qui l'ont bâti (#55). |
| **Humeur** | Jauge de 0 (mécontent) à 100 (content) qui résume les ressentis d'un personnage (#83, #88). |
| **Maîtrise** | Savoir-faire d'un bâtisseur, calculé à partir de sa force de construction et de son intelligence (#55). |
| **Métal céleste** | Ressource rare laissée par les météorites (#77). |
| **Narrateur** | Encadré de texte qui explique un événement et ses conséquences (#82). |
| **Place de population** | Ce qu'une unité occupe dans la limite de population. |
| **Potentiel** | Valeur tirée au hasard, de 0 à 0,10, qui règle la vitesse de progression d'un personnage (#64). |
| **PV** | Points de vie. |
| **Recrue** | Jeune personnage sans expérience qui remplace un retraité (#89). |
| **Repli d'animation** | Animation générique utilisée tant que la vraie n'est pas dessinée (#37). |
| **Ruine** | État final d'un bâtiment détruit ou effondré. |
| **Toast** | Petite notification qui apparaît sur le côté et s'efface seule au bout de 30 secondes (#61). |
| **Trésor** | Les pièces du village, alimentées par les impôts (#87). |
| **Tuile** | Case losange de la carte, 128 × 64 pixels. |
