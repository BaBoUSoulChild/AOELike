# 9. L'interface et les récits

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

## 9.1 Écran titre
🟢 En jeu.

- 🟢 Le titre « Edge of Empire » (#153, aussi le nom de l'onglet), la phrase « Un village à faire grandir, un monde à affronter », et dessous « Pensé pour l'ordinateur · téléphone et tablette en bêta » (la mention technique « Godot 4.3 · HTML5 · GitHub Pages » a disparu).

- 🟢 Tout en haut, quand une partie est enregistrée (#152) : **Continuer**, et dessous une ligne qui la résume (« Partie en cours : Survie · Mois 2 · An 1 · 7 habitants »). Une sauvegarde d'une ancienne version n'a pas de « Continuer » : une phrase orangée dit qu'elle ne peut pas être reprise. Voir [La sauvegarde](#la-sauvegarde-152).
- 🟢 Au-dessus de « Jouer », le choix du mode (#145, #80) : cinq boutons sur deux lignes, **Histoire** (demande du PO du 22/12), **Survie**, **Conquête**, **Village paisible** et **Cataclysme** (demande du PO du 20/12), et une phrase qui explique le mode choisi (`resources/modes.cfg`). Le choix est gardé d'une partie à l'autre.
- Un bouton « Jouer », plein et doré : c'est le bouton principal (#178). Au tout premier lancement, c'est « Apprendre à jouer » qui est plein et doré, et « Jouer » seulement encadré.
- 🟢 Sous « Jouer », le bouton « Apprendre à jouer » lance le tutoriel (#149, voir [Le tutoriel](#le-tutoriel-149)). Au tout premier lancement, une phrase dorée le propose (« Première partie ? … ») et le bouton est encadré d'or ; c'est retenu (`Settings.tutorial_offered`), le bouton reste ensuite comme les autres.
- Un bouton « Encyclopédie », juste dessous : l'encyclopédie du jeu, lisible en entier sans jouer (#84, voir [L'encyclopédie](#lencyclopédie-84)).
- Un bouton « Réglages », juste dessous : il ouvre une petite fenêtre avec le choix de la narration (voir [Réglages du menu](#réglages-du-menu)). Le choix est gardé dans le navigateur, d'une partie à l'autre (#82). Échap ou « Fermer » la referme (#187).
- Sur mobile, le premier toucher passe le navigateur en plein écran.
- 🟢 Pendant le chargement (#177) : un écran aux couleurs du jeu (fond sombre, titre « Edge of Empire », la phrase du jeu, barre de chargement dorée, en français), à la place de l'écran blanc et du logo Godot (`web/shell.html`).

## 9.2 Écran de jeu aujourd'hui
🟢 En jeu.

| Élément | Contenu |
|---|---|
| Bandeau des ressources | En haut à gauche : bois, pierre (#70), or, nourriture (#52), population et places (« 3/10 », puis « 12/15 » avec des maisons, #90). Icônes de 64 × 64 affichées à 32 × 32, avec une bulle d'aide au survol. |
| Bouton Menu | En bas à gauche : ouvre le menu de la partie, au centre de l'écran : la vitesse de jeu (#57), l'interrupteur « Ambiance » et son intensité (#51), les volumes de la musique, des bruitages et de la nature (#59), puis « Reprendre » ou « Quitter la partie » (retour à l'écran titre). Le menu ouvert met le jeu en pause ; « Reprendre » le relance (#146) 🟢. |
| Jumelles (#147, puis demande du PO du 19/12) | Au bout du bandeau des ressources : les jumelles et le nombre total de personnages du village (depuis le 21/12 ; avant, celui des inactifs) ; un clic déroule une ligne par métier pour retrouver ses personnages. Voir [Les jumelles](#les-jumelles--retrouver-ses-personnages). 🟢 |
| Bouton « Pause » (#146) | En bas à gauche, à droite du bouton Menu, à la souris comme au doigt : met le jeu en pause et devient « ▶ Reprendre ». Voir [La pause](#la-pause-146). 🟢 |
| Bouton « Alarme » (#60) | À droite de « Pause », seulement quand les apocalypses peuvent arriver (Survie, Conquête et Village paisible, réglage autre que « Jamais ») : tout le village court à l'abri le plus proche, sinon à la Maison commune ; le bouton devient « Fin d'alerte », qui renvoie chacun à sa tâche. Il passe sous les panneaux (encyclopédie, chronique, menus). 🟢 |
| Horloge (#57) | En haut à droite, sous les boutons : un petit cadran où le soleil, puis la lune, avancent d'un bord à l'autre, et la saison avec la date (« Printemps · Mois 3 · An 1 », #72, #175 ; depuis le calendrier rapide, une journée fait un mois, de 5 minutes en vitesse normale). Au survol, le jour du mois et l'heure (« Jour 2 du mois · 14 h 05 » ; midi au tiers de la journée, la nuit tombe à 20 h). À droite de la date, l'icône du temps qu'il fait (#58), avec son nom au survol. Les toasts passent dessous. |
| Bouton plein écran | En haut à droite : « ⛶ Plein écran » / « ✕ Fenêtré ». |
| Bouton « Chronique » | En haut à droite, à gauche du bouton plein écran : ouvre la chronique (#82, voir [Le narrateur](#le-narrateur-82)). |
| Bouton « Encyclopédie » | En haut à droite, à gauche du bouton « Chronique » : ouvre l'encyclopédie, la partie en pause (#84, voir [L'encyclopédie](#lencyclopédie-84)). |
| Encadré du narrateur | En bas au centre, juste au-dessus de la zone d'instructions, entre les fiches de gauche et la mini-carte ; en haut s'il n'y a pas de place (#82, #150, voir [Le narrateur](#le-narrateur-82)). |
| Bouton « Produire villageois (50 nourriture) » (#148) | Sous le bandeau, visible quand la Maison commune est sélectionnée, avec le portrait du villageois (64 × 64) en icône. Pendant la production, une barre jaune se remplit en bas du bouton et une pastille donne la file (« ×2 ») (#61). |
| Bouton « Produire artisan (50 bois et 25 or) » | Juste sous le précédent, avec le portrait de l'artisan (#54). Chaque bouton a sa pastille (le nombre de sa classe dans la file) ; la barre avance sur le bouton de la classe en cours de production. |
| Boutons « Produire soldat (40 nourriture et 20 or) » et « Produire chevalier (60 nourriture et 75 or) » | Sous la fiche de la caserne (#46) ou de l'écurie (#47) sélectionnée, terminée et debout, avec le portrait du soldat (#46). Chaque bâtiment affiche les boutons des classes qu'il produit (clé `produit` de `resources/batiments.cfg`), en colonne sous sa fiche. |
| Menu « Construire » (#53) | À gauche, sous le bandeau, quand des humains dont c'est le métier sont sélectionnés (villageois, artisans, #162) ; pour un soldat ou un chevalier, sous « Autres tâches ▸ », titré « Construire (autre métier) » 🟢 : un bouton par bâtiment et par matériau, avec son coût (« Maison en bois · 30 bois », « Maison en pierre · 15 bois et 25 pierre », #70), grisé si le village ne peut pas payer. |
| Fantôme de placement (#53) | Pendant la pose : un losange vert ou rouge à la taille de l'emprise, avec les fondations en transparence. Au doigt, deux gros boutons (60 pixels de haut) en bas au centre, au-dessus de la barre d'aide et à gauche de la mini-carte : « ✓ Poser » en vert et « ✕ Annuler » en rouge sourd, à contour crème. « Poser » est grisé tant que l'emplacement est refusé (#207). |
| Panneau du bâtiment (#53) | En haut à gauche, quand un bâtiment ou un chantier est sélectionné et aucun villageois : son nom (« Chantier : la maison »), PV, état, avancement, bâtisseurs, fondations, file de production. Pour un chantier, le bouton « Annuler le chantier ». Pour un bâtiment usé, le bouton « Entretenir (3 bois) » (#155). Le marché : le cours de chaque ressource, sa flèche et sa courbe, les échanges et les impôts (#87) ; quand le marchand est là, l'état du bâtiment laisse la place à ses affaires. |
| Fiche du personnage | Un bouton ✕ en haut à droite désélectionne (#120). Au doigt (décisions 87 et 88, 20/12) : une nouvelle sélection s'affiche en entier ; tant que la fiche est ouverte, un tap sur la carte, même sur un personnage, la ferme seulement (elle se réduit à sa ligne de titre, le menu « Construire » se cache) et la sélection reste ; le tap suivant donne l'ordre, puis la sélection se vide et l'anneau du personnage s'efface doucement (0,7 s) pour confirmer l'ordre. Pendant la pose d'un chantier, la sélection reste ; le chantier posé, elle se vide. Une question « pas son métier » en attente garde la sélection. Le bouton ▸ déroule la fiche, ▾ la réduit  ; après la multi-sélection (OK), la fiche du groupe s'ouvre de même ; rien ne change à la souris (#158, #159). Pour un groupe : son nombre et le nombre par classe, « 3 personnages · 2 villageois · 1 soldat » (#121). Sous le bandeau, quand un seul personnage est sélectionné : son humeur en petit visage, son prénom et sa classe (« Tanguy Villageois », #83), puis, depuis l'audit de la V1 (#173), une fiche courte : PV, tâche en cours en mots (« coupe du bois », « mine », « récolte », « bâtit », « se repose », « combat », « attend ») et humeur ; le bouton « Détails ▸ » montre toutes les caractéristiques (attaque, défense, construction, intelligence, récolte, endurance, vitesse, portée, cadence, vision, potentiel, courage) (#62), « Moins de détails ▴ » les range ; le choix est gardé (`Settings.sheet_detailed`, courte par défaut). L'âge se compte en jours le premier mois (« 0 jour », « 2 jours »). Tâches selon la classe (demande du PO, 17/12, #162) 🟢 : la fiche met en avant les tâches principales de la sélection (clé `taches` de `resources/classes.cfg` : villageois et artisan construisent, soldat et chevalier s'entraînent) ; les autres passent sous « Autres tâches ▸ » (« ▴ » les range), qui se referme à une nouvelle sélection. Un groupe mêlé a les tâches principales de chacune de ses classes. « Mettre à la retraite » reste toujours visible. Tous les humains savent tout faire ; depuis le sprint 18 (décision 76), un clic droit qui donne une tâche hors du métier (récolter pour un artisan, un soldat ou un chevalier, qui n'ont pas `recolter` ; bâtir ou réparer pour un soldat ou un chevalier) demande d'abord « Oui, quand même » ou « Non » ; dans un groupe mêlé, ceux dont c'est le métier partent tout de suite. |
| Zone d'instructions | En bas, à droite des boutons Menu et Pause (voir ci-dessous). |
| Toasts | En haut à droite, sous l'horloge (voir ci-dessous). |
| Rectangle de sélection | Cadre bleu clair quand on glisse avec le bouton gauche. |
| Bulles | Au-dessus de la tête des personnages qui parlent (#83, voir [Les bulles](#les-bulles-des-personnages-83)). |

### Le tutoriel (#149)
🟢 En jeu (sprint 17).

- Mode `tutoriel` de la partie, lancé par « Apprendre à jouer » (`Settings.tutorial_requested`, pas gardé). Ni meutes, ni gibier, ni arrivées d'animaux la nuit, ni vagues, ni objectif ; 70 or et 100 bois en plus au départ pour la caserne et le soldat (`resources/tutoriel.cfg`, clé `or`).
- Six étapes (`resources/tutoriel.cfg`), validées toutes seules, revues 4 fois par seconde : **cueillir des baies** (un villageois part cueillir ou cueille), **produire un villageois** (un villageois commandé ou sorti), **couper du bois** (un villageois part couper ou coupe), **bâtir une maison** (une maison terminée), **bâtir une caserne** (une caserne terminée), **former un soldat** (un soldat sorti).
- Le cadre, en haut à droite sous l'horloge, par-dessus les panneaux (les toasts passent dessous ; il s'efface derrière l'encyclopédie, la chronique, le menu et l'écran de fin) : la progression (« 3 / 6 »), le titre de l'étape, une phrase courte (à la souris ou au doigt), « Passer l'étape » et « Quitter le tutoriel ». Toast « Étape réussie : … » à chaque étape.
- Ce qu'il faut toucher (`TutorialPointer`) : une flèche rouge bordée d'or, en pixel art (`tools/pixel-art/make_tutorial_arrow.py`), qui rebondit au-dessus de l'objet de la carte (un villageois si rien n'est sélectionné, puis le buisson ou l'arbre le plus proche, la Maison commune, le chantier sans bâtisseur, la caserne), ou un cadre doré qui pulse autour du bouton (« Produire villageois », « Maison » ou « Caserne » du menu Construire, « Produire soldat »).
- La flèche se pose en haut du dessin de l'objet, sans ses bords transparents (dans le feuillage pour un grand arbre, sur le mur pour la Maison commune). Sa pointe, là où l'on clique, n'est jamais sous l'interface (mini-carte et son bouton « Carte ▾ », fiches, menu Construire, narrateur, cadre du tutoriel, bandeau des ressources, barre d'aide) ; la flèche passe par-dessus les panneaux. On préfère un buisson, un arbre ou un villageois qu'on voit ; un buisson caché derrière le feuillage d'un arbre est écarté ; un bâtiment à moitié caché est montré sur un morceau de mur visible ; rien de visible, la vue se déplace une fois (par objet et par étape) pour poser la pointe dans le coin libre le plus proche du centre ; aucun coin libre, la vue ne bouge pas. La cible est revue 4 fois par seconde, et tout de suite quand la sélection change.
- Plus court depuis l'audit de la V1 (#169) : 100 bois en plus au départ (clé `bois`), assez pour la maison puis la caserne sans repartir couper ; les chantiers du tutoriel avancent 3 fois plus vite (clé `chantier`) et le cadre affiche leur avancement (« Chantier : 40 % », clé `avancement`). La consigne de la maison demande « un autre villageois », pour que celui qui coupe continue.
- Trop cher pour l'instant (si le joueur a dépensé son bois ailleurs) : la consigne ajoute « Il manque encore 55 bois : … » (`resources/tutoriel.cfg`, clé `manque`) et la flèche montre un arbre au lieu du bouton grisé.
- Le narrateur ne parle que de l'étape en cours (`narrateur.tutoriel_<étape>` de `recits.cfg`) : `Game.narrate` laisse passer les seuls événements `tutoriel_…` tant que le tutoriel est actif.
- Quitté, la partie continue sans guide et le narrateur reparle. Fini, l'écran de fin le salue (« Mode : Apprendre à jouer ») ; « Rejouer cette carte » relance le tutoriel sur la même carte (`Game.prepare_replay`).
- Code : `Tutorial` (`scenes/ui/tutorial.gd`), `TutorialPointer` (`scenes/ui/tutorial_pointer.gd`), `Game._build_tutorial` ; tests : `test_tutorial`, `test_tutorial_quit`, `test_tutorial_screen` (écran de navigateur 1280 × 720).

### La pause (#146)
🟢 En jeu (sprint 17).

- La touche **P**, la touche **Échap** ou le bouton « Pause » arrêtent le jeu ; la même touche, ou « ▶ Reprendre », le relance. Ouvrir le menu de la partie met aussi le jeu en pause ; le refermer (« Reprendre », P ou Échap) le relance.
- Un bandeau « Pause » bien visible en haut au centre, sous l'objectif, rappelle comment reprendre (« P ou Échap : reprendre », ou au doigt « Touchez « Reprendre » pour relancer le jeu »). Il passe par-dessus les fiches, le menu Construire et le cadre du tutoriel, et s'efface derrière l'encyclopédie et la chronique ; il n'apparaît pas quand le menu est ouvert (le menu le dit déjà), ni sur l'écran de fin.
- Pendant la pause, rien ne bouge : personnages, production, calendrier, météo, vagues (`get_tree().paused`). La vitesse de jeu (#57) garde son réglage.
- On peut lire l'encyclopédie et la chronique (leurs boutons restent actifs), pas donner d'ordre : la carte ne reçoit plus ni clic ni tap, la caméra attend.
- Échap ferme d'abord l'encyclopédie ou la chronique ouverte, et annule la pose d'un chantier, sans mettre en pause.
- L'encyclopédie et la chronique arrêtaient déjà le jeu pendant la lecture (#82, #84) ; refermées, la pause de la joueuse reste en place.
- Code : `PauseBanner` (`scenes/ui/pause_banner.gd`), `game.set_paused`, `toggle_pause`, `is_paused` ; tests : `test_pause`.

### Les villageois inactifs (#147)
🟢 En jeu (sprint 17).

- Un villageois ou un artisan est **inactif** quand il n'a aucun ordre (ni récolte, ni chantier, ni réparation, ni déplacement), ne se repose pas, ne se bat pas, n'est pas à l'abri, depuis 2 secondes (un récolteur qui passe d'un arbre au suivant ne fait pas clignoter le compte). Les soldats et les chevaliers ne comptent pas.
- La ligne « Inactifs » de la liste des jumelles montre leur nombre (grisée à 0). Le compte est revu 4 fois par seconde. Jusqu'au 19/12, c'était un bouton au portrait du villageois ; jusqu'au 21/12, le chiffre des jumelles était celui des inactifs.
- La ligne « Inactifs » de la liste des jumelles, ou la touche **virgule** : le prochain inactif est sélectionné, seul, et la vue se centre sur lui. Les clics suivants passent au suivant, puis reviennent au premier.
- Narrateur `villageois_inactif` : la première fois qu'un villageois reste sans rien faire, passé les 30 premières secondes (au départ, tous attendent).
- Code : `game.idle_villagers`, `idle_count`, `select_next_idle`, `Unit.is_idle` ; tests : `test_idle`.

### Les jumelles : retrouver ses personnages
🟢 En jeu (demande du PO du 19/12 : « dur de trouver mon artisan » quand le village a beaucoup de métiers).

- Le bouton jumelles remplace le bouton au portrait du villageois, au bout du bandeau des ressources. Son chiffre est le **nombre total de personnages** du village, tous métiers confondus, à l'abri compris (demande du PO du 21/12 : « la jumelle dit 0 alors qu'il y a 2 villageois ») ; les inactifs gardent leur ligne en tête de la liste, et l'info-bulle donne les deux nombres. Suggestion du PO, pas prioritaire : un bouton à part, au doigt qui pointe, pour les inactifs.
- Un clic ou un tap déroule juste en dessous une ligne par métier, avec son portrait et son nombre : **Inactifs**, **Villageois**, **Artisans**, **Soldats**, **Archers**, **Chevaliers**. Une ligne à 0 reste là, grisée, pour que la liste ne saute pas.
- Un clic sur une ligne : le personnage suivant de ce métier (vivant, du village) est sélectionné, seul, et la vue glisse jusqu'à lui en 0,6 s. Les clics suivants passent au suivant, puis reviennent au premier. Un personnage à l'abri (maison, grotte, hôpital) ne se sélectionne pas (#142) : il est sauté, sauf s'il erre dans une ruine (voir [05](05-batiments.md), « À l'abri dans une ruine »).
- La liste reste ouverte pour défiler ; un nouveau clic sur les jumelles, ou **Échap** (sans mettre en pause), la replie. La touche virgule fait comme la ligne « Inactifs ».
- Dessin : `assets/shared/ui/icon_binoculars.png`, 32 × 32, au nouveau style (palette « Pop'n soir » de la [direction artistique](12-direction-artistique.md)), tiré par `tools/pixel-art/make_binoculars.py`. Les lignes reprennent les portraits des métiers : ils suivront leur redessin.
- Code : `game.set_scout_open`, `is_scout_open`, `units_of_class`, `scout_total`, `select_next_of_class`, `SCOUT_CLASSES` ; tests : `test_binoculars`, `test_idle`.

### Les icônes d'action (#151)
🟢 En jeu depuis le sprint 18 (`scenes/world/action_icons.gd`, dessins `tools/pixel-art/make_action_icons.py` 🟡 brouillons).
- Au-dessus de chacun de vos humains, une pastille crème bordée de bois rosé porte l'icône de ce qu'il fait (`Human.activity()`). Depuis le 19/12/2026 (choix du PO), elle montre ce qu'il vise et non son outil : planches (`bois`), briques de pierre (`pierre`), pépites (`or`), blocs bleutés (`metal`, le métal céleste, 22/12), panier (`baies`), poisson (`poisson`, #224), gerbe (`ble`, un champ), cuisse de gibier (`viande` : chasse, ou viande d'une bête abattue), charpente (`chantier`), maison rapiécée (`reparation` : réparer, entretenir), écu fendu (`ennemi`), mur en feu (`siege` : attaque d'un bâtiment), mannequin de paille (`entrainement`), zzz sous la lune (`repos`). Rien pour un humain sans ordre ou qui marche. La tâche de la fiche courte suit la même clé (`SelectionPanel.TASK_WORDS` : « taille la pierre », « moissonne », « chasse », « répare »…).
- Même taille à l'écran à tous les zooms (pastille de 12 pixels de rayon, icône de 18 × 18 montrée à l'échelle 1, `tools/pixel-art/make_action_icons_v2.py`) ; en vue de loin, en haut à droite du médaillon du personnage.
- Réglage « Icônes » (écran titre) ou « Icônes d'action » (menu de la partie) pour les cacher.
- Article de l'encyclopédie : « Les icônes d'action ».

### La sauvegarde (#152)
🟢 En jeu depuis le sprint 18 (`scripts/save_game.gd`, `SaveGame`).
- Une seule partie enregistrée, dans le navigateur (`user://partie.json`, gardé par le navigateur dans la version web), au format JSON, avec un numéro de version (`SaveGame.VERSION`).
- Enregistrée toutes les 60 secondes (temps réel, hors pause 🟡), au retour à l'écran titre (« Quitter la partie »), quand l'onglet est caché ou fermé (`visibilitychange`, `pagehide`), et à la fermeture de la fenêtre sur ordinateur. Rien pendant le tutoriel ; effacée à la victoire ou à la défaite.
- « Jouer » ou « Apprendre à jouer » avec une partie enregistrée : une fenêtre demande « Nouvelle partie » ou « Annuler » ; une nouvelle partie efface l'ancienne. La fenêtre a la taille de son texte, sans vide dessous (#188), et suit la charte : parchemin, cadre de bois, titre d'or. Échap l'annule.
- Une sauvegarde d'une autre version est ignorée proprement : pas de « Continuer », un message à l'écran titre ; la prochaine partie la remplace.
- Gardé : graine, mode, difficulté, climat ; calendrier, météo, temps de jeu ; réserves, bilan, renouvellement automatique ; cours du marché, marchand et impôts (#87) ; caméra ; chaque arbre, rocher et buisson (ce qu'il en reste, vidé ou non) ; bâtiments (chantier et travail fait, PV, entretien, fondations, reprise, file de production, champ d'une ferme) ; humains du joueur (classe, prénom, fille ou garçon, fiche et entraînement, âge, expérience, fatigue, santé, faim, PV, position, charge portée, récolte, chantier ou réparation en cours) ; vagues (temps, vague suivante, pillards en marche avec leurs PV) ; meutes (sangliers vivants, place, PV) et gibier ; ce que le narrateur a déjà expliqué.
- Repart de zéro 🟡 : humeurs, chronique, bulles, toasts, carcasses, ruines, animaux nés ou arrivés en cours de partie dans une meute au-delà de sa taille de départ.
- La carte est refaite à partir de la graine, puis chaque ressource est remise à sa tuile : une carte tirée sur un autre écran (la zone libre sous l'interface change) se recale.
- Article de l'encyclopédie : « La sauvegarde ». Tests : `test_save`.

### Zone d'instructions (#61)
🟢 En jeu.

- Une ligne discrète en bas de l'écran, réservée aux commandes. Son texte suit la sélection, et la souris ou le doigt : on passe aux instructions au doigt dès qu'on touche l'écran, et on revient à la souris au premier clic.
- Aucun événement ne l'efface.
- Le bouton « ? », à sa gauche, la replie et la déplie.
- Trop longue pour l'écran, la ligne passe à la ligne et son cadre prend toute la largeur, au lieu de sortir à droite (recette du sprint 14).

| Sélection | À la souris | Au doigt |
|---|---|---|
| Rien | « Clic : sélectionner · Glisser : rectangle (Maj : ajouter) · Double-clic : même classe · ZQSD : caméra · Molette : zoom » | « Tap : sélectionner · Appui long : multi-sélection · Glisser : caméra · Pincer : zoom » |
| Un personnage | « Villageois · Clic droit : récolter, bâtir, attaquer, déposer ou déplacer · Ctrl+clic : ajouter ou retirer · Clic dans le vide : désélectionner » (#121). Le nom suit la sélection (#54) : « Villageoise », « Artisan », « 3 villageois », « 2 artisans », « 3 soldats » (#46), « 4 personnages » quand les classes se mêlent Fiche ouverte : « Villageois · Choisissez une action, ou tapez la carte pour fermer la fiche · ✕ : désélectionner » (20/12) ; fiche fermée : « Villageois · Tap : récolter, bâtir, attaquer, déposer ou déplacer · Tap sur un autre : le sélectionner · ✕ : désélectionner » (#120) |
| Plusieurs villageois | Même chose, avec leur nombre : « 4 villageois · … » | Même chose, avec leur nombre |
| Mode Multi-sélection (#121) | — | « Multi-sélection · 3 personnages · Tap sur un personnage : l'ajouter ou le retirer · OK : donner un ordre au groupe · ✕ : tout désélectionner » |
| Maison commune | « Maison commune · Produire : un villageois pour 50 nourriture, un artisan pour 50 bois et 25 or · Clic ailleurs : désélectionner » | Même chose, avec « Tap ailleurs » |
| Pose d'un bâtiment (#53) | « Maison en bois (30 bois) · Clic : poser le chantier · Clic droit ou Échap : annuler » | « Maison en bois (30 bois) · Tap : choisir l'emplacement · ✓ Poser · ✕ Annuler » ; emplacement refusé : « … · Emplacement occupé : tapez ailleurs · ✕ Annuler » (#207) |
| Un chantier (#53) | « Chantier : la maison · Villageois sélectionnés, clic droit dessus : bâtir · Annuler : rend 60 % du prix » | Même chose, avec « tap dessus » |
| Un bâtiment qui produit (#46) | « Caserne · Produire : un soldat pour 40 nourriture et 20 or · Clic ailleurs : désélectionner » | Même chose, avec « Tap ailleurs » |
| Un autre bâtiment | « Maison · Clic ailleurs : désélectionner » ; en ruine : « Maison en ruine · … » | Même chose, avec « Tap ailleurs » |

### Toasts (#61)
🟢 En jeu.

- Une pile de petites bulles en haut à droite. Chaque toast glisse depuis la droite, reste **30 secondes de jeu**, puis s'efface en fondu d'une seconde. Le plus récent est en haut.
- Au plus **5 toasts** à la fois : le plus ancien part en premier. Pendant le tutoriel, au plus **3** (#170).
- Un toast posé sur la flèche du tutoriel s'efface presque (opacité 0,12) et laisse passer les clics, tant que la flèche est dessous (#170). Les textes du narrateur du tutoriel se remplacent l'un l'autre au lieu de s'empiler (clé `remplace` de `recits.cfg`).
- Un message identique à un toast encore affiché le regroupe (« +30 bois déposé ×4 »), le remet en haut et relance ses 30 secondes.
- Un texte trop long passe à la ligne : le toast garde sa largeur et grandit en hauteur, rien n'est coupé 🟢 (#115).
- Un clic ou un tap ferme le toast. S'il désigne un endroit (une alerte, un nouveau villageois, les baies du départ), la caméra y glisse d'abord en 0,6 seconde (#171) ; la touche virgule (villageois inactif suivant) et le tutoriel glissent de même ; un clic sur la mini-carte reste instantané.
- Le jeu n'a qu'une seule porte d'entrée pour les toasts : chaque nouveau système l'utilise.

| Catégorie | Couleur, icône | Messages aujourd'hui |
|---|---|---|
| Récolte | Vert, icône de la ressource | « +30 bois déposé », « +30 pierre déposée » (#70), « +20 or déposé »… |
| Production | Bleu, portrait | la classe puis le prénom, avec le portrait : « Nouveau villageois : Erwan », « Nouvelle artisane : Nolwenn » (#54, décision 22, #117), « Nouveau soldat : Yann » (#46), « Nouvelle chevalière : Klervi » (#47) (un clic mène à lui), « La caserne est terminée » (#46), « L'écurie est terminée » (#47), « La maison est terminée : +5 places » (#90), « Chantier annulé : 18 bois rendus » (#53) |
| Alerte | Rouge, « ! » | « Un villageois est attaqué » (au plus un toutes les 10 s, #39 ; « Une soldate est attaquée », « Un chevalier est attaqué » : la classe de l'attaqué, sprint 11), le prénom du mort, accordé : « Nolwenn est morte », « Erwan est mort » (décision 22, #117 ; avant le sprint « Confort », la classe : « Un soldat est mort »), « La Maison commune est en feu » (#45), « La Maison commune est détruite » (#38), « La maison est en feu », « La maison est détruite : −5 places » (#53, #90), « La maison menace de s'effondrer », « La maison va s'effondrer : écartez-vous ! » (#55). Un clic mène à l'endroit |
| Refus | Orange, « × » | « Pas assez de bois (50 nécessaires) », « Population maximum : construisez une maison », « Population maximum atteinte (50) » (#90), « La Maison commune est en ruine », « Ressource épuisée » (clic droit sur une souche ou une mine vide : aucun ordre n'est donné), « Emplacement occupé » (#53) |
| Le monde (#57, #58, #72) | Violet, icône du ciel | « La nuit tombe » (la lune) ; la saison qui arrive : « Le printemps revient », « L'été arrive », « L'automne arrive », « L'hiver arrive » ; le temps qui change : « Le soleil revient », « Le ciel se couvre », « Le vent se lève », « Le brouillard tombe », « Il pleut », « L'orage éclate », « Il neige », « La canicule s'installe » ; « La foudre frappe un arbre ». En alerte (rouge) : « La foudre frappe la maison » |

Les messages qui ne faisaient que répéter un ordre ont disparu : « Déplacement vers (x, y) », « Collecte en cours... », « Dépôt à la Maison commune ».

## 9.3 Commandes
🟢 En jeu.

| Action | Souris et clavier | Tactile |
|---|---|---|
| Sélectionner | Clic gauche sur un personnage ou un bâtiment : il remplace la sélection | Tap sur un de ses personnages, même quand un autre est sélectionné (fiche fermée : le premier tap ferme une fiche ouverte, 20/12) : il le remplace et dit comment il va (#120). Un tap qui ne touche personne prend le personnage le plus proche, à 24 pixels de l'écran près |
| Sélection multiple | Glisser avec le bouton gauche (au-delà de 12 pixels) ; avec Maj, les personnages du rectangle s'ajoutent à la sélection (#121) | Mode « Multi-sélection » (#121, voir plus bas) |
| Ajouter ou retirer un personnage (#121) | Ctrl+clic sur lui (Cmd+clic sur Mac) | Dans le mode Multi-sélection : tap sur lui |
| Villageois suivant d'une pile | Nouveau clic au même endroit (à 8 pixels près) : le suivant, du plus en avant au plus en arrière, puis on reboucle (#63) | — |
| Les personnages de la même classe à l'écran | Double-clic sur un personnage (#63 ; même classe et visibles seulement depuis le sprint 18, décision 72) | — |
| Mode Multi-sélection (#121) | — | Appui long (une demi-seconde) sur un personnage : le mode s'ouvre avec lui (ou toute la pile sous le doigt), une courte vibration si le navigateur le permet. Un bandeau en haut : « Multi-sélection · 3 personnages », **Tous à l'écran**, **OK**, **✕**. Chaque tap sur un personnage l'ajoute ou le retire ; un tap ailleurs ne fait rien ; glisser déplace la caméra, pincer zoome. OK ferme le mode et garde la sélection, fiche et menu « Construire » ouverts : un tap sur la carte ferme la fiche, le suivant donne l'ordre à tout le groupe (20/12). ✕ ferme le mode et désélectionne. Le rectangle au doigt n'est pas prévu (décision du PO, 15/12) |
| Désélectionner | Clic gauche dans le vide, ou bouton ✕ de la fiche (#120) | Tap sur un personnage déjà sélectionné, s'il n'est pas caché par l'objet touché, ou bouton ✕ de la fiche (#120). Si d'autres des siens sont sous le doigt, le tap passe au suivant de la pile (#156) |
| Récolter | Clic droit sur un arbre ou un rocher d'or | Tap sur la ressource, avec des villageois sélectionnés |
| Mini-carte (#134) | En bas à droite, au-dessus de la barre d'aide : tout le pays en losange de 240 × 120 pixels, tourné comme la vue. Fond, aux couleurs pastel du décor (nouveau style) : prés, forêts plus sombres, collines plus claires, arbres, rochers d'or (abricot) et de pierre (lilas), baies (framboise), grottes (taupe rosé), dans un cadre prune. Par-dessus, redessinés 5 fois par seconde : bâtiments en bleu (gris en ruine), personnages du joueur en blanc, sangliers en rouge, autres animaux en brun, cadre prune de la vue. Clic (et glissé) : la vue s'y rend ; clic droit avec des villageois sélectionnés : ils y vont. Bouton « Carte » ou touche M : la cacher ou la remontrer (le narrateur rappelle comment). L'encadré du narrateur se pose à côté pour ne pas la couvrir (#150) 🟢 · tailles 🔵 | 300 pixels de large au doigt (jamais plus de 42 % de l'écran) ; toucher et glisser déplace la vue, le doigt posé dessus ne fait pas glisser la carte 🟢 |
| S'abriter dans une grotte (#133) | Clic droit sur une grotte libre, avec des villageois sélectionnés ; clic gauche sur la grotte : sa fiche (habitants, « 2 / 20 personnes » à l'abri, « Faire sortir ») | Tap sur la grotte, avec des villageois sélectionnés ; sans sélection, le tap ouvre sa fiche |
| Pêcher (#224) | Clic droit sur un banc de poissons | Tap sur le banc |
| Bateaux (#223) | Clic gauche sur le bateau : sa fiche. Clic droit : sur l'eau, il y va ; sur un banc, la barque pêche ; sur la terre, il débarque ses passagers ; sur un port, il rentre à quai ; sur un ennemi, le navire de guerre tire | Tap sur le bateau, puis tap sur la cible |
| Monter à bord (#223) | Des personnages sélectionnés, clic droit sur le bateau | Des personnages sélectionnés, tap sur le bateau |
| Construire (#53) | Bouton « Construire », choix du bâtiment, clic sur un emplacement vert ; clic droit ou Échap pour annuler | Bouton, puis tap sur l'emplacement et « ✓ Poser » |
| Bâtir un chantier (#53) | Clic droit sur le chantier | Tap sur le chantier, avec des villageois sélectionnés |
| Tap sur un bâtiment, avec des personnages sélectionnés (#120) | — | L'ordre s'il a un sens, sinon la sélection (décision du PO, 15/12) : un chantier ou des fondations à reprendre → bâtir ; un bâtiment blessé → réparer (l'entretien d'un bâtiment intact se lance depuis sa fiche, décision du PO, 16/12, #155) ; la Maison commune, si l'un d'eux porte une charge → déposer ; sinon (intact, en ruine) → le bâtiment est sélectionné |
| Attaquer | Clic droit sur un animal ou un ennemi : son anneau clignote en rouge (#39) | Tap sur la cible, avec des villageois sélectionnés |
| Se déplacer | Clic droit sur le sol (hors de la carte : ignoré) | Tap sur le sol |
| Déposer la charge | Clic droit sur la Maison commune | Tap sur la Maison commune |
| Déplacer la caméra | ZQSD, WASD ou flèches, 400 px/s (plus vite quand on dézoome) ; ou la souris contre un bord de l'écran (à 8 px près, même vitesse, réglage « Défilement par les bords », actif par défaut, sprint 18) | Glisser un doigt (au-delà de 20 pixels) |
| Zones des meutes (débogage, #43) | F3 : la zone d'alerte (orange) et la laisse (rouge) de chaque meute | — |
| Dégâts à un bâtiment (débogage, #45, #53) | F4 : 100 dégâts au bâtiment sélectionné, sinon à la Maison commune, en attendant l'ennemi | — |
| Le temps (débogage, #57) | F6 : moment suivant de la journée (midi, crépuscule, nuit, aube) ; F8 : un mois plus tard | — |
| La météo (débogage, #58) | F7 : le temps suivant, tout de suite | — |
| Un séisme (débogage, #60, #74) | F2 : un séisme dans 10 secondes, avec ses signes, près du village 🟢 | — |
| Fluidité (débogage, #51, #130) | F9 : affiche ou cache les images par seconde et l'objectif (60 sur ordinateur, 30 sur mobile), en vert si le budget est tenu, orange au-dessus de 30, rouge en dessous ; au centre, sous l'objectif de la partie (sprint 18) 🟢 | — |
| Zoomer | Molette : de 0,2 à 2,5 (#128) ; chaque cran multiplie ou divise le zoom par 1,15. La partie démarre au zoom 0,45, centrée sur la Maison commune, pour voir le village et ses abords (0,5 à la recette du sprint 14, 0,7 au sprint 18, 0,45 depuis l'audit de la V1, #166 🔵 validé par le PO) | Pincer |

- La caméra démarre sur la Maison commune. Elle ne sort pas de la carte de plus de 200 pixels.
- **Vue de loin** 🟢 (#128) : au plus loin (0,2), on voit environ 210 × 120 m sur un écran de 1280 × 720. Sous le zoom 0,3 (recette du sprint 14 ; le jeu démarre à 0,45), chaque humain montre sa tête (choix du PO du 19/12/2026) : son buste vu de face, sans outil, tiré de son dessin en jeu (`tools/pixel-art/make_far_heads.py`, images `far_<qui>.png` de 28 × 38 à l'échelle 1), dans un médaillon crème bordé de la couleur de son camp : bleu pour les siens (plus clair s'il est sélectionné), rouge pour l'ennemi ; le pillard a la tête du soldat ; le chevalier porte un plumet rouge sur son casque, qui dépasse du médaillon, pour ne pas être pris pour un soldat (demande du PO du 19/12). Les médaillons sont dessinés du haut de l'écran vers le bas, le plus proche devant. Les animaux aussi (demande du PO) : leur tête de profil (sanglier, cerf, lapin, et leurs petits, `LodLayer.YOUNG_HEADS` ; le lapin, trop petit, montré × 2), dans un médaillon brun pour le gibier, rouge pour les sangliers. Une pastille de couleur bordée de prune reste pour qui n'a pas de tête dessinée. Les rochers d'or, les carrières et les buissons de baies ont leur icône ; les arbres et les bâtiments, assez grands, restent dessinés 🟢. Bâtiments simplifiés au loin : pas nécessaires à 0,2, à revoir avec la grande carte 🟡.
- **Transparence** 🟢 (#128) : un arbre ou un bâtiment dessiné devant un des personnages du joueur s'efface en partie (opacité 0,45), en fondu, et redevient opaque quand plus personne n'est derrière. Au clic et au doigt, un dessin transparent ne cache plus rien : un personnage vu au travers se sélectionne, et un tap sur le bâtiment à côté des personnages sélectionne le bâtiment (#141). Un arbre ou un bâtiment opaque cache toujours ce qui est derrière lui.
- **Silhouette** 🟢 (#168) : un personnage caché par un arbre ou un bâtiment est redessiné par-dessus en silhouette de couleur unie (bleue pour les siens, rouge pour l'ennemi, opacité 0,6), en plus de la transparence : on le retrouve même derrière un grand feuillage.
- **La sélection reste visible** 🟢 (#144) : quand une nouvelle sélection est cachée par sa fiche ou le menu « Construire », la caméra glisse à l'horizontale pour la montrer dans le tiers droit de l'écran (décision du PO, 16/12). Déjà visible, rien ne bouge ; le glissement s'arrête dès que le joueur reprend la caméra ; rien en mode multi-sélection.
- **Zoom sur le personnage choisi** 🟢 (demande du PO, 21/12, décision 93) : un personnage choisi seul d'un clic ou d'un tap ouvre sa fiche, et la caméra zoome à fond sur lui (zoom 2,5, en 0,4 s) en le plaçant au milieu de la place qui reste à droite de la fiche et du menu « Construire ». Un nouveau clic sur lui recommence. Pendant le zoom, il fait **coucou de la main** face à la caméra (1,3 s), et sa réplique « comment il va » (`bulles.etat`), dite au clic, reste affichée le temps du zoom en plus de son temps de lecture. Le chevalier, sans dessin du coucou, fait de petits sauts. Il **babille** en même temps d'une petite voix aiguë, une syllabe par geste de la main (bruitage « babil », 22/12). Le coucou fini, la vue **revient aussitôt à son zoom d'avant** en 0,5 s, le personnage toujours au milieu de la place libre (22/12) : moins de 2 s en tout, pour repérer le personnage sans gêner le jeu (accéléré à la demande du PO, 22/12) ; un nouveau clic pendant ce temps revient au zoom d'avant le premier. Ni le rectangle, ni le double-clic, ni Ctrl+clic, ni la multi-sélection, ni les jumelles ne zooment ; glisser, la molette ou le clavier arrêtent le zoom. Le glissement horizontal ci-dessus reste pour les autres sélections (le tap qui passe au suivant d'une pile, par exemple).
- **Un personnage à l'abri ne se sélectionne pas** 🟢 (#142) : au repos dans une maison, à l'abri à la Maison commune ou dans une grotte, il est invisible : ni le clic, ni le tap, ni le rectangle, ni le double-clic, ni « Tous à l'écran » ne le prennent. Un tap devant la maison sélectionne la maison.
- **À la souris** 🟢 (#166) : un clic prend aussi un personnage à 24 pixels d'écran près (zone de clic agrandie quand on dézoome).
- **Au doigt** 🟢 : un tap prend le personnage du joueur le plus proche à 24 pixels près (#120) ; un animal se touche dans un carré d'au moins 44 pixels d'écran (#127).

- **Menu « Construire »** : avec les deux bâtiments de la rive (sprint 23), 21 lignes ; quand elles ne tiennent plus à l'écran, les lignes se resserrent (`BuildMenu.set_compact`) avant de passer sur deux colonnes ou à côté de la fiche 🟢.

## 9.4 Ce qui est prévu

### Panneau de sélection
Ce qu'il affichera, ticket par ticket 🟡 :

| Pour un personnage | Pour un bâtiment |
|---|---|
| Prénom 🟢 (#83) | Points de vie 🟢 (#38, #53) |
| Caractéristiques (#62), avec des flèches de hausse ou de baisse (#64) | Matériau, bois ou pierre 🟢 (#70) |
| Barre de vie, barre de fatigue (#38, #65) | Fondations 🟢 (#53) ; entretien et dégâts subis 🟢 (#55) |
| Âge, potentiel en étoiles, mention « âgé » ou « trop vieux pour travailler » (#64, #89) | File de production 🟢 (#53, #61) |
| Santé, par un cœur (#68) | |
| Humeur, par un petit visage 🟢 (#83) | |
| Tempérament : « courageux » en vert, « peureux » en orange 🟢 (#39) | |
| Boutons : s'entraîner (#66), mettre à la retraite (#89) | |

### Bandeau, plus tard
🔵 Proposé, à régler.

- Compteurs de métal céleste (#77), de pièces (#87). Ceux de la nourriture (#52) et de la pierre (#70) sont en jeu.
- Consommation de nourriture à côté de son compteur (#68).
- L'horloge, la date (#57) et l'icône de la météo (#58) sont en jeu.
- Humeur moyenne du village (#88).
- Boutons « Sonner l'alarme » (#60) et « Renouveler les anciens » (#89).

### Objectif et écran de fin
🟢 En jeu (#79, #145).

- **Objectif**, en haut au centre de l'écran, rafraîchi 4 fois par seconde :
  - Survie : « Survie : vague 2 sur 5 dans 4:12 · 3 ennemis sur la carte » ;
  - Village paisible : « Objectif : 12/20 habitants · 1/3 maisons · 0/1 ferme » ;
  - Conquête (#80) : « Conquête : 2 bâtiments à abattre », puis à la ligne « attaque dans 4:12 · 3 assaillants ».
  - L'objectif tient dans 260 pixels de large et passe à la ligne avant l'horloge (recette du sprint 20).
- **Village paisible** : objectif 20 habitants, 3 maisons et 1 ferme 🔵 (décision 61). Une maison ou une ferme compte terminée et debout ; les habitants sont la population. Chaque partie atteinte est saluée une fois (toast, récit `objectif_partie`) ; tout atteint, c'est la victoire. Pas de vagues ; défaite si la Maison commune tombe (meutes, usure). Dans tous ces modes, défaite aussi quand il ne reste plus un habitant et plus de quoi en faire venir (aucun bâtiment debout qui produise et dont on puisse payer le prix, personne dans une file ; demande du PO du 20/12).
- **Écran de fin**, commun à tous les modes (`EndScreen`) : « Victoire ! » ou « Défaite » (« Le village a disparu » en mode Cataclysme), la raison, puis le bilan : durée, mode (et difficulté), vagues repoussées et ennemis abattus en Survie, bâtiments du camp détruits, attaques sorties et repoussées en Conquête, barques ennemies coulées s'il y en a (#230), habitants, recrues et morts, bâtiments construits, et le dernier grand moment de la chronique. Boutons « Rejouer cette carte » (même graine) et « Écran titre ». Le jeu est en pause derrière.
- **Cataclysme** 🟢 (demande du PO du 20/12, pour tester) : ni vagues, ni camp, ni objectif, ni apocalypse tirée au sort. Après « Alarme », un bouton « Cataclysme » ouvre et ferme le panneau « Déclencher un cataclysme » (`CataclysmPanel`, en bas à gauche, ouvert au départ ; le narrateur l'évite) : le type (un bouton par apocalypse en jeu, le séisme pour l'instant), la force de 1 à 5 (3 par défaut), « Avec ses signes » (10 s avant, coché) et « Déclencher au centre de l'écran ». Un seul à la fois : le bouton est grisé et le panneau compte les secondes jusqu'au choc. Sans objectif, la chute de la Maison commune n'arrête pas la partie ; quand il ne reste plus personne ni moyen d'en faire venir, l'écran de fin « Le village a disparu » propose « Rejouer cette carte » (décision du PO du 20/12).
- Récits `victoire`, `defaite`, `objectif_paisible` ; article d'encyclopédie « Les modes de jeu ».

### Le mode Histoire
🟢 En jeu (demande du PO du 22/12 : « une belle démonstration », « bloquer une graine ou imposer en dur une ville et une nature »). Tout se règle dans `resources/histoire.cfg`.

- **La carte** : toujours la graine 344 ; la mer au sud, une grande forêt à l'est, l'or et la pierre dans le village. Un rectangle est déboisé pour la ville.
- **La ville** : 15 maisons en pierre, caserne, écurie, hôpital, bibliothèque, marché, abri, 2 fermes, 2 camps de mineur, 1 camp de bûcheron, port de pêche et chantier naval ; 12 soldats, 12 archers et 10 chevaliers (dont 4 à bord du navire de guerre) ; 3 barques, 1 transport, 1 navire de guerre ; bûcherons, mineurs, fermiers, cueilleurs, pêcheurs et chercheurs au travail dès la première seconde. 75 habitants, plafond de 120 dans ce mode seulement 🟡.
- **Pas de contretemps** : ni repas, ni usure, ni meutes, ni tempête, ni apocalypse au hasard ; la recherche va 6 fois plus vite 🟡 ; les rochers près des camps contiennent 2 000 unités 🟡.
- **Le héros : Ewen, « le jeune guerrier »** (22/12, décision 104) : brun, tunique blanche, cape rouge, son nom au-dessus de lui. Il découvre la ville et aide tour à tour soldats, pêcheurs, mineurs, savants et artisans, qui l'accueillent et le remercient. Vitesse 8 🟡 ; il ne meurt pas, ne se fatigue pas, et aucune tâche ne lui demande « pas son métier ». Son blason, un lionceau d'or sur champ rouge, est en tête du cadre et sur la bannière plantée là où aller.
- **Les niveaux d'Ewen** (décisions 114 et 116) : huit niveaux, gagnés avec les quêtes et non aux combats. Il débute à peine plus solide qu'un soldat ; sa fiche montre son niveau, et une notification annonce chaque passage. Une partie reprise retrouve la force de sa quête, même une partie d'avant cette règle. Il travaille aussi vite du début à la fin.

| Niveau | Moment de l'histoire | Points de vie | Attaque (sans l'épée du ciel, × 1,3) | |
|---|---|---|---|---|
| 1 | Le début | 60 | 5 | 🟢 |
| 2 | Après l'entraînement avec les soldats | 70 | 6 | 🟢 |
| 3 | Avant l'assaut, l'épée en main | 90 | 8 | 🟢 |
| 4 | La fin du chapitre 2 | 130 | 10 | 🔵 avec ses dernières quêtes |
| 5 | La fin du chapitre 3 | 160 | 11 (3 tant qu'il n'a plus d'épée) | 🔵 |
| 6 | La fin du chapitre 4 | 190 | 12 | 🔵 |
| 7 | La fin du chapitre 5 | 205 | 13 | 🔵 |
| 8 | La fin de l'histoire | 220 | 14 | 🔵 |

- **Dix quêtes au chapitre 1**, puis [le chapitre 2](#le-chapitre-2-de-lhistoire), dans le cadre et avec la flèche du tutoriel (`StoryGuide`). Ce chapitre sert de tutoriel et reste court : six à huit minutes (décision 115). Ewen est sélectionné au début de chacune.
- **La vue recule** (décision 107) : elle montre à la fois Ewen et son but, hors des panneaux, à un zoom de 0,32 à 0,75 🟡, et l'accompagne quand il marche. S'ils sont trop loin l'un de l'autre, elle montre d'abord le but, puis suit Ewen, tourné vers lui. Elle ne se rapproche d'Ewen que quelques secondes : à chaque nouvelle quête et avec « Où est Ewen ? ». Un zoom du joueur est gardé jusqu'à la quête suivante ; déplacer la vue l'arrête.
- **Le coucou** (décision 108) : à chaque nouvelle quête, la vue revient de près sur Ewen, il fait coucou, elle recule autour de lui, puis part vers le but. Environ trois secondes 🟡, plus le temps de lire sa bulle, à toutes les vitesses de jeu. Ewen et sa bulle se placent à côté des panneaux, jamais dessous s'il y a la place.
- **La bannière** (demande du PO du 23/12) : Ewen l'a rejointe quand il est à son pied, à 0,6 tuile 🟡 (2,6 avant) ; elle reste plantée jusque-là. La toucher n'importe où, même en haut du tissu, l'envoie à son pied. Une quête réussie a sa [musique de victoire](13-musique-et-bruitages.md#133-les-sections), 3,8 secondes, vive puis calme.
- Les dix quêtes du chapitre 1 :

| Quête | Ce que fait Ewen | Réussie quand |
|---|---|---|
| Le jeune guerrier | il entre en ville, jusqu'à la bannière | il y est |
| S'entraîner avec les soldats | la bannière devant l'armée, puis « S'entraîner » ; les soldats voisins s'y mettent avec lui | 6 secondes d'entraînement |
| Partir en mer | il monte dans la barque vide, puis pêche sur un banc | 12 poissons sont au port |
| Aider les mineurs | il pioche avec eux | son or est au camp |
| Le ciel tombe sur la forêt | on regarde : la vue recule, neuf météorites tombent (force 2), puis elle va sur le métal, dégagé des arbres | la pluie est finie |
| Rapporter le métal céleste | il va le chercher | 20 unités au village |
| Percer le secret du métal | il rejoint les savants : bibliothèque, « Recherches… », « Forge du métal céleste » | la technique est découverte |
| Bâtir la forge | il bâtit avec les artisans | la forge est finie |
| L'épée du ciel | la forge, « Forger une arme », puis il vient la prendre | il porte l'épée |
| Mener l'armée | il rejoint la tête des troupes, « Prendre l'armée », puis le bâtiment montré ; celui-ci tombé, la vue et la flèche passent au suivant | la caserne et l'écurie ennemies sont détruites |

- **Bao, le chiot d'Ewen** (décision 109) : un croisé labrador noir, poitrail et bouts de pattes blancs, collier bleu. Il suit Ewen partout : il marche dans ses pas (à 46 pixels 🟡), saute à la proue de sa barque, l'attend assis à la porte des bâtiments, s'assied quand Ewen s'arrête, s'endort après 14 secondes 🟡, et jappe quand Ewen fait coucou. Rien ne le vise, il ne se sélectionne pas et ne compte pas dans la population. Le narrateur parle de lui à chaque quête, Ewen dans la plupart.
- **Bao joue** (décision 110) : quand Ewen ne bouge plus (même s'il travaille), Bao saute sur le personnage le plus proche à moins de 2 mètres (`resources/distances.cfg`, `[bao]`), ami ou ennemi. Chaque saut lui enlève 1 % de sa vie, un saut toutes les 3 secondes environ 🟡, jamais le dernier point. Personne ne s'enfuit ni ne riposte ; les vôtres râlent un peu (`[bulles.bao]`). Dès qu'Ewen repart, Bao le suit.
- **Le jour** passe cinq fois plus lentement 🟡 : il fait jour tout au long des quêtes.
- **Boutons** : « Où est Ewen ? » (le sélectionner et le voir de près, puis la vue recule), « Objectif » (la vue va sur le but, à tout moment, et un cercle doré s'y referme), « Prendre l'armée » (dernière quête), « Passer cette quête » (la suite trouve quand même le métal, la forge ou l'épée qu'il lui faut), « Quitter l'histoire » (la partie continue, libre). Ces deux derniers sont rangés derrière « ⋯ ».
- **Le cadre** (demande du PO du 25/12) reste petit, sur ordinateur comme sur téléphone : 340 pixels de large, le titre et la consigne à droite du blason, qui garde sa taille.
- **Au doigt**, toucher ce que montre la flèche est toujours un ordre pour Ewen, même si quelqu'un passe devant.
- **La ville ennemie** : section `[histoire]` de `resources/camp_ennemi.cfg` ; le camp de la Conquête avec quatre maisons, 8 gardes, et aucune attaque.
- **Fin** : après la dernière quête en jeu, l'écran « À suivre… ». « Continuer librement » laisse jouer tout de suite, et ouvre [la carte du monde](#la-carte-du-monde). La partie est gardée : la quête suivante y reprendra quand elle sera livrée. La partie s'enregistre et reprend au début de la quête en cours.

### Le chapitre 2 de l'Histoire
« Trois coups de corne », demande du PO du 23/12 (décisions 111 à 113, #269). 🟢 Ses onze quêtes sont en jeu ; [la carte du monde](#la-carte-du-monde) mène déjà à Port-Héron.

| Quête | Ce que fait Ewen | Réussie quand |
|---|---|---|
| Le retour des vainqueurs | dans les ruines, Bao grogne contre un mur : quelqu'un regardait ; « Prendre l'armée », puis la bannière de la place. La ville fête Ewen ; un coup de corne : six voiles grises au large | les voiles sont vues |
| Six voiles grises | « Alarme », puis la bannière au bout de la grand-rue. Quarante lances débarquent ; Kevin, chef de Port-Héron, veut l'épée, la forge, le métal et mille pierres par lune. Ewen refuse : trois marées, trois excuses | la scène est finie |
| Trois marées | la digue est tracée à la craie, d'un quai à l'autre : un tap pose les 16 tronçons et la porte (510 pierres), Ewen, les artisans et cinq villageois 🟡 la bâtissent. Trois vagues se vident dans le cadre. Puis, sur l'îlot, Kevin regarde le mur | la ligne est fermée et la scène finie |
| Deux coups de corne | « Prendre les archers », puis la bannière derrière la digue : cinq barques grises arrivent. Le navire de guerre les prend de côté. Kevin vient toucher le mur, compte une quatrième excuse et fait sonner le repli ; Corentin reste sur le sable, Bao rapporte la bannière | les six barques sont coulées ou reparties |
| Le porte-bannière | toucher Corentin, sur le sable : il s'appuie sur Ewen jusqu'à l'hôpital. Le médecin veut dix baies 🟡, cueillies juste derrière. Le vieux marin parle du troisième coup de corne ; Bao s'endort à côté de lui | Corentin est guéri |
| L'îlot aux pierres | « Prendre l'armée », puis la bannière du port, malgré Nolwenn. La carte du monde s'ouvre : toute l'armée part | on arrive sur l'îlot |
| Le camp de Kevin | sur l'îlot : six gardes se sauvent, l'armée abat quatre tentes (420 PV 🟡). Dans le camp, des pierres taillées et numérotées, la maquette d'un mur devant des maisons ; puis de la fumée, du côté de la ville | les tentes sont tombées et la scène finie |
| La ville sans soldats | la nuit : Kevin est entré par le nord. Plus de pierre, plus de métal céleste, plus de Tanguy ; l'or est là. Ewen et cinq habitants 🟡 réparent la forge, une maison et le camp des mineurs, avec Corentin et son seau. À l'aube, sur la digue, il dit pourquoi Kevin veut de la pierre | les trois bâtiments sont réparés |
| La cabane dans la fumée | la nuit suivante, une fumée violette mène à la sorcière, dans la forêt de l'est. Elle dit où est Kevin, et trois choses dont une fausse. Au retour, la terre tremble un instant et Bao grogne vers la mer | Ewen est à la porte de la ville |
| L'îlot du ciel | au quai, toucher le navire de guerre : Ewen part avec trois soldats. Deux navires gris amènent leur voile à la moitié de leur vie, puis la bannière, sur le second îlot. Tanguy est là, le guide aussi. Toucher Kevin : le duel. Pendant ce temps le guide emporte six lames du ciel ; et Bao cesse de grogner : la mer s'est retirée | Kevin est à la moitié de sa vie et la scène finie |
| La digue en rond | toucher le tracé : tout l'îlot, Hérons compris, pose 24 tronçons avec la pierre de Kevin. Un compte à rebours de 180 secondes 🟡. En plein chantier, Kevin sonne les trois coups de corne qu'il n'avait pas sonnés ; en ville, Corentin les reconnaît et Nolwenn donne l'alarme. La vague passe autour, et la digue de la plage tient | la digue est fermée et la scène finie |
| S'il te plaît | sur le quai, Kevin demande de la pierre, et le demande bien. Au marché, 600 or 🟡 deviennent 600 pierres 🟡 ; le soir, une forge s'allume au nord, dans les ruines. Puis la bannière, près du navire de Kevin : Ewen et Bao embarquent | les voiles sont parties |

- **Les scènes de dialogue** (`StoryScene`) : deux bandes de cinéma, la vue sur celui qui parle, et en bas son portrait, son nom et sa réplique. Un tap (ou Espace) affiche toute la réplique, le suivant passe à la suite ; sans rien faire, elle vient seule, le temps de lire, à toutes les vitesses de jeu. « Passer la scène » va à la fin. Le reste de l'interface s'efface et la carte ne répond plus ; Échap met en pause.
- **Le ton** : Ewen plaisante au second degré et change de sujet ; Kevin prend tout au mot et réclame des excuses, qu'il compte. Aucune réplique ne dépasse 60 lettres.
- **Kevin et les Hérons** : Kevin (blond, coupe au bol, cape grise au héron blanc), Corentin et sa bannière, quarante lanciers, un guide masqué, six navires. Ce sont des figurants : rien ne les vise, ils ne comptent pas et ne s'enregistrent pas.
- **Nolwenn** (soldate), **Tanguy** (artisan) et **Soizic** (villageoise) sont de vrais habitants de la ville, choisis et renommés quand la scène a besoin d'eux ; la partie les garde.
- **Bao** (décision 112) grogne, poil hérissé, dès que Kevin est à 15 m 🟡, et le suit de près. Devant le guide, à 12 m 🟡, il se tait et se cache derrière Ewen (`resources/distances.cfg`, `[bao]`).
- **L'alarme** de cette quête met les habitants à l'abri et laisse dehors Ewen et l'armée, qui a regagné son camp ; elle se lève à la fin de la scène.

- **Le débarquement** ne peut pas être perdu : les barques attendent qu'Ewen soit à la bannière ; celle qui touche le sable débarque quatre lances, qui cognent 16 secondes 🟡 sur le même tronçon. Un peu plus dur (demande du PO, 23/12) : s'il cède, elles passent par la brèche et leur barque repart avec 80 pierres 🟡. Coulée avant, elle ne rapporte rien et son équipage rentre à la nage. La digue percée se rebâtit ; Kevin se vante du trou. Après trois barques repoussées 🟡, Kevin arrive et plus personne ne tire.
- **Les habitants** quittent la plage avant l'assaut ; les pêcheurs y retournent ensuite.
- **La ville pillée** l'est une seule fois, même si l'on reprend la partie. Les réparations de cette quête ne coûtent rien : la réserve de pierre est vide, et les mineurs lâchent la pioche jusqu'à l'aube. Le village ne fait pas la fête cette nuit-là.
- **Le duel** 🟡 dure un peu moins de vingt secondes : Ewen frappe de lui-même, l'épée compte, et l'on se parle au milieu. On ne le perd pas et on ne le quitte pas.
- **La digue en rond** ne peut pas être perdue : au bout du temps, la mer laisse encore une minute 🟡.
- **La vague de l'histoire** est un vrai tsunami de force 3, en plus doux : elle abîme le port et les digues, ne blesse personne, ne coule aucun bateau. Le quai est réparé à la quête suivante.
- **Corentin**, guéri, reste en ville, devant l'hôpital. **La cabane** de la sorcière reste dans la forêt après la quête 8 : un décor, elle ne jette pas de sort.

### La carte du monde
🟢 En jeu (décision 113, #270). L'histoire se passe dans plusieurs **lieux** ; chacun a sa carte, sa ville et sa sauvegarde. Trois aujourd'hui : la ville d'Ewen, Port-Héron et l'îlot aux pierres. Ils sont décrits dans `resources/monde.cfg`.

- **Ouvrir** : le bouton « Carte du monde », en haut à droite, quand aucune quête n'est en cours. Le jeu est en pause. La carte montre les lieux, où est Ewen et où la quête l'attend.
- **Voyager** : on touche un lieu, on choisit ceux qui partent (sept au plus 🟡, par métier), puis « Voyager ». Ewen et Bao sont toujours du voyage. Le navire traverse la carte en trois secondes 🟡.
- **Un lieu quitté est figé** 🟡 : on le retrouve tel qu'on l'a laissé, bâtiments, habitants, réserves et forêt.
- **Ce qui suit Ewen** : ses compagnons, son équipement, les techniques découvertes 🟡, la date et l'avancement de l'histoire. Les réserves restent sur place 🟡.
- **Sauvegarde** : à l'arrivée. « Continuer » reprend là où est Ewen ; une partie d'avant devient la ville d'Ewen.
- **Port-Héron** (`resources/port_heron.cfg`) : graine 54, 128 × 128 tuiles, onze maisons en bois aux toits d'ardoise, dont plusieurs abîmées, la Maison commune, une caserne, une ferme, un port de pêche, deux barques, du bois flotté, la vase sur la rive, pas une pierre. On peut le visiter avant que l'histoire n'y mène 🟡 : Kevin est encore en mer. Sa digue sera bâtie dans une quête.
- **L'îlot aux pierres** (`resources/ilot.cfg`) : graine 61, 80 × 80 tuiles, une île d'une trentaine de tuiles au milieu de la mer, le camp de Kevin, pas de village. Il n'est sur la carte qu'à partir de la quête 6. À l'aller, toute l'armée embarque, sans choix à faire ; au retour, personne ne reste sur place. Le camp pris reste en ruine.

### Réglages du menu
🔵 Proposé, à régler.

| Réglage | Choix | Source |
|---|---|---|
| Ambiance | interrupteur, et intensité : oiseaux, nuages, vent — 🟢 en jeu, dans le menu de la partie : « Ambiance » et « Intensité » (discrète, moyenne, forte) ; gardés d'une partie à l'autre | #51 |
| Vitesse de jeu | rapide, normale, lente ; modifiable en cours de partie 🔵 — 🟢 en jeu, dans le menu de la partie (bouton « Menu ») ; gardée d'une partie à l'autre | #57 |
| Narration | complète, réduite, coupée — 🟢 en jeu, sur l'écran titre (voir [Le narrateur](#le-narrateur-82)) | #82 |
| Bulles | toutes, seulement les importantes, aucune — 🟢 en jeu, sur l'écran titre (voir [Les bulles](#les-bulles-des-personnages-83)) | #83 |
| Icônes d'action | affichées (par défaut), cachées — 🟢 en jeu, sur l'écran titre (« Icônes ») et dans le menu de la partie (« Icônes d'action ») ; gardé d'une partie à l'autre (voir [Les icônes d'action](#les-icônes-daction-151)) | #151 |
| Apocalypses | jamais, rares, normales, fréquentes — 🟢 en jeu, sur l'écran titre (« Rares » par défaut), avec la fréquence de chacun ; gardé d'une partie à l'autre ; la partie sauvée garde le sien | #60 |
| Son | musique : coupée, douce, normale (par défaut), forte ; bruitages : coupés, doux, normaux, forts ; nature (oiseaux, grillons, pluie, vent) : comme la musique — 🟢 en jeu, sur l'écran titre et dans le menu de la partie ; gardés d'une partie à l'autre (voir [La musique et les bruitages](13-musique-et-bruitages.md)) | #59 |
| Difficulté | facile, normale, difficile | #79 |
| Climat | au lancement de la partie 🔵 — 🟢 en jeu, sur l'écran titre : tempéré ; méditerranéen, tropical, désertique et nordique grisés, « bientôt » ; gardé d'une partie à l'autre | #72 |
| Graine de la carte | écran titre, réglages : un nombre (vide : au hasard) ; affichée dans le menu de la partie avec « Rejouer cette carte » ; pas gardée d'une session à l'autre 🟢 | #132 |
| Impôts | de 0 à 30 %, 10 % par défaut — 🟢 en jeu, dans la fiche du marché et non dans le menu, une fois la Monnaie découverte ; gardés avec la partie | #87 |

## 9.5 Les récits (Sprint 7)

### Le narrateur (#82)
🟢 En jeu. Valeurs validées par le PO 🔵 (décision 41).

| Règle | Valeur | Statut |
|---|---|---|
| Ton | Sobre : des phrases simples et claires, toujours explicites sur les conséquences. | 🔵 |
| Contenu | Ce qui arrive, puis ce que cela change. | 🔵 |
| Forme | Un encadré compact (#150), 440 pixels de large au plus, texte crème sur voile prune, bordure dorée (charte, [§ 12.7](12-direction-artistique.md#127-la-charte-graphique-de-linterface)), une croix ✕ pour le fermer. Il ne montre que le début du texte : les premières phrases tant qu'elles tiennent en 150 caractères, 3 lignes au plus. « En savoir plus → » déplie la suite (et laisse le temps de la lire), puis devient « Ouvrir l'article → » quand une règle de l'encyclopédie l'explique. Il ne met pas le jeu en pause. | 🟢 · 🟡 tailles proposées |
| Place | En bas au centre, au-dessus de la barre d'aide, entre les fiches et menus de gauche (fiche de sélection, menu « Construire », fiche du bâtiment, boutons de production, fiche de la grotte) et la mini-carte (#150). Moins de 300 pixels libres : il se pose en haut, sous l'objectif ; aucune place : il attend, caché, et son temps de lecture ne passe pas. Il ne recouvre jamais une fiche ni un menu. Vérifié en 1280 × 720, 1920 × 1080 et en téléphone paysage (`test_narrator_place`). | 🟢 |
| Fermeture | Seul, après le temps de lire : 2 secondes plus une seconde par 15 caractères, entre 5 et 18 secondes de jeu. Ou d'un clic, d'un tap. | 🔵 |
| File d'attente | Un texte qui arrive pendant un autre attend son tour. Au-delà de 3 en attente, le plus ancien n'est pas affiché (il reste dans la chronique). | 🔵 |
| Textes périmés | Un texte qui en rend d'autres faux les retire de la file, et remplace aussitôt celui affiché s'il en fait partie : « détruit » efface « endommagé » et « en feu » ; « en feu » efface « endommagé » (clé `remplace` de `recits.cfg`). Ils restent dans la chronique. | 🟢 (#106) |
| La première fois | Quand un événement arrive pour la première fois de la partie, le texte est plus long et explique ce qu'il change. Ensuite, le narrateur se fait bref, ou se tait si l'événement n'a pas de version brève. Sous le texte de la première fois, un lien « En savoir plus → » ouvre l'article de l'encyclopédie qui explique la règle (#84). | 🟢 |
| Pas de répétition | Un événement peut avoir une pause : il n'est pas redit avant (30 secondes pour un villageois qui s'abrite). | 🔵 (décision 41) |
| La chronique | Tous les textes sont gardés, même ceux qui ne sont pas affichés. Le bouton « Chronique » les liste, du plus ancien au plus récent, datés par le calendrier (« Mois 1, jour 2, 14 h 05 », #57). Le jeu est en pause pendant la lecture. | 🟢 |
| Réglage | **Complète** : tout s'affiche. **Réduite** : seulement les premières fois et les grands événements. **Coupée** : rien ne s'affiche. Dans tous les cas, la chronique garde tout. Sur l'écran titre seulement, pour l'instant. Une nouvelle installation commence en **Réduite** (#150). | 🟢 |
| Rangement | `resources/recits.cfg` : un fichier texte séparé du code, que le PO peut relire et corriger. Chaque événement y a son texte de première fois, ses phrases brèves, et s'il est important ou s'il a une pause. | 🟢 |
| Voix | Plus tard (#59). | 🔵 |

Ce que le narrateur raconte aujourd'hui :

| Événement | Première fois | Ensuite | Grand événement |
|---|---|---|---|
| Début de partie | Le village, les trois villageois, ce qu'il faut faire | — | oui |
| Nouveau villageois | Son prix, la population et son maximum | rien | |
| Entretien (#55) | Tout bâtiment s'use ; plus l'entretien est bas, plus il subit de dégâts ; la vitesse et le coût | rien | |
| Plus de matériaux pour l'entretien (#55) | Rapporter des matériaux, relancer avec le bouton « Entretenir » de la fiche (#155) | « Plus de bois : l'entretien s'arrête. », dans la chronique seulement | |
| Menace d'effondrement (#55) | Il perd ses PV ; à 0 % il s'effondrera et blessera les voisins | « La maison menace de s'effondrer. » | oui |
| Effondrement (#55) | Les dégâts autour, la file remboursée, la ruine | « La maison s'effondre. » | oui |
| Reprise des fondations (#55) | Le prix, la qualité de l'artisan | dans la chronique seulement | |
| Nouvel artisan (#54) | Son métier (bâtir et réparer dix fois plus vite, fondations solides), son prix | « Nolwenn, artisane, rejoint le village. », dans la chronique seulement | |
| Nouveau soldat (#46) | Il frappe fort et riposte toujours ; il récolte et bâtit mal ; son prix | « Erwan, soldat, sort de la caserne. », dans la chronique seulement | |
| Premier archer (#248) | Il tire de loin, par-dessus les murs et l'eau, mais il est fragile ; son prix | « Nolwenn, archère, sort de la caserne. », dans la chronique seulement | |
| Nouveau chevalier (#47) | Le plus rapide et le plus solide, il riposte toujours ; son prix et ses deux places | « Maïwenn, chevalière, sort de l'écurie. », dans la chronique seulement | |
| Écurie terminée (#47) | Ses fondations ; la sélectionner pour produire des chevaliers | « L'écurie est terminée. », dans la chronique seulement | |
| Caserne terminée (#46) | Ses fondations ; la sélectionner pour produire des soldats, payés en nourriture et en or | « La caserne est terminée. », dans la chronique seulement | |
| Population maximale | La Maison commune ne produit plus ; bâtir une maison, jusqu'à 50 (#90) | rien | |
| Maison terminée (#90) | Les 5 places de plus, le total, les fondations | « La maison est terminée : 5 places de plus (15 en tout). », dans la chronique seulement | |
| Places perdues (#90) | Une maison détruite emporte ses places ; la production attend | « 12 habitants pour 10 places : la production attend une maison. » | |
| Arbre abattu | La souche, les bûcherons qui changent d'arbre | rien | |
| Rocher d'or épuisé | Les mineurs qui partent plus loin | rien | |
| Carrière épuisée (#70) | Les tailleurs qui partent plus loin | rien | |
| Villageois attaqué | Courageux et peureux, comment défendre | rien | oui |
| Villageois à l'abri | Il ne travaille plus, il ressortira | une phrase, pas plus d'une fois par 30 s | |
| Villageois mort | Ce qui est perdu, la place qui se libère | une phrase avec la population | oui |
| Meute de sangliers en vue (#42) | La meute, son arbre, le danger | une phrase, dans la chronique seulement | |
| Une meute charge (#43) | La zone d'alerte, la laisse | « Une meute de sangliers charge Tanguy ! », pas plus d'une fois par 15 s | oui |
| Sanglier abattu | Le danger écarté, la nourriture de sa carcasse, qui reprend le travail | une phrase tirée au hasard | |
| Carcasse vide (#52) | Elle disparaît, les récolteurs vont à la plus proche | rien | |
| Chantier posé (#53) | Le prix payé, le travail des bâtisseurs, les fondations, l'annulation | rien | |
| Bâtiment terminé (#53) | La qualité de ses fondations, qui en dépend | « La maison est terminée. », dans la chronique seulement | |
| Chantier annulé (#53) | Ce qui est rendu, le travail qui compte pour l'expérience | « Chantier annulé : 18 bois rendus. », dans la chronique seulement | |
| Maison commune endommagée (#45) ; autre bâtiment endommagé (#53) | Les états de dégâts, comment réparer | rien | |
| Maison commune en feu (#45) | Le danger de la ruine, réparer vite | « La Maison commune brûle ! », pas plus d'une fois par 30 s | oui |
| Autre bâtiment en feu (#53) | Réparer vite, une ruine ne se répare pas | « La maison est en feu ! », pas plus d'une fois par 30 s | oui |
| Réparation (#45) | La vitesse (0,5 PV/s), le coût pour le remettre à neuf, à plusieurs plus vite | rien | |
| Plus de bois pour réparer (#45) | Rapporter du bois, relancer | une phrase, dans la chronique seulement | |
| Maison commune détruite | Ce que cela change ; une ruine ne se répare pas | — | oui |
| Autre bâtiment détruit (#53) | Il n'en reste qu'une ruine ; un chantier détruit disparaît | — | oui |

Exemple, plus tard : « La caserne n'est plus entretenue depuis longtemps. Ses murs fragilisés subiront deux fois plus de dégâts. »

### Les bulles des personnages (#83)
🟢 En jeu. Les valeurs marquées 🔵 sont à régler par le PO.

| Règle | Valeur | Statut |
|---|---|---|
| Forme | Une bulle claire au-dessus de la tête, avec une pointe vers lui : son prénom en petit, puis sa phrase. Elle le suit, apparaît en fondu, et ne prend jamais un clic. Elle passe sous les boutons et les panneaux. | 🟢 |
| Durée | Le temps de la lire : 1,2 seconde plus une seconde par 16 caractères, entre 2,5 et 6 secondes de jeu. | 🔵 |
| Plusieurs phrases | Tirées au hasard, dans `resources/recits.cfg` (sections `[bulles.…]`). | 🟢 |
| Caractère | Un courageux et un peureux n'ont pas les mêmes phrases quand ils sont attaqués, blessés ou envoyés au combat. | 🟢 |
| Pas de bavardage | Au plus 4 bulles à l'écran, et une à la fois par personnage. Le même personnage ne redit pas une réplique avant sa pause (6 secondes par défaut). Un ordre à un groupe : un seul répond, et le village ne répond pas à plus d'un ordre toutes les 3 secondes. Hors de l'écran, ou à l'abri, on ne parle pas. | 🔵 |
| Priorité | Une bulle importante prend la place d'une bulle ordinaire ; à importance égale, celle d'un personnage sélectionné passe devant. | 🟢 |
| Réglage | **Toutes**, **Importantes** (douleur, peur, deuil, réponse au clic, « !! »), **Aucune**. Sur l'écran titre, gardé d'une partie à l'autre. | 🟢 |

Ce qu'ils disent aujourd'hui :

| Réplique | Quand | Exemples | Importante | Pause |
|---|---|---|---|---|
| Réponse à un ordre | déplacement, récolte du bois, de l'or, de la pierre (« À la carrière ! », #70) ou de la nourriture, dépôt, réparation (#45), construction (« Au chantier ! », #53), attaque ; grand détour (« Il va falloir faire le tour. », #131), ordre lointain à 60 m ou plus (« On part en exploration ! », #132), abri dans une grotte (« À la grotte ! », #133), sortie de la grotte (« Enfin de l'air ! », #133), dépôt dans un camp (« Moins de marche, plus de récolte. », #135, 60 s ; 20 s pour tout le village) | « J'y vais ! », « Encore du bois ? », « À l'attaque ! » (courageux), « S'il le faut… » (peureux) | | 8 s ; 3 s pour tout le village |
| Attaque | il est attaqué | « Tu vas me le payer ! » (courageux), « Au secours ! » (peureux) | oui | 15 s |
| Douleur | un coup qui ne le tue pas | « Même pas mal ! » (courageux), « Aïe, ma jambe ! » (peureux) | oui | 8 s |
| Deuil | un camarade meurt à moins de 400 pixels : le plus proche le pleure | « Non ! Erwan ! », « Adieu, Erwan… » | oui | 20 s |
| Victoire | un animal abattu : celui qui a porté le coup | « On l'a eu ! », « Victoire ! » | | 10 s |
| Construction finie (#53) | le bâtiment terminé : celui qui a donné le dernier coup | « Et voilà, c'est debout ! », « Ça tiendra… j'espère. » | | 10 s ; 5 s pour tout le village |
| Maison finie (#90) | la maison terminée : celui qui a donné le dernier coup, à la place de « Construction finie » | « Enfin un toit ! », « De la place pour de nouveaux voisins ! » | | 10 s ; 5 s pour tout le village |
| Réparation finie (#45) | le bâtiment remis à neuf : celui qui a donné le dernier coup | « Comme neuf ! », « Et voilà, réparé ! » | | 10 s ; 5 s pour tout le village |
| Arbre qui tombe (#44) | le dernier coup de hache : le bûcheron le plus proche | « Attention, ça tombe ! », « Gare à l'arbre ! » | | 10 s ; 4 s pour tout le village |
| Arrivée | un nouveau villageois | « Me voici, prête à travailler ! » | | 6 s |
| Comment je vais | un clic sur lui | « Je vais bien ! », « J'ai peur et j'ai mal. », « Je pense à Erwan. » | oui | 1,5 s |
| Animaux | le sanglier charge ; un animal craintif fuit | « !! » en rouge ; « ! » | « !! » | 6 s |
| Froid (#57) | la nuit tombe : le premier humain loin des bâtiments | « Brrr, il gèle… », « J'ai les doigts gelés ! » | | 60 s |

Ce qui viendra avec les tickets suivants 🔵 :

| Ressenti | Déclencheur | Exemple |
|---|---|---|
| Fatigue | fatigue au-dessus de 80 % (#65) | « Je n'en peux plus… » |
| Faim | stock de nourriture vide (#68) | « Le ventre vide, on ne coupe pas de bois ! » |
| Mécontentement | trop de travail, faim (#88) | « On nous traite comme des bêtes de somme ! » |
| Vieillesse | personnage âgé (#64) | « Mes vieux os ne me portent plus. » |
| Fierté | bâtiment terminé (#53), découverte (#85) | « Regardez ce que nous avons bâti ! » |

L'humeur, ses ressentis et ses valeurs : voir [Humeur aujourd'hui](02-caracteristiques.md#humeur-aujourdhui-83).

### L'encyclopédie (#84)
| Règle | Valeur | Statut |
|---|---|---|
🟢 En jeu.

| Règle | Valeur | Statut |
|---|---|---|
| Accès | Le bouton « Encyclopédie » de l'écran titre ; le bouton « Encyclopédie » en jeu, en haut à droite ; le lien « En savoir plus → » sous les textes de première fois du narrateur, et à chaque ligne de la chronique. | 🟢 |
| Lisible | En entier dès le début. | 🔵 🟢 |
| Fenêtre | Au centre de l'écran : le sommaire par thème à gauche, l'article à droite. Un clic sur un titre ou sur un lien ouvre l'article. Un titre trop long passe à la ligne dans le sommaire (#115). En jeu, la partie est en pause pendant la lecture ; fermée, on retrouve ce qu'on lisait avant (la chronique, par exemple). | 🟢 |
| Thèmes aujourd'hui | **Le village** : bien commencer, la population. **Les humains** : le villageois, les caractéristiques, le combat, courageux ou peureux, l'humeur. **Les animaux** : le sanglier, lapins et cerfs (la chasse, #51). **Les ressources** : le bois, l'or, la nourriture. **Les bâtiments** : la Maison commune, la maison, la construction, la réparation. **Le monde** (#57, #51) : le calendrier et la vitesse de jeu, le jour et la nuit, le climat et les saisons (#72), la météo (#58), le monde vivant, les sentiers (#97). | 🟢 |
| Thèmes à venir | Les apocalypses (#60), le savoir (#85), l'ennemi (#79), avec leurs tickets. | 🟡 |
| Article | Ce que c'est, comment ça marche, ce que ça change, comment en tirer parti. Illustré avec les dessins de l'atelier. Les articles se renvoient l'un à l'autre par des liens. | 🟢 |
| Chiffres | Lus dans les fichiers de réglages (`resources/classes.cfg`) et les réglages du jeu, au moment de la lecture : ils restent toujours exacts. | 🟢 |
| Rangement | Un fichier texte par article dans `resources/encyclopedie/`, et leur ordre dans `sommaire.cfg`. Le PO les relit et les corrige directement sur GitHub, qui les affiche mis en forme. Le mode d'emploi est en tête de `scripts/encyclopedia.gd`. | 🟢 |
| Page web | Option, plus tard : la même encyclopédie publiée avec le jeu, lisible sans jouer. | 🟡 |

L'encyclopédie s'adresse au joueur. Cette documentation s'adresse au PO et au développement ; l'encyclopédie s'en nourrit.

## Lisibilité après l'audit de la V1
🟢 En jeu depuis l'audit de la V1 en ligne (17/12, solutions validées par le PO, décision 79).
- **Les baies du départ** (#172) : en Survie, en Conquête et en Village paisible, le premier texte du narrateur dit où sont les baies (« Des baies au nord-est », huit directions, le nord en haut de l'écran) ; un toast le répète (un clic y amène la vue) et la mini-carte fait clignoter un cercle doré sur le buisson pendant 5 secondes.
- **Bandeau plus lisible** (#179) : la barre des ressources et les boutons Menu, Pause, Plein écran, Encyclopédie et Chronique ont un fond sombre à 75 % d'opacité, lisibles sur l'herbe claire comme sur la neige. Depuis le 21/12, ce fond est le voile prune de la charte (82 %), comme toute l'interface de la partie ([§ 12.7](12-direction-artistique.md#127-la-charte-graphique-de-linterface)).
- **Fondations** (#174) : la fiche du bâtiment dit « simples » (moins de 50 %) ou « solides » ; le pourcentage passe dans la bulle d'aide. Sans artisan au village, le bouton « Reprendre les fondations » est caché.
- Le zoom de départ (0,45), la silhouette, la fiche courte, la date avec le jour, les toasts du tutoriel et le glissement de la caméra sont décrits plus haut.

## Taille de l'interface et couleurs (sprint 18)
🟢 En jeu depuis le sprint 18 (retours de la session de test de la V1).
- **Taille de l'interface** (`scripts/ui_scale.gd`) : le jeu est dessiné pour 960 × 540 et agrandi pour remplir la fenêtre. Au-delà d'un écran de 1280 × 720, l'interface grossit moins vite que l'écran : un grand écran montre plus de carte, avec des textes de taille raisonnable. Réglage « Interface » à l'écran titre : **Grande** (tout l'écran en 960 × 540, comme avant), **Moyenne** (par défaut : au moins ×1,33, au plus 810 pixels de jeu en hauteur, soit ×1,33 en Full HD et ×1,78 en 2K) 🟡, **Petite** (1080 pixels de jeu en hauteur). Le calcul se fait en pixels CSS du navigateur : un téléphone à l'écran très fin garde une interface lisible.
- **Couleurs** (`scenes/world/color_grade.gdshader`) : une passe sur l'image du monde, sous l'interface. Elle avive surtout les couleurs passées (vibrance 0,6, saturation ×1,1, contraste ×1,06 🟡), assez pour que la différence se voie. Réglage « Couleurs » : Vives (par défaut) ou D'origine ; la carte derrière l'écran titre change aussitôt.

