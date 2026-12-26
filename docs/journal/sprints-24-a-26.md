# Journal des sprints 24 à 26 : défendre, ranger, commercer

Ce journal raconte ce qui a été livré à l'époque : un chiffre ou un nom de fichier peut avoir changé depuis. L'état du jour est dans la [passation](../HANDOFF.md) et dans les [pages du jeu](../README.md). Retour au [journal](README.md).

## Sprint 24 : Défendre et prévoir (#292, 25/12)
Trois tickets choisis et lancés par le PO (décisions 118 et 119), un commit par ticket, une seule PR vers `main`, que le PO essaie et fusionne. Recette : [RESULTATS-2026-12-25-sprint24](../../tests/acceptation/RESULTATS-2026-12-25-sprint24.md).

### Ce qui est livré
- **#193, la palissade du village** : `Wall` (`scenes/entities/wall.gd`), base commune des murs en ligne : la digue, la palissade et leurs portes en héritent (liens entre voisins, porte qui s'ouvre aux siens). Dans `game.gd`, `_walls`, `_relink_walls`, `_wall_to_replace` (une porte ou un tronçon neuf remplace un tronçon, clé `remplace`), `wall_at`. Pose en ligne pour tout bâtiment `en_ligne` : glisser la souris, ou toucher loin du dernier tronçon au doigt (`_line_from`, `line_tiles`, `line_sites`, `place_line`), avec le nombre et le prix dans l'aide. `Unit.nearest_enemy_building` ignore les murs : les pillards ne s'y attaquent que s'ils n'ont pas d'autre chemin. Le menu « Construire » défile quand il ne tient plus à l'écran. Dessins : `make_palisade_v2.py`. Test : `test_palisade`.
- **#78, l'observatoire** : `Observatory extends Workshop` (`scenes/entities/observatory.gd`), `[observatoire]` de `batiments.cfg`, débloqué par la technique `astronomie`. `Game.order_observatory` y envoie le plus intelligent de la sélection, s'il a `intelligence_min`. `Game.seer_info` rend l'observatoire dès qu'un astronome y est, sinon la sorcière. `Apocalypses.Event.precise` (sauvegardé) : annonce avec force et zone, dessinée par `ForecastZone` (`scenes/world/forecast_zone.gd`) et sur la mini-carte (`MiniMap.zones_source`). Dessins : `make_observatory_v2.py`. Test : `test_observatory`. Animation (demande du PO du 25/12) : la lunette monte et descend tant qu'un astronome observe (`BuildingMotion.machine`, `driven`) et revient au repos sans lui ; les cercles de la sphère armillaire tournent et l'étoile scintille toujours ; en feu, tout est figé. Test : `test_building_motion`. Compte à rebours (demande du PO du 25/12) : `DoomCountdown` (`scenes/ui/doom_countdown.gd`), entre l'horloge et les toasts (`Game.layout_toasts`), une barre par apocalypse annoncée par l'observatoire (les deux plus proches) : elle se vide du jaune au rouge, clignote la dernière minute, compte les habitants dans la zone ; un clic y mène la caméra. La sorcière, moins précise, n'a pas de barre.
- **#48, la marche avec une charge** : une planche par charge et par métier (`<qui>_carry_walk_<charge>.png`, 5 vues, 4 images), tirée par `make_humans_v2.py --charges` ; `Villager.add_carry_walks` la découpe, `Human._loaded_walk` la choisit. Arrêté, le personnage garde son image de face. Test : `test_loaded_walk`.

### Valeurs 🟡 (choix de Claude, à valider en jouant)
- Porte de la palissade : 25 bois, 150 PV, travail 30. La palissade ne s'use pas.
- Observatoire : 9 m de côté, travail 600, une place, 5 d'intelligence au moins, annonce 30 minutes de jeu avant (six journées ; la sorcière : 10 minutes). Une fausse alerte de l'astronome ne fâche personne.

### Points à surveiller
- En réglage « Fréquentes », les apocalypses se suivent toutes les 12 à 20 minutes : l'observatoire annonce donc la suivante dès que la précédente est passée, et non 30 minutes avant.
- Une apocalypse déjà criée par la sorcière n'est pas annoncée une seconde fois : sa zone exacte ne se dessine pas.
- L'observatoire, comme la bibliothèque, la forge et le marché, n'a pas encore de neige sur le toit en hiver.

### Suite
Le rangement des assets (#91) est prévu au début du sprint 25, si possible une fois la PR #277 tranchée.

## Sprint 25 : Ranger et commercer (#297, 25/12)
Trois tickets choisis et lancés par le PO (décision 120), un commit par ticket, une seule PR vers `main`, que le PO essaie et fusionne. Recette : [RESULTATS-2026-12-25-sprint25](../../tests/acceptation/RESULTATS-2026-12-25-sprint25.md).

### Ce qui est livré
- **#91, première tâche, les dessins rangés** : 881 dessins déplacés sans changer un pixel. `assets/civilizations/bretons/` (`units/<qui>/`, `buildings/<quoi>/`, `boats/<quoi>/`), `assets/story/<qui>/` pour les personnages du mode Histoire, `assets/shared/` pour le commun (animaux, ressources, décor, interface, effets, sons). Le jeu ne construit plus un chemin à la main : `Art.path(genre, nom)` et `Art.texture` (`scripts/art.gd`) lisent `resources/dessins.cfg`, une ligne par préfixe de nom, le plus long l'emporte. Les outils Python font de même avec `tools/pixel-art/art_paths.py`. Un nouveau personnage : une ligne dans `dessins.cfg`, un dossier. Test : `test_art_paths`.
- **#87, première partie, la monnaie** : `Caravan` (`scripts/caravan.gd`) mène le marchand et son âne (`Extra`) : absent, en chemin, au marché, sur le départ. `Game.mint_coins`, `deal`, `_use_ware` ; le trésor `_coins` dans le bandeau ; boutons dans la fiche du marché (`BuildingPanel`). Tout se règle dans `resources/marchand.cfg`. Dessins : `make_merchant.py`. Article `monnaie.md`, récits `frappe`, `marchand_en_route`, `marchand_arrive`, `marchand_part`, `affaire`. Test : `test_currency`.
- **#59, en partie, les sons de la nature** : `AmbientSound` (`scripts/ambient_sound.gd`), réglé par `resources/ambiance_sonore.cfg` ; sons de `tools/music/ambiances.py` ; bus et volume « Nature » ([détails](../13-musique-et-bruitages.md#135-bis-la-nature-sprint-25)). Test : `test_ambient_sound`.

### Valeurs 🟡 (choix de Claude, à valider en jouant)
- 5 métal céleste pour 10 pièces ; les prix, les délais et les marchandises du marchand ([tableau](../10-ennemi-savoir-commerce.md#le-marchand-de-passage-sprint-25)).
- Les volumes de la nature et le rythme des chants, à juger à l'oreille.

### Points à surveiller
- Le marchand ne peut être ni attaqué ni escorté : c'est prévu dans #87. (Ses prix suivent l'offre et la demande depuis le sprint 26.)
- La monnaie arrive tard dans une partie : il faut la forge, donc du métal céleste (une pluie de météorites, ou un îlot au large).
- Une branche ouverte avant ce sprint qui ajoute ou déplace des dessins (les ruines, PR #277) doit suivre le nouveau rangement avant sa fusion.
- Un nouveau bus de son se déclare dans `default_bus_layout.tres`, sinon il reste muet dans la version web.

### Suite
#87 : les impôts et les autres villages. #91 : les Vikings, dans leur propre dossier. #59 : les voix. Le chapitre 3 (#278) attend la relecture du scénario par le PO.

## Sprint graphisme : démarches et entraînement (#301, 25/12)
Demandé par le PO, d'après une affiche d'exercices de cardio (mouvements seulement, dessins originaux) et une planche de sprites. Le défilement du menu de recherche (#298) est livré à part.

- **#300, les démarches** : `tools/pixel-art/make_gaits.py` dessine chaque allure à partir d'angles de genou et de coude (`GAITS`), projetés dans les 5 vues. La marche passe de 4 à 8 images (`Villager.WALK_FRAMES`), à vide et chargé. Planches `<qui>_run.png` et `<qui>_charge.png` (5 vues de haut en bas, 8 images), lues par `UnitAnimations.add_gaits`. `Unit._gait` choisit l'allure. Le galop : `make_knight_v2.py --galop`. Test : `test_gaits`.
- **#299, l'entraînement** : `<qui>_train.png` (4 exercices, `EXERCISES`), `UnitAnimations.add_training` ; la séance est `Human.CIRCUIT`, `training_clip()` donne l'exercice du moment. Tests : `test_gaits`, `test_training`.
- **Valeurs 🟡** : course au-delà de 15 m d'un ordre et marche dans les 4 derniers mètres (`Unit.RUN_FROM_METRES`, `RUN_UNTIL_METRES`) ; durées des exercices ; cadences (13, 15 et 18 images par seconde).
- **À surveiller** : courir ne va pas plus vite que marcher (l'équilibrage n'a pas bougé). Les figurants de l'Histoire (Kevin, le lancier, Corentin, le guide) gardent leur marche de 4 images (`Extra`).

## Sprint 26 : prix et impôts (#314, 26/12)
Lancé par le PO (décision 123). Une seule PR vers `main`, que le PO essaie et fusionne. Recette : [RESULTATS-2026-12-26-sprint26](../../tests/acceptation/RESULTATS-2026-12-26-sprint26.md).

### Ce qui est livré
- **Le cours** : `Trade` (`scripts/trade.gd`) calcule `index(res) = rarity(res) × (1 + gap(res)) × (1 + peur_res × panic)`. La rareté lit les réserves par `Trade.stock_of` et `Trade.heads`, que `Game._ready` donne ; un test qui veut des prix fixes met `Trade.stock_of = Callable()`. `bought` et `sold` poussent l'écart ; `advance` le referme par demi-vie (le résultat ne dépend pas de la taille des pas) et relève la courbe. `Caravan.price` et `payment` suivent le même cours (`Caravan.rate`). Règles et formules : [commerce](../10-ennemi-savoir-commerce.md#le-cours-des-ressources-sprint-26).
- **Le krach** (décision 124) : `Trade.panic` (0 à 1) et `Trade.crash`. Le jeu appelle `Game.market_shock(clé de [krach])` à chaque malheur et `Game.market_relief()` quand une attaque est repoussée ; `Game.is_at_war` ralentit le retour au calme ; `_tell_crash` l'annonce si un marché est ouvert. Pour qu'un nouveau malheur compte : une clé dans `[krach]` et un appel à `market_shock`. Règles : [le krach](../10-ennemi-savoir-commerce.md#le-krach-sprint-26).
- **Les simulations** : `python3 -B tools/balance/market.py` (20 secondes) refait `Trade` en Python et compare les règles ; à relancer dès qu'une valeur de `[cours]`, `[krach]`, `[impots]` ou `[marche]` change. Une règle changée dans `trade.gd` se change aussi dans `Market`. Résultats : [marche.md](../../tools/balance/resultats/marche.md).
- **Les pièces** sont dorées (décision 125) : `coin()` de `tools/pixel-art/make_merchant.py`.
- **Les impôts** : `Taxes` (`scripts/taxes.gd`), levés par `Game._levy` à chaque échange, réglés par `Game.set_tax`. `Taxes.felt` est le taux ressenti par le village.
- **L'humeur** : un état de `Mood.conditions` peut valoir une force de 0 à 1 et non plus seulement vrai ou faux (`condition_now`).
- **La fiche** : `PriceBoard` (`scenes/ui/price_board.gd`) et la ligne des impôts dans `BuildingPanel`.
- **La sauvegarde** : clés `marche` et `impots`, sans changer `SaveGame.VERSION` ; l'ancien `cran` est converti.
- **Le bandeau** : il passait sous « Encyclopédie » avec le métal et les pièces (défaut du sprint 25) ; il se serre, et « −30/mois » devient « −30 » quand les six compteurs sont là.
- Tests : `test_market`, `test_crash`, `test_currency`, `test_taxes`, `test_treasury_bar`.

### Valeurs 🟡 (choix de Claude, à valider en jouant)
Toutes celles de `[cours]`, `[krach]` et `[impots]` (`marchand.cfg`), les prix de base du marché, 75 bois et 60 nourriture (`batiments.cfg`), et `impots_lourds`, `impots_legers` (`vie.cfg`).

### Points à surveiller
- Sans or en réserve, l'or vaut 132 % : le premier lot d'un village à sec coûte environ 105 bois, comme au sprint 25 (100), grâce aux prix de base baissés.
- Le krach n'a été réglé que par simulation : en Difficile, trois débutants sur quatre en voient un. À confirmer en jouant.
- La fiche du marché est haute quand le marchand est là : avec toutes les actions d'entretien, elle s'arrête juste au-dessus du bouton « Pause ». Une ligne de plus demanderait une liste qui défile.
- Les impôts rapportent peu (une pièce pour trois lots d'or à 10 %) : à revoir quand le trésor paiera de grands projets.

### Suite
Le sprint 27, la documentation (#313), attend la fusion de celui-ci. #87 : l'attaque et l'escorte du marchand, les autres villages, les grands projets.
