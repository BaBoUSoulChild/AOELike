# 12. Direction artistique : le nouveau style

[← Sommaire](README.md)

Le PO a choisi le 19 décembre 2026 un nouveau style, plus doux et plus arrondi, en gardant le pixel art et une bonne résolution. Les décors suivent **Pop'n TwinBee** (Konami, 1993) et les personnages suivent **Chrono Trigger** (Square, 1995). Les couleurs doivent être apaisantes : un jeu qu'on lance pendant une pause, ou le soir en rentrant. Les sprites ne passent pas à la résolution de la Super Nintendo, on garde la résolution actuelle (décisions 83 et 84).

État : 🟢 tous les humains sont au nouveau style : villageois, artisan, soldat (et pillard), sorcière et chevalier, dans toutes leurs animations et leurs portraits, et les animaux (sanglier, lapin, cerf et leurs petits). 🟢 Tous les bâtiments aussi (Maison commune, maison, ferme, chantier, abri, caserne, écurie, camps de récolte, hôpital, hutte de la sorcière, palissade, caserne et écurie ennemies). 🟢 L'environnement aussi : sol, arbres, ressources, grotte, nuages, saisons, météo, nuit, ciel et minicarte. Les flammes et la neige des toits aussi. 🟢 L'interface aussi : l'écran titre, puis tous les écrans de la partie suivent la charte (§ 12.7, 21/12) ; les icônes d'action et les têtes de la vue de loin sont faites.

## 12.1 Les décors, façon Pop'n TwinBee
- **Pas de noir dans le décor.** Les teintes les plus sombres sont des prunes et des taupes rosés.
- **De grands aplats clairs**, peu de contraste : le sol repose l'œil.
- **Des ombres colorées** : une façade à l'ombre vire au taupe rosé, l'ombre portée d'un arbre est une ellipse claire, jamais une tache sombre.
- **Les arbres en « sucettes »** : une boule de petites touffes rondes, chaque touffe éclairée en haut à gauche, sur un tronc court ; sans contour, la silhouette tient par le côté ombré.
- **Des pastels francs** pour les toits (rose, lilas, crème) ; brume et nuages lilas pâle.

## 12.2 Les personnages, façon Chrono Trigger
- **Environ trois têtes de haut** : tête et mains un peu agrandies, des jambes et une stature lisibles.
- **Une silhouette par métier**, reconnaissable sans les couleurs (tablier et marteau de l'artisan, robe et chapeau de la sorcière, casque et bouclier du soldat).
- **Contour sombre mais teinté** : la teinte sombre de la partie voisine, un peu plus claire côté lumière (haut et gauche). Les personnages ressortent ainsi sur le décor pastel.
- **Ombrage en trois ou quatre teintes**, lumière en haut à gauche comme le décor.
- **Des coups qu'on voit** (demande du PO, 21/12) : un coup d'outil a 6 images (élan, outil levé qui brille, coup lancé avec sa traînée, impact tenu, rebond, garde), un buste qui se penche et un outil un peu agrandi. À l'impact, un éclat de bande dessinée, une demi-seconde : miel pour la hache, orange pour le marteau et la pioche, bleu glacé pour l'épée ; plus doux pour la nourriture : une petite étoile et des brins de paille à la faucille, quelques étincelles roses à la cueillette, un petit éclat corail au couteau. Quand le geste est calme (baies, viande), le corps ne tremble que d'un pixel : seule la main bouge (retour du PO, 22/12). Ces teintes sont assez vives pour ne pas prendre la couleur du camp.
- **Des poses franches** : avec 4 images par animation, une pose forte par image compte plus que la fluidité.

## 12.3 La palette « Pop'n soir »
Huit rampes de cinq teintes, des ombres vers le prune et des lumières vers le crème. Les vêtements des personnages prennent des teintes un peu plus vives.

| Rampe | Ombre | Sombre | Moyen | Clair | Lumière |
| --- | --- | --- | --- | --- | --- |
| Sable (sol) | #b98a74 | #d9a982 | #ecc795 | #f6dcaa | #fbecc6 |
| Automne | #9a5a5a | #c4734f | #e0945c | #f1b874 | #f9d79a |
| Feuillage | #4f6f6a | #5f907a | #7fb08a | #a9cf9c | #d4e8b8 |
| Toit rose | #9b6a7c | #c98d98 | #e3aeb0 | #f2cbc4 | #fae3d8 |
| Toit lilas | #6e6a96 | #8e88bd | #aea8d8 | #cac6ea | #e6e2f6 |
| Mur | #8f7a80 | #b8a39c | #d6c6b4 | #ece0cc | #faf3e4 |
| Eau | #4a5f8e | #5a7fb3 | #79a2cc | #a3c4de | #cfe2ec |
| Brume | #8a7a9c | #b2a2c4 | #d2c4dc | #e8def0 | #f8f2fa |

Les bâtiments ajoutent trois rampes dans les mêmes tons (`tools/pixel-art/twinbee.py`) :

| Rampe | Ombre | Sombre | Moyen | Clair | Lumière |
| --- | --- | --- | --- | --- | --- |
| Bois (poutres, portes) | #6b4c5a | #8c5f5c | #ad7663 | #c9946f | #e2b789 |
| Pierre (soubassements, murs en pierre) | #7d7088 | #9d90a4 | #bdb0bc | #d8cdd2 | #efe8e6 |
| Prune (toits du camp ennemi) | #5a4250 | #6e5068 | #86627c | #a07a92 | #bc98aa |

La couleur la plus sombre du décor est le prune #5a4250 : l'intérieur d'un trou de toit ou d'une porte ouverte.

## 12.4 Taille d'affichage et échelle
Le jeu réduisait ses grands dessins à l'affichage (× 0,7 pour les humains, × 0,6 pour les bâtiments). Avec un filtrage au plus proche, ces échelles non entières donnent des pixels de tailles inégales, qui scintillent quand le personnage bouge. Au nouveau style, **un dessin est fait à sa taille d'affichage et montré à l'échelle 1** : sur un écran 1080p (fenêtre de 960 × 540 doublée), chaque pixel du dessin fait 2 × 2 pixels de l'écran.

- Le villageois est montré à l'échelle 1 (`Villager.SPRITE_SCALE`), dans les mêmes images de 64 × 92, pieds à la ligne 89 : il occupe la même place qu'avant (environ 46 pixels de haut).
- L'artisan, le soldat, l'archer, le pillard et la sorcière reprennent le cadrage du villageois (`Villager.SPRITE_SCALE`, `SPRITE_OFFSET`).
- La flèche de l'archer n'est jamais tournée par le jeu : elle est dessinée dans 32 directions (`make_arrow.py`), sur la grille de pixels des personnages.
- Le chevalier garde ses images de 96 × 100, à l'échelle 1, l'ombre des sabots au même endroit que celle du villageois. Son cheval est dessiné × 1,2 pour garder 2,4 m du sabot au casque (#127).
- Les animaux sont montrés à l'échelle 1 : sanglier en 64 × 48, lapin en 16 × 14, cerf en 80 × 60, aux tailles d'avant (#127). Leurs petits grandissent de 60 % à 100 % : leur échelle n'est pas entière pendant ce temps.
- Les bâtiments sont dessinés à la taille de leur emprise (6 tuiles pour la Maison commune, 5 pour la caserne, 3 pour la maison…) et montrés à l'échelle 1 : fini l'ancien dessin d'une tuile agrandi × 3,6, aux pixels flous. Le chantier a un dessin par taille d'emprise (`site_foundation_N.png`, `site_scaffold_N.png`).
- Les arbres ont une image par espèce, par taille et par saison, dessinée à sa hauteur réelle (jeune 210 pixels, adulte 420, grand 600, à 30 pixels par mètre) et montrée à l'échelle 1 ; pied à 10 pixels du bas de l'image. Rochers (132 × 126) et buisson de baies (64 × 52) aussi.

## 12.5 Comment on dessine
- Les personnages sont écrits pixel par pixel dans un script (`tools/pixel-art/make_humans_v2.py` pour les humains à pied, `tools/pixel-art/make_knight_v2.py` pour le chevalier, qui reprend ses outils) : une grille de lettres, une lettre par couleur. Chaque métier n'est qu'une tenue (`LOOKS`) et un objet en main posés sur le même corps. Ils sont dessinés en grand puis ramenés à leur taille d'affichage avant le contour ; yeux, bouche et petits détails sont repris au pixel près.
- Cinq vues dessinées (face, trois quarts face, profil, trois quarts dos, dos), les trois autres en miroir comme le jeu.
- Un essai d'assemblage de formes géométriques réduites (première maquette) a donné un personnage raté : le visage se tasse et les formes perdent leur rondeur. À éviter.
- On s'inspire des jeux de référence pour les proportions et les règles, sans décalquer leurs sprites (ils appartiennent à Konami et à Square Enix).

### Les bâtiments
- Ils sont calculés en 3D simple puis peints en pixel art par `tools/pixel-art/twinbee.py` : chaque face (mur, pente de toit, sol) reçoit un motif dont les lignes suivent les axes du bâtiment (pentes de 2 pour 1 ou verticales), donc restent nettes. `twinbee_rustique.py` y ajoute les volumes ronds (hutte, tonneaux, chaudron).
- Un langage commun : soubassement de pierres rondes, murs crème à colombages roses, toits pastel en tuiles en écailles (rose pour le bois, lilas pour la pierre), fenêtres en arc bleu pâle avec jardinières, sol de terre battue clair et ombre portée claire vers la droite. La face de gauche est éclairée, celle de droite vire au taupe rosé.
- Le camp ennemi garde les mêmes formes, avec un toit prune, un bois sombre, des tentures rouille et des pieux aiguisés.
- Un script par bâtiment (`make_<nom>_v2.py`) écrit l'image intacte et ses états (négligé, endommagé, en feu, ruine), et affiche les foyers des flammes à recopier dans le script du bâtiment. Les zones de clic se recalculent ensuite pour tous les bâtiments avec `python3 -B tools/building_hit_shapes.py` : elles suivent la silhouette du dessin (le plus haut et le plus bas pixel de chaque colonne), pas son enveloppe convexe, et le script les réécrit en place.
- Les bâtiments de la rive (`make_ports.py`, sprint 23) : du sable du côté de la terre, un ponton sur pilotis du côté de l'eau, laissée transparente. Deux vues dessinées, l'eau devant ou derrière ; le jeu retourne l'image pour les deux autres côtés.
- Les bateaux (`make_boats.py`, sprint 23) : même méthode, cinq vues par état et le miroir pour les trois autres. La barque est vide, avec son pêcheur, ou au filet ; les deux navires sont vides (voile roulée) ou montés (voile tendue, équipage sur le pont). Les flèches enflammées sont tracées par le jeu ; le sillage et les ronds dans l'eau aussi, par `Foam` (`scripts/foam.gd`, 25/12) : des pixels de 2 × 2 sur la grille de l'eau, dans deux tons d'écume, qui se trouent au lieu de se fondre.
- Les poissons vivants (`make_shoal.py`, 25/12) : ceux du banc vus de dessus, dans la rampe Eau tirée vers la nuit, en deux tailles, 16 directions et quatre temps de nage ; celui qui saute (sept images) et celui qui pend au bout de la ligne (quatre), en argent cerné de bleu. Le jeu choisit l'image, il ne la tourne pas.
- Ce que le jeu trace lui-même (fil de pêche, failles, tornade, fumée, pluie, médaillons…) passe par `Pixels` (`scripts/pixels.gd`, 25/12) : des cases entières sur la grille du monde, jamais un cercle ni un trait lisse.
- Le raid par la mer (#230), avec les mêmes scripts : la barque des pillards (`make_boats.py`) est basse, en bois sombre, sous une voile rouille à tête de mort, avec quatre temps de rame, pleine puis au retour, un seul rameur ; le port des pillards (`make_ports.py`) reprend le chantier naval avec le toit prune et la bannière du camp ennemi.
- La neige sur les toits (`make_snow_v2.py`) : `twinbee.SNOW` couvre chaque pan de toit de neige blanc lilas (rampe brume), arrêtée en festons un peu avant l'avant-toit, avec un bourrelet plus sombre au bord et quelques creux ; le tertre de l'abri et le chaume de la hutte ont la leur. Le script rejoue les scripts des bâtiments et ne garde que la couche de neige (`<dessin>_snow.png`), que le jeu pose par-dessus en fondu. Pas de neige sur un bâtiment en feu ni une ruine.
- Ce qui bouge (`make_motion.py`, 24/12) : les draps de l'hôpital et la bannière des étendards au vent, les deux chevaux de l'écurie. Les scripts des trois bâtiments laissent ces morceaux de côté ; ils sont tirés en bandes (`motion_*.png`) que `BuildingMotion` pose par-dessus le bâtiment et la neige. Le tissu (16 images, une boucle d'environ 1,8 s) ondule par pixels entiers, de plus en plus vers le bas ; le cheval a sept poses (`HORSE_POSES`), dont le rythme est dans `stable.gd`. Après une retouche de ces bâtiments, relancer ce script, puis `make_snow_v2.py` : il refait aussi les images complètes de l'encyclopédie (`<dessin>_article.png`). L'observatoire (25/12) suit le même principe, mais `make_observatory_v2.py` tire lui-même ses trois bandes : la lunette (16 hauteurs), la sphère armillaire (24 images par tour) et l'éclat de l'étoile (6 images). Chaque image est la différence entre le dessin complet et le dessin nu, contours compris ; le rythme est dans `observatory.gd`.
- Les flammes (`make_fire_v2.py`) : des langues rondes de dessin animé, du rose-orangé au crème, cernées de brun rosé, et une bouffée de fumée lilas ; 6 images de 64 × 104 à l'échelle 1.

### L'environnement
- Le sol est une prairie pastel (choix du PO, plutôt que le sable de la maquette) : trois verts en grands aplats, touffes en petites croix claires, fleurs et cailloux pastel, aucun grain de pixel isolé. Sentiers, collines, sous-bois, neige et flaques sont des teintes posées par le shader du sol, toujours en aplats.
- Les arbres « sucettes » sont tirés par `tools/pixel-art/make_trees_v2.py` : des boules de touffes éclairées pour 70 % par leur propre volume et 30 % par celui de l'arbre, un liseré prune en bas à droite, la neige posée sur le haut des touffes en hiver. Le script ajuste chaque arbre pour que son plus haut pixel tombe juste à sa hauteur.
- Rochers, carrière et buisson (`make_resources_v2.py`) suivent la même méthode : des tas de blocs ronds, ombre vers le prune, creux prune quand ils sont vidés.
- Les grandes images (la grotte) sont calculées à demi-taille puis agrandies × 2 et lissées : à l'échelle 1, un dessin calculé pixel par pixel en grand fait du moiré.
- Ciel et météo : nuages en brume lilas, brouillard lilas, nuit lilas, crépuscule pêche ; les ombres de nuages sont prune et transparentes.

### Les icônes d'action et la vue de loin
- Les icônes d'action (`tools/pixel-art/make_action_icons_v2.py`) montrent ce que vise le personnage, pas son outil (demande du PO du 19/12) : planches, briques de pierre, pépites, blocs de métal céleste, panier de baies, poisson d'argent, gerbe de blé, cuisse de gibier, charpente, maison rapiécée, écu fendu, mur en feu, mannequin de paille, zzz sous la lune. Un dessin de 16 × 16 écrit lettre par lettre dans les rampes de la palette, avec le contour coloré des personnages : 18 × 18, à l'échelle 1, sur une pastille crème bordée de bois rosé.
- Vue de loin : chaque humain montre sa tête (`tools/pixel-art/make_far_heads.py`). Le script rejoue le dessin de face au repos sans l'outil (`make_humans_v2.py`, `make_knight_v2.py`), garde la coiffe et le haut des épaules, et les pose dans un médaillon de 11 pixels de rayon (les épaules rognées par le cercle, la coiffe peut dépasser). Les animaux aussi : la tête de profil tirée de leur repos (le lapin entier, × 2), le cou rogné par le cercle, les bois du cerf qui dépassent. Le chevalier porte un plumet rouge dans une douille dorée (`PLUME` de `make_far_heads.py`), seulement dans son médaillon : son dessin en jeu ne change pas. Le jeu peint le médaillon crème, bordé de la couleur du camp.
- La flèche du tutoriel (`make_tutorial_arrow.py`), que reprennent les missions de l'Histoire : rouge laqué en deux pans, bordure d'or de la charte, contour prune d'un pixel. Huit images : une au repos, sept où un reflet descend. À l'échelle 1, sur des pixels entiers même pendant le rebond.

- Port-Héron (`make_herons.py`, chapitre 2 de l'Histoire) : gris ardoise et blanc, un héron blanc pour blason, face au rouge et or d'Ewen. Kevin (blond, coupe au bol), le lancier, Corentin et sa bannière, le guide en violet sombre, masqué : une marche de quatre images en cinq vues. Mêmes proportions que les humains du village, dont le script reprend le corps (`make_humans_v2.py`). Il tire aussi les portraits des scènes et les médaillons de loin, cerclés d'ardoise. Leur navire : `navire_heron` dans `make_boats.py`. Bao qui grogne, qui se tapit, et son bâton : `make_bao.py`. Quêtes 3 et 4 : Corentin assis, la jambe bandée, et la bannière que Bao rapporte. Quêtes 5 à 8 : Corentin sans bannière, puis avec un seau ; le camp de l'îlot (`make_heron_camp.py`) : tente bleue et grise en quatre états, pierres taillées et numérotées, maquette de la digue. Quêtes 9 à 11 : la forge de campagne et la caisse des six lames (même script), le portrait du mineur ; la lueur de la forge, au nord, est dessinée par le jeu. La fumée (`SmokeColumn`) est dessinée par le jeu.
- La carte du monde (`make_world_map.py`, #270) : 480 × 270, affichée au double. La ville d'Ewen en vert, Port-Héron en gris et en vase, la mer entre les deux. Sur le terrain, `slate_roof.gdshader` change le rose des tuiles en ardoise à Port-Héron : pas de dessin en double.

### Les ruines du peuple ancien (23/12, à valider par le PO)
Un peuple disparu, en avance grâce aux pierres célestes (mode Histoire). Dessins faits, pas encore dans le jeu.
- **À l'opposé des Bretons** : tout est rond (anneaux, coupole, roues), ni bois ni tuiles. Deux rampes de plus : la pierre de lune (`lune` : #6c6a94, #8f91b8, #b3b9d6, #d3dbea, #f0f5f9) et les veines de métal céleste (`glace` : #466f9e, #5f9cc2, #84cbe0, #b4ecf2, #eefffb).
- **Le script** `tools/pixel-art/make_ancient_ruins.py` écrit dans `assets/shared/ruins/`, à l'échelle 1 : `NOM.png` (endormie) et `NOM_glow.png` (la lumière des signes et des veines, à poser par-dessus en fondu). `ruines.json` donne l'ancre au sol, les mots gravés et, pour une stèle, la place de chaque mot.
- **Les ruines** : la Maison des étoiles (coupole ouverte, carte du ciel ; `pierre_celeste.png` flotte au-dessus du socle), la Porte du ciel (`_voile.png` : la lumière entre les pierres), la Grande Roue, la Veilleuse (tête de statue), le Cadran des mille ans, cinq stèles. `la_veilleuse_foret.png` est la première ruine de l'Histoire (chapitre 3) : enfouie, moussue, couverte de lierre.
- **L'écriture** (`tools/pixel-art/ancient_signs.py`) : 24 signes de 13 × 13 pixels et le héros « E » (la boue, les hommes et le ciel, reliés par quelqu'un). Le « E » suit un croquis du PO (23/12) : une clé dressée de 28 × 52 pixels aux motifs en creux (`EMBLEM`, le mot `heros^`), qui reste un E majuscule lisible. Une barre ; trois dents en pointes, le ciel en haut, les hommes au milieu (plus courte, trois pointes), la boue en bas ; des ergots qui dépassent à gauche ; un manche plus épais vers le bas, avec une pierre céleste. Elle est sur le cadran et la stèle du héros. Une petite version de 13 × 13 sert dans un texte. Une phrase se lit de bas en haut. Un losange au-dessus : « céleste » ; un trait brisé dessous : « n'est plus » ; un signe doublé : « beaucoup » ; point 1, barre 10, cercle 100, cercle pointé 1000. `signes.png` réunit les signes, dans l'ordre de la clé `signes` de `ruines.json`.
- Planches et films : `/mnt/project-files/ruines-peuple-ancien/`.

## 12.6 Ce qu'il reste à redessiner
Les humains, les animaux, les bâtiments, leurs flammes, l'environnement et l'interface (écran titre et écrans de la partie, § 12.7) sont faits. Restent dans l'interface des dessins de l'ancien style : les anneaux de sélection, les icônes de la barre des ressources et les portraits des boutons de production (des images, pas des styles), à redessiner au besoin.

## 12.7 La charte graphique de l'interface
Demande du PO du 19/12 : l'écran titre en est le premier point (textes, menus, boutons). Tout est dans `scripts/charte.gd` (`Charte`), à réutiliser pour chaque écran redessiné.

- **Polices** (libres, licence OFL, dans `assets/fonts/`) : *Cinzel Decorative* pour le nom du jeu et les grands titres ; *Philosopher* (normale et grasse) pour les menus, les boutons et les textes. Les symboles (★ ✕ ▶) viennent toujours de la police de secours `symboles.ttf`.
- **Couleurs** : celles du décor (§ 12.3), pas de noir. Texte prune `#5a4250` sur fond clair, crème `#faf3e4` sur fond sombre ; or `#f1c874` (clair `#fbe7b0`, sombre `#c4934f`) ; bordures en bois rosé `#ad7663` / `#8c5f5c` ; survol en brume `#e8def0` et lilas `#6e6a96` ; voile prune `#3c2f45`.
- **Le nom du jeu** : lettres d'or clair, contour prune épais, ombre portée prune douce ; sous lui, un filet d'or qui s'efface aux deux bouts, un losange au milieu.
- **Trois boutons** (`Charte.style_button`), coins ronds de 10 pixels, ombre prune légère :
  - *principal* (or plein, bordure bois, texte prune en gras) : le bouton à presser, un seul par écran (« Jouer », ou « Apprendre à jouer » au premier lancement) ;
  - *normal* (crème, bordure bois, survol brume) : les choix et les boutons des panneaux clairs ;
  - *discret* (voile prune transparent, liseré crème) : les boutons secondaires posés sur la carte (« Encyclopédie », « Réglages », les modes non choisis). Un bouton à bascule choisi passe en or (`style_toggle`).
- **Panneaux** (`Charte.panel_theme`) : parchemin crème, bordure bois, coins ronds de 12 pixels, textes prune (les réglages de l'écran titre).
- **Texte posé sur la carte** (`style_on_map`) : crème ou or clair, liseré prune, pour rester lisible sur n'importe quel décor.

### Les écrans de la partie (21/12)
Demande du PO du 21/12 : « respecter la belle charte graphique de l'accueil » dans tout le jeu, et faire le tour de tous les éléments d'interface. Le PO a choisi deux surfaces, celles de l'accueil :
- **Le voile prune** (`Charte.veil_box`, `Charte.hud_button_box`) pour tout ce qui reste posé sur la carte pendant qu'on joue, comme les boutons discrets de l'accueil : bandeau des ressources, boutons (« Menu », « Pause », « Alarme », « Encyclopédie », « Chronique », « Plein écran », jumelles, bouton de la minicarte), ligne d'aide, notifications, narrateur, fiches (personnage, bâtiment, grotte), menu « Construire », panneau Cataclysme, bandeau Pause, tutoriel. Prune `#3c2f45` à 82–92 %, liseré crème discret (or pour le narrateur, la pause et le tutoriel), coins ronds de 8 pixels, textes crème, valeurs en or clair. Un bouton enfoncé passe en or.
- **Le parchemin** (`Charte.parchment_box`, `Charte.panel_theme`) pour ce qu'on lit le jeu arrêté, comme les Réglages : écran de fin, menu de la partie, encyclopédie (aussi depuis l'accueil), chronique. Textes prune, intertitres en bois sombre, liens en bleu d'eau sombre `#5a7fb3`, grand titre en Cinzel avec le filet d'or de l'accueil (`Charte.rule`). L'écran de fin est bordé d'or (victoire) ou de brique (défaite) ; « Rejouer cette carte » est le bouton principal.
- **Le thème de la partie** (`Charte.game_theme`) : `game.gd` le pose sur chaque élément de premier niveau de la couche d'interface, aussi ceux ajoutés en cours de partie. Philosopher partout, textes crème à liseré prune, boutons et panneaux en voile, infobulles bordées d'or, barres de défilement lilas. Un écran qui a son propre thème (parchemin) le garde.
- **Couleurs de sens**, tirées des rampes du décor : récolte `Charte.VERT` (feuillage), production `Charte.BLEU` (eau), alerte `Charte.ALERTE` `#d9625a` (brique rosée, plus rouge que l'automne pour la distinguer du refus), refus `Charte.ORANGE` (automne), monde `Charte.LILAS`. Barres de vie, humeur et fantôme de pose : vert `#8fc46e`, or, brique ; contour prune.
- **Interrupteurs** dessinés par le code (`Charte.switch_icon`) : piste or et bouton crème allumé, piste lilas éteint. Cases et interrupteurs sans fond de bouton.
- Tests : `test_charte_jeu` (19 vérifications) ; avec `--shots`, une capture de chaque écran.

### L'écran titre
- Derrière le menu, une vraie carte du jeu tirée au hasard (`TitleBackdrop`, `scenes/main/title_backdrop.gd`), plus petite qu'une partie (96 × 96 tuiles ; 64 × 64 sur téléphone) : un village bâti autour de la Maison commune, un chantier, des habitants au travail, les animaux.
- Une caméra de drone enchaîne des plans de 6,5 à 9 secondes tirés au hasard (le village, un survol rapide, un animal suivi, un villageois suivi, la lisière d'une forêt), reliés par un fondu au prune. Tous les deux plans, l'ambiance change : saison, heure (le plus souvent de jour, parfois l'aube, le crépuscule ou la nuit), temps (beau temps une fois sur deux, sinon la météo de la saison).
- Sur ordinateur, une nouvelle carte toutes les huit plans (le tirage, une demi-seconde, se fait pendant le fondu) ; sur téléphone, une seule carte, pour ménager la mémoire.
- L'image est voilée (`title_veil.gdshader` : 40 % de gris, 28 % de prune, bords assombris) ; un dégradé prune, plus dense à gauche, porte le menu.
- Sur un écran large (900 pixels d'interface et plus), le menu est à gauche et laisse voir la carte ; sur un écran étroit, il reste au centre.
