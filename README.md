# AOELike — Edge of Empire

**Edge of Empire** (nom du jeu depuis la V1 ; le dépôt garde le nom AOELike) est un jeu de stratégie en temps réel (RTS) open source inspiré d'Age of Empires II et StarCraft, développé avec Godot 4 et jouable directement dans le navigateur.

**Jouer :** [babousoulchild.github.io/AOELike](https://babousoulchild.github.io/AOELike)

---

## Vision

AOELike est un RTS médiéval où l'on fait vivre un village. Les personnages vieillissent, se fatiguent, ont faim, progressent en pratiquant et disent ce qu'ils ressentent. Les bâtiments s'usent, le temps passe, la météo change, et des apocalypses menacent.

Le projet est pensé en civilisations : chaque civilisation est un pack (sprites, prénoms, textes) qui suit les mêmes règles de jeu. On commence avec les Bretons ; les Vikings, puis le Japon féodal, viendront ensuite.

## Ce qu'on peut jouer aujourd'hui

L'écran titre montre, derrière le menu, une carte vivante tirée au hasard, survolée par une caméra de drone (village au travail, animaux, saisons, nuit, météo). Une partie se lance depuis l'écran titre, dans l'un de cinq modes ; « Apprendre à jouer » propose d'abord un tutoriel guidé en six étapes (une dizaine de minutes) :
- **Histoire** (depuis le 22/12) : une démonstration du jeu, sur une carte fixe. La ville est déjà bâtie (maisons en pierre, 34 combattants, port et cinq bateaux) et au travail ; on y suit Ewen, « le jeune guerrier », qui la découvre en dix quêtes : s'entraîner, pêcher, miner l'or, voir tomber des météorites, rapporter leur métal, lancer une recherche, bâtir la forge, recevoir son épée et mener l'armée contre une ville ennemie. Le chapitre 2 commence ensuite (23/12) : Kevin, chef de Port-Héron, débarque avec quarante lances et réclame l'épée ; ses onze quêtes sont en jeu, de la digue sur la plage au duel sur l'îlot, au tsunami et au départ pour Port-Héron. Ewen débute à peine plus solide qu'un soldat et gagne des niveaux avec ses quêtes. Une carte du monde mène Ewen et les siens à l'îlot aux pierres et à Port-Héron ; chaque lieu est gardé comme on l'a laissé.
- **Survie** : repousser des vagues de pillards (plus faibles que les soldats du village) qui marchent sur le village (5 vagues en Facile, 10 en Normale) ; la partie est perdue si la Maison commune tombe.
- **Conquête** (depuis le sprint 20) : un camp ennemi, à environ 200 m du village, derrière sa palissade, envoie des troupes de plus en plus fortes (pillards et quelques archers de sa caserne, chevaliers de son écurie) ; on gagne en détruisant sa caserne et son écurie, on perd si la Maison commune tombe.
- **Village paisible** : atteindre un objectif (20 habitants, 3 maisons et une ferme), sans ennemi.
- **Cataclysme** : déclencher soi-même les apocalypses, une à la fois.

Le village part avec 200 bois et 200 nourriture ; un villageois coûte 50 nourriture. On y récolte le bois, la pierre, l'or et la nourriture, on construit (maisons, fermes, camps de récolte, caserne, écurie, hôpital, abri, palissade, digue, observatoire, port de pêche, chantier naval), on produit villageois, artisans, soldats, archers (ils tirent de loin, par-dessus les murs et l'eau) et chevaliers, sur une grande carte générée (forêts, collines, grottes) qui vit avec le jour, la nuit, les saisons et la météo. Un narrateur raconte la partie et une encyclopédie explique chaque règle. La touche P (ou Échap, ou le bouton « Pause ») arrête le jeu ; un bouton au bout du bandeau, ou la touche virgule, retrouve les villageois qui n'ont rien à faire.

La partie s'enregistre toute seule dans le navigateur (toutes les minutes, et en quittant) : « Continuer », à l'écran titre, la reprend. Une petite icône au-dessus de chaque villageois dit ce qu'il fait ; le narrateur parle dans un encadré discret, qui ne cache jamais un menu ; la souris contre un bord de l'écran fait glisser la caméra, et un double-clic prend les personnages de la même classe à l'écran ; l'interface garde une taille raisonnable sur un grand écran, et les couleurs du monde sont plus vives (réglables) ; un ordre hors du métier (un chevalier sur un arbre) demande confirmation, et l'on bâtit sur les souches ; les villageois courageux viennent en aide à celui qu'un pillard attaque.

Depuis l'audit de la V1, la partie s'ouvre sur une vue plus large du village, le narrateur dit où sont les baies, un personnage caché par un arbre se voit en silhouette, la fiche d'un personnage s'ouvre courte (« Détails ▸ » pour le reste), la date donne le jour, le tutoriel est plus court et la caméra glisse au lieu de sauter.

Depuis le sprint « Confort », les toasts nomment les habitants qui arrivent et qui meurent (« Nouvelle artisane : Nolwenn », « Erwan est mort »), les blessés guérissent hors combat (plus vite au repos ou près de la Maison commune), et un hôpital, cher mais disponible dès le départ, soigne quatre blessés à la fois bien plus vite.

Depuis le 25 décembre, un personnage produit est parfois un intellectuel (une chance sur cent, davantage quand le village grandit) : il ne sait ni bâtir ni se battre, mais il cherche à la bibliothèque cent fois plus vite qu'un villageois, et s'isole si on le laisse sans rien à faire.

Depuis le sprint 19, « Apocalypses », des séismes peuvent frapper le village en Survie et en Village paisible (réglage « Apocalypses » de l'écran titre : jamais, rares, normales, fréquentes) : bâtiments abîmés ou effondrés (le bois résiste mieux que la pierre, un artisan peut renforcer les fondations), habitants qui perdent l'équilibre, arbres qui penchent, répliques. Depuis le 20/12, chaque séisme ouvre une faille qui ne se referme jamais : elle engloutit ce qui est sur son chemin, personne ne la traverse plus, et elle rejette sur ses bords des débris de bois, de pierre ou d'or à ramasser, avec parfois de nouveaux filons ; les vibrations fragilisent les bâtiments. Le séisme gronde, la faille fait un fracas en avalant ce qui est sur son chemin, et la musique passe à l'alerte. Le bouton « Alarme » envoie tout le monde à l'abri. Depuis le 20/12, la **tornade** est la deuxième apocalypse : née d'un orage, un tourbillon serpente à travers la carte au pas d'un villageois, arrache les arbres, abîme les bâtiments (la pierre résiste, le bois non) et projette ceux qu'il attrape ; le bois des arbres arrachés retombe en tas à ramasser. En mode Cataclysme, on la choisit dans le panneau, à côté du séisme. Toujours depuis le 20/12, la **pluie de météorites** est la troisième : des boules de feu tombent une à une dans une zone, chacune annoncée par une ombre au sol le temps de s'écarter ; elles creusent des cratères, abîment les bâtiments, blessent les habitants et mettent le feu aux arbres. Au fond de certains cratères reste un trésor, le **métal céleste**, une ressource rare qu'on extrait comme l'or. Depuis le 21/12, la carte a de **l'eau** : la mer borde un côté du pays et quelques lacs dorment dans les terres ; personne n'y entre, on les contourne. Une faille qui touche l'eau entame la rive et se remplit : elle devient une gorge, comme le lit d'une rivière. Depuis le 21/12 aussi, le **tsunami** est la quatrième apocalypse, et le mode Cataclysme est complet : aux signes, la mer se retire ; puis une vague envahit la côte, abîme les bâtiments (le bois plus que la pierre), emporte les habitants et laisse un sol détrempé, du bois flotté, des poissons et des coquillages à ramasser, et un limon qui enrichit pour un temps les fermes restées debout. La **digue**, un mur de pierre bâti tuile par tuile, arrête l'eau, ou cède en la freinant.

Depuis le sprint 20, « Le camp ennemi », le mode Conquête place sur la carte une caserne et une écurie ennemies (dessins aux couleurs de l'ennemi : bannière rouge à tête de mort) entourées d'une palissade à deux portes, gardée par des pillards qui reprennent leur poste et sont relevés quand ils tombent. Le camp annonce chaque attaque une minute avant son départ ; l'objectif en haut de l'écran compte les bâtiments à abattre et le temps avant la prochaine attaque. Un clic droit sur un bâtiment ennemi lance l'assaut ; sans caserne, plus de pillards, sans écurie, plus de chevaliers.

Depuis le 21/12, la **bibliothèque** ouvre la recherche et le développement : on y envoie des personnages comme chercheurs, et plus ils sont intelligents, plus la recherche avance. Son panneau « Recherches… » montre l'arbre des techniques, toutes médiévales : Outils (récolte plus rapide), Agriculture (champs plus riches), Médecine (guérison plus rapide), Fondations renforcées, Digues et Abris (contre les apocalypses). Une bibliothèque détruite arrête la recherche sans rien perdre.

Depuis le sprint 24 (25/12), la technique Astronomie débloque l'**observatoire** : un astronome y annonce les apocalypses une demi-heure de jeu à l'avance, avec leur force et leur zone dessinée sur la carte. Le village peut aussi s'entourer d'une **palissade** de pieux, posée en ligne d'un seul geste, avec ses portes. Et ceux qui rapportent du bois, de l'or ou de la nourriture marchent vraiment, leur charge dans les bras ou sur l'épaule.

Depuis le sprint 25 (25/12), la technique **Monnaie** permet de frapper des pièces de métal céleste au marché. Un **marchand de passage** arrive alors de temps en temps avec son âne : il vend de l'or, de la pierre, de l'hydromel, des remèdes, un livre ou une épée céleste, et achète les surplus du village. Et la **nature** s'entend : les oiseaux le jour, les grillons et le hibou la nuit, la pluie et le vent selon le temps ; ils se taisent quand un danger est annoncé.

Depuis le sprint 26 (26/12), les prix suivent **l'offre et la demande** : une ressource abondante dans les réserves vaut moins, une ressource rare vaut plus, et chaque échange fait bouger le cours. La fiche du marché en montre la courbe. La guerre s'en mêle : attaques, morts et ruines font peur, et trop de peur provoque un **krach**, où l'or et la nourriture montent et le bois et la pierre s'effondrent. Avec la Monnaie, on y règle aussi les **impôts**, de 0 à 30 % : ils remplissent le trésor, mais trop lourds, ils fâchent le village.

Depuis le 22/12, l'or et la pierre se méritent : un petit groupe de rochers attend à une cinquantaine de mètres du village, tout le reste est à plus de 120 m, dans des zones inhabitées. Le **marché** échange du bois ou de la nourriture contre de l'or, à un prix qui suit l'offre et la demande (voir le sprint 26).

La **forge** donne enfin un usage au métal céleste des météorites : une fois la technique « Forge du métal céleste » découverte, on la bâtit, on y envoie un forgeron et on lui commande des armes et des armures, payées en métal céleste et en or. Un soldat ou un chevalier qui vient les prendre gagne +30 % d'attaque ou de défense et s'entoure d'une lueur bleutée.

Depuis le sprint 23, « Pêche et marine », l'eau sert à quelque chose. Les habitants pêchent **à la ligne** depuis la plage ; un **port de pêche** sur la mer ou sur un lac produit des barques, qui jettent leur filet sur les grands bancs du large et rapportent leur prise toutes seules. Une fois la « Construction navale » découverte, un **chantier naval** construit des navires de transport (8 passagers) et des navires de guerre, qui tirent des flèches enflammées depuis l'eau. Un bateau n'avance qu'avec un équipage pris au village. L'orage use les bateaux en mer, et le tsunami frappe d'abord les ports : la parade est d'envoyer les bateaux au large à temps ; ceux qu'il jette à terre se remettent à l'eau. Sur la grande carte, **deux îlots** au large portent 500 d'or chacun, de la pierre ou du métal céleste : on n'y va qu'avec un navire de transport.

Depuis le 22/12, l'ennemi vient aussi **par la mer** : en Survie, certaines vagues arrivent en barques et débarquent sur une plage, près de votre port si vous en avez un ; en Conquête, le camp ennemi a son propre port sur la côte. Un navire de guerre ou des archers postés sur la rive peuvent couler les barques avant qu'elles accostent. Tous les bateaux se contournent ou s'attendent : ils ne se traversent plus.

Depuis le 21/12 aussi, toute l'interface de la partie suit la charte graphique de l'écran d'accueil : un voile prune pour ce qui reste posé sur la carte (bandeau, fiches, narrateur, notifications), un parchemin pour les fenêtres (menu, encyclopédie, chronique, écran de fin). Un clic ou un tap sur un seul personnage ouvre sa fiche, fait zoomer la vue sur lui, et il fait coucou de la main en babillant, puis la vue se dézoome. Depuis le 22/12, les coups de hache, de marteau, d'épée et de pioche se voient : élan, traînée et éclat de bande dessinée ; et personne ne traverse plus une ligne de digues. Le chiffre des jumelles compte tous les personnages, et ceux qui ont survécu dans un bâtiment en ruine restent visibles sur son sol.

Depuis le sprint 21, « La sorcière de la forêt », une sorcière s'installe seule dans une hutte au milieu d'une forêt dans les parties avec des apocalypses. Elle vient parfois au village, de personne en personne : ceux qu'elle amadoue (moins s'ils sont intelligents) perdent leur bonne humeur et leur courage et refusent parfois un ordre, jusqu'à la grève. Elle crie aussi les apocalypses qui viennent, une journée à l'avance, mais ment quatre fois sur dix. On la chasse d'un coup, ou en cassant sa hutte : elle s'installe alors plus loin.

Depuis le 19 décembre 2026, le jeu a de la **musique et des bruitages en 8 bits**, fabriqués par du code : un thème du village en ré dorien le jour, une berceuse la nuit, une sirène puis la tension quand une vague est annoncée, le combat, une fanfare de victoire ; la musique change brutalement quand les coups pleuvent. Hache, pioche, marteau, épée, foudre et écroulement s'entendent près de ce que l'on regarde. Deux volumes dans les réglages ([la musique et les bruitages](docs/13-musique-et-bruitages.md)).

**V1** (fin du sprint 18) : pensée pour l'ordinateur, téléphone et tablette en bêta. Feuille de route : [ticket #50](https://github.com/BaBoUSoulChild/AOELike/issues/50).

## Civilisations actuelles

| Civilisation | Statut |
|---|---|
| Bretons | En jeu, en développement |
| Vikings | Plus tard ([#91](https://github.com/BaBoUSoulChild/AOELike/issues/91)) |
| Japon féodal | Plus tard ([#91](https://github.com/BaBoUSoulChild/AOELike/issues/91)) |

## Documentation

La documentation de référence décrit chaque objet du jeu et toutes ses caractéristiques : [docs/README.md](docs/README.md).

- La passation pour le développement (où en est le projet, points à surveiller, conventions) : [docs/HANDOFF.md](docs/HANDOFF.md).
- Le journal, sprint par sprint : [docs/journal](docs/journal/README.md).
- Le plan des tests d'acceptation joués dans Chrome, et les résultats de chaque sprint : [tests/acceptation/](tests/acceptation/PLAN.md).
- Cette documentation est mise à jour à la fin de chaque sprint, dans un commit dédié de la PR du sprint.

Les textes du jeu se relisent et se corrigent sans toucher au code :
- ce que disent le narrateur et les personnages, et leurs prénoms : [resources/recits.cfg](resources/recits.cfg) ;
- l'encyclopédie du jeu, un fichier par article : [resources/encyclopedie/](resources/encyclopedie/) ;
- les caractéristiques des classes : [resources/classes.cfg](resources/classes.cfg) ;
- les autres réglages (bâtiments, carte, vagues, modes, météo…) : les fichiers `.cfg` de [resources/](resources/).

## Stack technique

- **Moteur :** Godot 4.3
- **Langage :** GDScript
- **Plateforme :** HTML5 (navigateur) via GitHub Pages
- **Son :** 8 bits, fabriqué par du code (`tools/music/` : `python3 -B tools/music/build.py`, avec numpy et ffmpeg), [détails](docs/13-musique-et-bruitages.md)
- **Graphismes :** Pixel art isométrique, doux et arrondi : décors façon Pop'n TwinBee, personnages façon Chrono Trigger ([direction artistique](docs/12-direction-artistique.md)) ; dessiné et validé dans l'atelier du projet (`tools/pixel-editor/`)

## Contribuer

- **Code / Game design :** Ouvre une Issue ou une Pull Request
- **Graphismes :** Consulte [CONTRIBUTING_ART.md](CONTRIBUTING_ART.md)

## Développement local

1. Installe [Godot 4.3](https://godotengine.org/download)
2. Clone le repo
3. Ouvre `project.godot` dans Godot
4. Lance avec F5

## Tests automatisés

Le dossier `tests/` contient les recettes automatisées : chaque fichier `test_*.gd` lance une vraie partie, joue des clics et des ordres, et vérifie le résultat. Elles tournent à chaque Pull Request (GitHub Actions) et peuvent se lancer à la main :

```
godot --headless --import
godot --headless res://tests/run_tests.tscn
```

Le bilan s'affiche à la fin (`TESTS OK` ou `TESTS EN ÉCHEC`). Sur GitHub, la batterie tourne deux fois : à pleine vitesse, puis en imitant un appareil lent (`--max-fps 20`), car un jeu peut se comporter autrement avec peu d'images par seconde. Pour un seul fichier : `-- --only=NOM` (par exemple `--only=upkeep`). Pour aller plus vite, `tests/run_parallel.sh` lance un Godot par fichier, six à la fois, comme la CI. Pour obtenir des captures d'écran, lancer sans `--headless` et ajouter `-- --shots=/un/dossier`. Le dossier `tests/` n'est pas inclus dans le jeu publié.

## Déploiement

Chaque push sur `main` déclenche automatiquement l'export HTML5 et le déploiement sur GitHub Pages via GitHub Actions.

---

*Projet open source — contributions bienvenues*
