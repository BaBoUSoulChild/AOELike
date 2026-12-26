# Journal des sprints 19 à 21 : apocalypses, camp ennemi, sorcière

Ce journal raconte ce qui a été livré à l'époque : un chiffre ou un nom de fichier peut avoir changé depuis. L'état du jour est dans la [passation](../HANDOFF.md) et dans les [pages du jeu](../README.md). Retour au [journal](README.md).

## Sprint 19 : Apocalypses
Choix du PO du 17/12 (« C puis A », décision 80) : après le sprint Confort. Un commit par ticket, dans l'ordre #60, #74, #78, plus un commit de corrections de la recette.
### Ce qui est livré
- **#60 Socle commun** :
  - `resources/apocalypses.cfg` : `[frequence]` (rares 40 à 60 min, normales 25 à 40, fréquentes 12 à 20, `defaut` « rare », `premiere` 20 min), `[zone] village` 120 m, `[signes]` (`avance` 10 s, `animaux` 60 m), `[alarme] distance` 150 m, `[abri] places` 15.
  - `Apocalypses` (`scripts/apocalypses.gd`, nœud enfant de la partie) : tire le moment, le type (`KINDS`, seulement `seisme`), l'épicentre et la magnitude ; signaux `forecast` (la prévision), `signs` (10 s avant), `struck`, `false_alarm`. La prévision passe par `seer` (une fonction qui rend `{nom, avance, fausses}` ou `{}`) : elle annonce toute vraie apocalypse, et ajoute des fausses alertes au taux p/(1−p) pour que p alertes sur 10 soient fausses. `trigger()` (touche F2 de mise au point, tests), `add_aftershock()`, `to_dict`/`load_dict` (clé `apocalypses` de la sauvegarde, avec le réglage de la partie).
  - Réglage « Apocalypses » de l'écran titre (`Settings.apocalypses`, gardé) ; seulement en Survie et Village paisible (`Game.has_goal()`). `Game.apocalypse_frequency` le force (les tests : `wants_apocalypses()` rend « jamais » par défaut).
  - Bouton « Alarme » / « Fin d'alerte » après « Pause » (`Game.sound_alarm`, `end_alarm`) : chacun court à l'abri le plus proche qui a de la place, sinon à la Maison commune, et reprend sa tâche à la fin, sauf s'il a reçu un autre ordre entre-temps (`Human.go_refuge`, `end_alarm`, `_check_refuge`).
  - L'abri : `Shelter extends Building` (`scenes/entities/shelter.gd`), `[abri]` dans `batiments.cfg` (100 bois, 300 PV, travail 100, emprise 3, bois), dessins `shelter*.png` tirés par `tools/pixel-art/make_shelter.py`.
  - Secousse de la caméra : `IsoCamera.shake(force, secondes)` (classe nommée depuis ce sprint).
  - Récits `alarme`, `prevision`, `signes`, `signes_seisme`, `fausse_alerte`, `abri_finie` ; articles `apocalypses.md`, `abri.md` (nouveau thème « Les apocalypses »).
  - Tests : `test_apocalypses` (37 vérifications).
- **#74 Séisme** (`Game._earthquake`, réglages `[seisme]` et `[renfort]` d'`apocalypses.cfg`) :
  - Dégâts : `Game.quake_damage(e, b)` = PV max × `degats` (10 %) × magnitude × (1 − distance / rayon) × `Building.quake_factor()` (bois 0,6, pierre 1, renfort 0,5, × coefficient de destruction de l'entretien). Un bâtiment qui n'y survit pas appelle `collapse()` : il blesse ceux qui sont tout près.
  - `Unit.stun(secondes)` : immobile et vacillant (`stun_left`), sauf à l'abri ; `etourdi` 1 s par point de magnitude.
  - `ResourceNode.knock()` : l'arbre penche (étape « penché »), il garde son bois ; sauvegardé (`penche`).
  - Fissures : `Cracks` (`scenes/world/cracks.gd`), qui s'effacent en 2 min ; `Game.open_veins` ouvre des filons d'or et de pierre le long des fissures (0,5 par point de magnitude).
  - Une ou deux répliques (magnitude − 2) entre 60 et 180 s après.
  - « Renforcer contre les séismes » (fiche du bâtiment, seulement quand les apocalypses sont actives et qu'il y a un artisan) : `Game.reinforce_foundations`, `Building.start_reinforce` (même mécanique que la reprise des fondations, `rework_kind` « renfort »), prix `Building.reinforce_cost` (20 % du prix, moitié bois moitié pierre, 10 de chaque au moins), travail 25 %. Sauvegardé (`renfort`, `reprise_type`).
  - Récits `seisme`, `replique` ; article `seisme.md`.
  - Tests : `test_earthquake` (35 vérifications).
- **#78 Sorcière** (l'observatoire reste pour la recherche, #85) :
  - `WitchHut extends Building` (`[hutte_sorciere]` : 75 bois, 150 PV, travail 100, emprise 2, bois, produit `sorciere`) ; dessins `witch_hut*.png` par `tools/pixel-art/make_witch_hut.py`.
  - Classe `sorciere` (`classes.cfg` : 50 or, 1 place, intelligence 12) ; `Witch extends Human`, toujours une femme ; dessins `witch*.png` et `portrait_witch.png` recolorés par `tools/pixel-art/make_witch.py`.
  - Une sorcière par hutte : `Game.witch_huts()`, `witches_wanted()`, refus « Chaque hutte loge une seule sorcière ».
  - `Game.seer_info()` : la meilleure sorcière vivante ; `avance` 600 s (une journée de jeu), `Witch.false_rate()` = 0,4 − 0,03 par point d'intelligence gagné − 0,01 par mois au village, plancher 0,15 (`[sorciere]` d'`apocalypses.cfg`). Une sorcière qui arrive annonce aussitôt ce qui vient dans la journée.
  - Récits `hutte_sorciere_finie`, `sorciere_produit` ; article `sorciere.md` ; l'aide dit « une sorcière ».
  - Tests : `test_witch` (25 vérifications : rappel de 100 %, délai, taux de fausses alertes).
- Recette : `tests/acceptation/RESULTATS-2026-12-18-sprint19.md` ; deux défauts trouvés et corrigés (le bouton « Alarme » passait au-dessus de l'encyclopédie ; le narrateur racontait l'alarme comme une fuite de « peureux »). Captures dans `/mnt/project-files/recette-sprint19/`.
- Tests : 81 fichiers, 1 924 vérifications, vertes en passe normale et en passe lente.
### Valeurs proposées (🟡, à régler en jouant)
- Abri : 15 places ; alarme : abri à 150 m au plus.
- Séisme : magnitude 2 à 5, 24 m de rayon par point, 10 % des PV par point à l'épicentre ; bois ×0,6, renfort ×0,5 ; 1 s d'équilibre perdu par point ; 8 % des arbres par point ; un filon tous les deux points ; une ou deux répliques ; fissures 2 min.
- Renfort : 20 % du prix (10 bois et 10 pierre au moins), 25 % du travail.
- Sorcière : intelligence 12, 10 s de production ; −3 points de fausses alertes par point d'intelligence, −1 par mois, plancher 15 %.
### Points à surveiller
- La Maison commune est en pierre : un fort séisme tout près peut lui enlever la moitié de ses PV ; mal entretenue, elle peut s'effondrer (et en Survie, la partie est perdue).
- Aucun son pour le grondement (le jeu n'a pas encore de sons).
- La hutte et l'abri ne sont pas dans l'atelier de dessin (comme l'hôpital et les camps).
- Les personnages à l'abri pendant une sauvegarde ressortent au chargement (l'alerte n'est pas gardée).
### Reste à faire
- L'observatoire (#78, deuxième partie) attend la technique « Astronomie » (#85, sprint 22) ; les autres apocalypses du catalogue (#60, docs/08) suivront.
- ~~Nouveau principe de la sorcière~~ : livré au sprint 21 (#183, voir plus bas). Le principe voulu par le PO (18/12) : elle ne se produit plus ; c'est une entité indépendante qui vit dans la forêt, comme la faune. Elle amadoue les personnages qui passent près d'elle, s'approche du village à son gré pour « crier à l'apocalypse », et cherche à renverser le village en manipulant les esprits. Questions ouvertes dans #183 (ses prévisions restent-elles vraies, effets sur les personnages, sort de la hutte).
- Fermer #60, #74 et la partie sorcière de #78 sur GitHub, et ranger les tickets livrés et les jalons, quand le PO le valide.

## Sprint 20 : Le camp ennemi
Lancé le 18/12 (« Go la suite » du PO), selon la feuille de route (#50). Un commit pour #80, un commit de corrections de la recette, puis la documentation. La refonte de la sorcière reste au backlog (consigne du PO).
### Ce qui est livré
- **#80 Camp ennemi** : un troisième mode de jeu, **« Conquête »** (`modes.cfg` `[conquete]`, `GameModes.CONQUEST`, bouton entre « Survie » et « Village paisible » à l'écran titre). On gagne en détruisant la caserne et l'écurie ennemies, on perd si la Maison commune tombe. Pas de vagues de Survie dans ce mode : c'est le camp qui attaque.
  - `resources/camp_ennemi.cfg` : `[general]` (distance, annonce, relève, laisse, quel bâtiment forme quelle classe) et une section par difficulté (gardes, première attaque, intervalle, compositions des attaques ; la dernière revient jusqu'à la chute du camp).
  - `EnemyCamp` (`scripts/enemy_camp.gd`, nœud enfant de la partie) : emplacement vers le coin le plus éloigné de la Maison commune (`site_for`), plan de 17 × 13 tuiles (caserne, écurie, palissade à deux portes de 3 tuiles tournées vers le village, postes de garde), calendrier des attaques (signaux `warned`, `launched`, `repelled`, `producer_lost`, `fallen`), sortie par la porte du bâtiment qui forme la classe, gardes qui reprennent leur poste et ne poursuivent pas au-delà de la laisse, relève par la caserne tant qu'elle est debout. `F10` (mise au point) avance aussi l'attaque suivante.
  - `MapGen` réserve l'emplacement du camp (`camp_top`, `camp_size`) : rien n'y pousse, et les grands arbres sont éclaircis devant ses portes.
  - Bâtiments ennemis : `Building.faction` (adjectif « ennemi(e) » dans `factions.cfg`, `Building.is_own()`), dessins aux couleurs de l'ennemi pour la caserne et l'écurie (`TEX_ENEMY`), `Palisade extends Building` (`[palissade]` dans `batiments.cfg`, 120 PV, `constructible=false` : absente du menu « Construire » ; un pan détruit laisse passer). Dessins par `tools/pixel-art/make_enemy_camp.py`, entrés dans l'atelier.
  - Le joueur : clic droit (ou appui) sur un bâtiment ennemi = ordre d'assaut (`Game.order_siege`, bulle « ordre_assaut ») ; la fiche d'un bâtiment ennemi dit ce qu'il forme et quand part la prochaine attaque, sans bouton ; l'objectif en haut au centre tient sur deux lignes (« Conquête : 2 bâtiments à abattre », puis « attaque dans 4:12 · 3 assaillants ») ; toast et minicarte au départ (« Le camp ennemi est au nord »), toast une minute avant chaque attaque. Les bâtiments ennemis ne comptent ni dans l'entretien, ni dans les abris, ni dans les alertes « attaqué ».
  - Sauvegarde : clé `camp` (temps, attaque suivante, annonce, PV de chaque bâtiment et pan, gardes, assaillants en route) ; les bâtiments ennemis ne sont pas dans la liste du joueur.
  - Récits `objectif_conquete`, `camp_prepare`, `camp_attaque`, `camp_attaque_repoussee`, `camp_batiment_detruit` ; article `camp-ennemi.md` (thème « Les ennemis ») ; `modes-de-jeu.md` et `ennemis.md` relus.
  - Tests : `test_enemy_camp` (81 vérifications), `test_peaceful` (trois modes).
- Recette : `tests/acceptation/RESULTATS-2026-12-18-sprint20.md` ; un défaut trouvé et corrigé (l'objectif passait sur trois lignes dans le navigateur). Captures dans `/mnt/project-files/recette-sprint20/`.
- Tests : 82 fichiers, 2 005 vérifications, vertes en passe normale et en passe lente.
### Valeurs proposées (🟡, à régler en jouant)
- Camp à 210 m de la Maison commune ; attaque annoncée 60 s avant ; garde remplacé en 90 s ; laisse des gardes 24 m.
- Facile : 3 gardes, première attaque à 10 min, puis toutes les 5 min, de 1 pillard à 4 pillards et 2 chevaliers. Normale : 4 gardes, 9 min puis 4 min 30, jusqu'à 6 pillards et 3 chevaliers. Difficile : 6 gardes, 8 min puis 4 min, jusqu'à 8 pillards et 4 chevaliers.
- Palissade : 120 PV par pan (10 bois, pour le jour où le joueur pourra en bâtir).
### Points à surveiller
- Le PO n'a pas encore joué une Conquête entière : la difficulté (le rythme des attaques, la solidité de la caserne et de l'écurie) est à régler en jouant.
- Un grand arbre peut encore cacher une partie du camp vu de face (la silhouette des personnages reste visible).
- Le camp n'a pas d'économie ni de technique : il ne s'améliore pas avec le temps, seules les compositions grossissent.
- L'atelier de dessin a de nouveaux dessins (caserne et écurie ennemies, palissade) : l'artefact « Atelier pixel art — AOELike » est à republier depuis `tools/pixel-editor/index.html` après la fusion.
### Reste à faire
- Fermer #80 sur GitHub quand le PO le valide.
- ~~Sprint 21 : recherche~~ : le PO a choisi d'abord la sorcière de la forêt (#183) ; la recherche devient le sprint 22.

## Sprint 21 : La sorcière de la forêt
Choix du PO du 19/12 (carte de décision après la fusion du sprint 20 : « Nouvelle sorcière (#183) », plutôt que la recherche ou le réglage de la Conquête). Ses réponses aux trois questions ouvertes de #183 : « Oui pour les 3 » (les propositions : prédictions vraies et fausses, effets sur les amadoués, retrait de la hutte et de la sorcière produites), avec trois précisions : l'emprise dépend de l'intelligence ; elle apparaît au milieu d'une forêt et peut venir jusqu'au centre du village au contact des gens ; on peut la chasser ou casser sa hutte, elle cherche alors une autre forêt plus loin pour recommencer (décision 82). Un commit pour #183 (avec la correction de la recette), puis la documentation.
### Ce qui est livré
- **#183 Sorcière de la forêt** :
  - `ForestWitch` (`scripts/forest_witch.gd`, nœud enfant de la partie, créé avec les apocalypses quand elles sont actives) : états `ABSENT`, `HOME`, `VISIT`, `FLEE` ; `find_site` (la forêt la plus dense, par carrés de 6 × 6 tuiles, à `distance` m au moins, plus loin à chaque fois) ; `clearing` (une clairière autour de la hutte) ; `place` (la hutte, camp sauvage, et elle devant) ; visites au village (`start_visit`, de personne en personne) ; `spread_charm` (l'emprise, chaque seconde) ; `chase` (un coup, ou la hutte cassée : elle s'enfuit, disparaît, sa hutte tombe en ruine, puis elle revient plus loin) ; `seer_info` (la prévision, seulement quand elle est au village) ; `to_dict` / `load_dict` (clé `sorciere` de la sauvegarde). Touche F5 (mise au point) : elle s'installe tout de suite, ou part au village.
  - `resources/sorciere.cfg` : `[foret]`, `[visite]`, `[emprise]`, `[prophetie]` (la section `[sorciere]` d'`apocalypses.cfg` est retirée).
  - `Witch` : camp sauvage, ne meurt pas (un point de vie au moins). La hutte : `constructible = false`, ne produit plus rien ; la classe `sorciere` n'a plus de prix de production. Une sorcière du village d'une ancienne sauvegarde revient en villageoise.
  - `Human.charm` (l'emprise, de 0 à 1, sauvegardée `emprise`), `is_charmed()`, `is_brave()` faux si amadoué ; condition d'humeur `amadoue` et ressenti `fausse_alerte` (`vie.cfg`, `Mood.TUNED_FEELINGS`) ; `Game.refuses` : un amadoué refuse un ordre pénible avec une chance `desobeissance` × emprise ; grief « les paroles de la sorcière » (refus, grève, départs).
  - La partie : toasts et récits `sorciere_installee`, `sorciere_revient`, `sorciere_visite`, `sorciere_amadoue`, `sorciere_chassee`, `sorciere_hutte_cassee` ; la prévision devient « La sorcière crie à l'apocalypse : … » ; la hutte en violet sur la mini-carte ; les arbres devant la hutte s'effacent ; la sorcière se voit en silhouette derrière les arbres ; aide en bas de l'écran pour casser la hutte.
  - Encyclopédie : `sorciere.md` réécrit (valeurs lues dans `sorciere.cfg`), `apocalypses.md` et `humeur.md` relus. Docs 02, 03, 05, 08, README mis à jour.
  - Tests : `test_witch` réécrit (45 vérifications : fiches, installation en forêt, prophétie au village, emprise selon l'intelligence, humeur, courage, refus, fausse alerte, chasse, réinstallation plus loin, hutte cassée, sauvegarde, ancienne sauvegarde).
- Recette : `tests/acceptation/RESULTATS-2026-12-19-sprint21.md` ; un défaut trouvé et corrigé (la hutte disparaissait sous les arbres). Captures dans `/mnt/project-files/recette-sorciere/`.
- Tests : 82 fichiers, 2 025 vérifications, vertes en passe normale et en passe lente.
### Valeurs proposées (🟡, à régler en jouant)
- Installation 5 min après le début, à 60 m au moins de la Maison commune, dans une forêt d'au moins 12 arbres (carré de 6 × 6 tuiles) ; absence de 4 min après la chasse ; 40 m plus loin à chaque fois.
- Visites toutes les 4 à 8 min, 60 s au village.
- Emprise : à 6 m, 0,05 par seconde × (1 − intelligence / 12) ; amadoué à 0,5 (un villageois en 15 s, un artisan en 20 s) ; −0,004 par seconde loin d'elle (environ 2 min pour s'en remettre) ; humeur −25 ; refus jusqu'à 50 %.
- Prophétie : une journée (600 s) d'avance, 4 alertes sur 10 fausses ; une fausse alerte : humeur −15 pendant 3 min.
### Points à surveiller
- La sorcière n'existe qu'avec les apocalypses (réglage de l'écran titre) : avec « Jamais », ni sorcière ni prévision.
- Un habitant amadoué obéit encore aux ordres d'attaque (seuls les ordres pénibles sont refusés) : on peut donc envoyer un amadoué la chasser.
- Le mode Village paisible dit « pas d'ennemis à l'horizon » : la sorcière n'est pas un ennemi au sens du jeu (camp sauvage), mais elle gêne le village.
- Pas de sorcière dans le tutoriel (il n'a pas d'apocalypses).
### Reste à faire
- Fermer #183 sur GitHub quand le PO le valide.
- Sprint 22 : « Recherche et développement » (#85, #77, #86), puis l'observatoire (#78).
