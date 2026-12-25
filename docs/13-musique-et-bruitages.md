# 13. La musique et les bruitages

🟢 En jeu depuis le 19 décembre 2026 (#59, demande du PO). Retour à la [documentation](README.md).

## 13.1 Le principe (décision 86)
- **Du 8 bits médiéval** : le son d'une console des années 80, pour marquer le côté rétro du jeu, sur des gammes médiévales.
- **Des sons fabriqués par du code**, pas enregistrés : chaque onde, chaque note et chaque bruitage s'écrit dans `tools/music/`. On change une ligne, on relance, le jeu a le nouveau son.
- **Une musique qui suit la partie** : elle change sur les événements, parfois **brutalement** (la musique est coupée au milieu de la phrase), parfois **à la mesure** (le changement attend la fin de la mesure en cours, pour rester musical).
- **Le PO donne des mélodies et des idées** (gamme, accords, tempo, humeur) ; Claude les code. Le format est décrit en [13.6](#136-donner-une-mélodie).

## 13.2 La machine : quatre voix
Comme sur une console 8 bits, le jeu n'a que quatre voix, et les bruitages sortent des mêmes voix que la musique.

| Voix | Son | Rôle |
|---|---|---|
| Carré 1 | onde carrée, rapport cyclique 12,5, 25 ou 50 % (plus fin, plus nasillard) | la mélodie, avec un léger vibrato |
| Carré 2 | onde carrée fine (12,5 %) | les arpèges des accords, en doubles croches |
| Triangle | triangle en 16 marches | la basse |
| Bruit | registre à décalage de 15 bits | la batterie et les bruitages |

Le volume de chaque note se règle sur 16 niveaux, comme un registre de 4 bits. Les fichiers sont en OGG, à 22 050 Hz, en mono (environ 580 Ko en tout).

## 13.3 Les sections

| Section | Quand | Gamme et accords | Tempo | Forme |
|---|---|---|---|---|
| Titre | l'écran titre | le thème du village en suspens : la mélodie et les arpèges, sans basse ni batterie (demande du PO, 20/12) | 96 | boucle de 8 mesures (20 s) |
| Paix | le jour, au calme | le même thème, ré dorien : Dm C Dm Am Dm G C Dm (le si naturel de l'accord de sol donne la couleur médiévale) ; avec la basse, la grosse caisse, le charleston en croches et un clap électronique sur les temps 2 et 4 (demande du PO, 20/12) | 96 | boucle de 8 mesures (20 s) |
| Nuit | la nuit, au calme | ré dorien, berceuse sans batterie : Dm Am F G Dm C C Dm | 76 | boucle de 8 mesures (25 s) |
| Alerte | une vague est annoncée | sirène : la et sol dièse qui se battent, sur la | 150 | une mesure (1,6 s), puis la tension |
| Tension | l'attente de la vague | ré phrygien (mi bémol), tambour grave : Dm Dm Dm Eb | 120 | boucle de 4 mesures (8 s) |
| Mystère | la première ruine du peuple ancien (mode Histoire, 23/12) ; prête, pas encore jouée par le jeu, à valider par le PO | fa lydien : F G Em G F Em F G ; des phrases qui montent et restent en suspens, basse tenue, sans batterie | 80 | boucle de 8 mesures (24 s) |
| Séisme | le choc d'un séisme ou d'une réplique (demande du PO du 20/12) | ré phrygien et le triton (sol dièse) : Dm Eb Dm A ; tambour grave qui roule, arpèges serrés | 132 | boucle de 4 mesures (7,3 s) |
| Combat | une vague, ou un coup échangé avec un autre camp | ré mineur harmonique : Dm Bb C A | 150 | boucle de 4 mesures (6,4 s) |
| Victoire | une vague repoussée, la partie gagnée | ré majeur, fanfare | 150 | deux mesures, puis le calme |
| Quête | une quête du mode Histoire réussie (demandes du PO du 23/12) | ré mixolydien, sur un bourdon de ré : une mesure vive et médiévale, en croches et doubles croches, au tambour ; puis mi et le la aigu, tenu, pour le calme. Pas d'arpège | 126 | deux mesures (3,8 s), puis le calme |
| Défaite | la partie perdue | une phrase qui descend : Gm A Dm | 70 | trois mesures, puis le silence |

« Le calme », c'est la paix le jour et la nuit la nuit.

## 13.4 Ce qui change la musique

| Événement | Musique | Comment |
|---|---|---|
| Début de partie, partie reprise | paix (ou nuit) | tout de suite |
| La nuit tombe, le jour se lève | nuit, paix | à la mesure |
| Une vague est annoncée | alerte, puis tension | **brutal** |
| La vague arrive | combat | **brutal** |
| Un humain d'un autre camp frappe un des vôtres, un des vôtres le frappe, un ennemi frappe un bâtiment | combat | **brutal** |
| Plus un coup depuis 15 s, et pas de vague en cours | le calme | à la mesure 🟡 |
| Les signes d'un séisme (demande du PO du 20/12) | alerte, puis tension | **brutal** |
| Le choc d'un séisme, une réplique | séisme | **brutal** ; une réplique la relance |
| 20 s 🟡 après le dernier choc | le calme (la tension si une vague est annoncée) | à la mesure |
| La vague est repoussée | victoire, puis le calme | à la mesure |
| Une quête du mode Histoire est réussie (pas passée ; la dernière a la musique de fin de partie) | quête, puis le calme | **brutal** |
| Fin de partie | victoire ou défaite | **brutal** ; plus de combat ensuite |

Un sanglier qui charge ne lance pas la musique du combat : seuls les humains des autres camps la lancent. Pendant une vague ou un combat, un séisme ne change pas la musique : celle du combat reste.
La musique compte le temps réel : elle continue pendant la pause et les menus, et n'accélère pas avec la vitesse de jeu.

## 13.5 Les bruitages

| Bruitage | Quand | Fabrication |
|---|---|---|
| Hache | un coup de hache sur un arbre | coup sourd (triangle qui plonge) et éclat de bois (bruit) |
| Pioche | un coup sur la pierre ou l'or | carré aigu qui descend, bruit sec |
| Marteau | un chantier ou une réparation avance | tac métallique |
| Pièce | un humain sort de la Maison commune, de la caserne, de l'écurie | le « ding » de console, deux notes |
| Épée | un coup échangé avec un humain d'un autre camp | carré fin qui sonne, bruit d'acier |
| Coup | une bête frappe un des vôtres, un ennemi frappe un bâtiment | coup sourd, sans métal |
| Foudre | un éclair | craquement puis grondement |
| Écroulement | un bâtiment détruit ou effondré | grondement qui descend |
| Grondement | un séisme : sourd aux signes, plein au choc, plus doux aux répliques et pour une petite magnitude (demande du PO du 20/12) | bruit grave et triangle très bas, secoués 4 à 11 fois par seconde, 4,5 s |
| Fracas | la faille avale un bâtiment ou des arbres | craquement, chute grave, puis des pierres qui roulent |
| Babil | un personnage choisi seul d'un clic ou d'un tap fait coucou (demande du PO du 22/12) | une petite voix aiguë qui babille : 8 syllabes (carré fin et triangle, léger vibrato), une par image du geste de la main (6 par seconde), la dernière qui monte comme un « coucou ! », 1,3 s (`babil()`) |
| Jappement | Bao, le chiot d'Ewen, quand Ewen fait coucou (mode Histoire) | deux petits « ouaf » clairs (carré et triangle, un souffle à l'attaque), 0,4 s (`jappe()`) |
| Corne | les navires de Port-Héron arrivent (mode Histoire, #269) | un long appel grave (`corne()`) |
| Grognement | Bao, quand Kevin approche (décision 112) | un roulement grave et râpeux (`grognement()`) |
| Vague | le tsunami touche la côte (#76) | grondement de l'eau qui monte, fracas d'écume, puis le ressac qui racle les galets, 5 s (`vague()`) |

- Les bruitages placés dans le monde s'entendent selon la distance au centre de l'écran, jusqu'à environ 1 400 pixels (un peu plus que l'écran) 🟡 ; plus loin, rien. La pièce, la foudre, le grondement et le fracas s'entendent partout.
- Huit bruitages au plus en même temps, et un même bruitage ne repart pas avant un court délai (0,1 à 1 s selon le son) 🟡 : dix villageois qui coupent du bois ne font pas un mur de bruit.
- Les bruitages s'arrêtent avec la pause ; la carte de fond de l'écran titre reste muette.

## 13.5 bis La nature (sprint 25)
🟢 En jeu. Trois boucles et cinq cris, fabriqués comme le reste, dans `tools/music/ambiances.py`.

| Son | Quand | Fabrication |
|---|---|---|
| Vent | un souffle à peine audible par beau temps, fort par vent fort et sous l'orage | bruit grave qui enfle et retombe, sifflement au plus fort des rafales ; boucle de 12 s |
| Pluie | pluie, et plus forte sous l'orage | rideau de bruit fin et gouttes au triangle ; boucle de 8 s |
| Grillons | la nuit, surtout l'été ; aucun l'hiver | trois grillons au carré, « cri-cri-cri » ; boucle de 9 s |
| Mésange, merle, moineau | le jour, un chant toutes les 4 à 11 s 🟡, moins souvent par mauvais temps et l'hiver | notes glissées au triangle |
| Coucou | le jour, au printemps et en été | une tierce qui descend, deux fois |
| Hibou | la nuit, quatre fois plus rare que les oiseaux 🟡 | « hou… hou-hou », grave |

- Un son monte ou descend en 3 s 🟡 : l'averse arrive, elle ne s'allume pas.
- Pendant l'alerte, l'attente, un séisme ou un combat, **les bêtes se taisent**, et la pluie et le vent baissent à 40 % 🟡.
- La nature se tait avec la pause, comme les bruitages ; la vitesse de jeu ne presse pas les oiseaux.
- Tous les réglages (volumes, rythmes, saisons, temps qu'il fait) sont dans `resources/ambiance_sonore.cfg`. Le code : `scripts/ambient_sound.gd`.

## 13.6 Donner une mélodie
Une mélodie à une voix s'écrit en **notation ABC** simplifiée, le standard des airs folk :

```
gamme : ré dorien    tempo : 96
D2 A2 G F E D | C2 D E F2 E2 | D2 A2 B c d B | A4 z4
accords : Dm C Dm Am
```

- `C` est le do du milieu, `c` celui de l'octave au-dessus ; `'` et `,` montent ou descendent encore d'une octave (`c'`, `C,`).
- `^` dièse, `_` bémol, `z` silence. Une altération ne vaut que pour sa note.
- Le chiffre est la durée en croches : `D` croche, `D2` noire, `D4` blanche, `D8` ronde, `D/` double croche.
- Les barres `|` ne servent qu'à la lecture ; une mesure fait 4 temps (8 croches).
- Les accords, un par mesure : `Dm`, `C`, `Bb`, `F#m`, `G7`, `Bdim`.
- La batterie, 16 pas par mesure : `k` grosse caisse, `s` caisse claire, `h` charleston, `c` clap électronique, `t` tambour grave, `.` rien. Plusieurs couches dans la même mesure se séparent par `+` : `k...c...k...c...+h.h.h.h.h.h.h.h.`.

Des noms de notes avec leur durée (« ré noire, la noire, sol croche… ») ou un fichier MIDI conviennent aussi. Les idées de théorie (gamme, accords, tempo, humeur voulue) s'écrivent simplement.

## 13.7 Modifier le son
- Les morceaux et les bruitages : `tools/music/partitions.py`. Le moteur : `tools/music/chiptune.py`.
- Puis `python3 -B tools/music/build.py` (il faut numpy et ffmpeg) : il réécrit les OGG de `assets/shared/audio/` et `resources/musique.cfg` (tempo, durée d'une mesure, boucle, suite), que lit le jeu.
- Les sons de la nature : `tools/music/ambiances.py`, puis `python3 -B tools/music/build.py --ambiance`, qui ne refait qu'eux.
- Une boucle de musique est rendue deux fois et l'on garde le second passage : les notes qui débordent retombent au début, la boucle se raccorde sans couture.
- Dans le jeu : `scripts/music.gd` (le chef d'orchestre), branché dans `scenes/game/game.gd` ; les bus « Musique », « Bruitages » et « Nature » sont déclarés dans `default_bus_layout.tres` (créés pendant la partie, ils restaient muets dans la version web).
- Tests : `tests/test_music.gd`, `tests/test_ambient_sound.gd`.

## 13.8 Réglages
Trois volumes, « Musique » (coupée, douce, normale, forte), « Bruitages » (coupés, doux, normaux, forts) et « Nature » (sprint 25), sur l'écran titre (Réglages) et dans le menu de la partie ; normaux par défaut, gardés d'une partie à l'autre. Dans le navigateur, le son démarre au tout premier geste : un clic, une touche ou un doigt, n'importe où, même pendant le chargement. C'est une règle des navigateurs, qui coupent le son d'une page tant qu'on ne l'a pas touchée ; le jeu ne peut pas la contourner. La page réveille alors le son (`web/shell.html`) et le thème de l'écran titre repart de son début.

## 13.9 À venir
- Les mélodies du PO, au fur et à mesure.
- Des sons pour la sorcière, le cri du sanglier, le dépôt d'une récolte, l'ordre donné.
- Les voix des personnages et la lecture du narrateur.
