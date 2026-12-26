# 14. L'architecture du code

[← Sommaire](README.md)

Cette page dit où se trouve chaque chose dans le code, comment une partie se déroule et comment ajouter un objet au jeu. Elle s'adresse à qui programme : le jeu lui-même est décrit dans les pages 01 à 13. Le contrôle de la documentation (`tools/docs/check_docs.py`) vérifie que chaque script et chaque fichier de réglages y a sa place.

État au 26 décembre 2026, après le sprint 26 : 177 scripts GDScript, environ 49 000 lignes, 143 fichiers de test.

## 14.1 Vue d'ensemble

| Dossier | Contenu |
|---|---|
| `scenes/main/` | L'écran titre |
| `scenes/game/` | La partie : une seule scène, un seul script, `game.gd` |
| `scenes/entities/` | Ce qui vit sur la carte : personnages, animaux, bateaux, bâtiments |
| `scenes/world/` | Ce qui se dessine dans le monde sans être une entité : sol, météo, catastrophes, effets |
| `scenes/ui/` | L'interface, et le déroulé du tutoriel et de l'Histoire |
| `scenes/camera/` | La caméra |
| `scripts/` | Les règles et les catalogues, sans dessin propre |
| `resources/` | Les réglages (`*.cfg`) et l'encyclopédie, que le PO peut modifier sans toucher au code |
| `assets/` | Dessins, sons et polices ; `civilizations/` pour ce qui est propre à un peuple, `shared/` pour le reste, `story/` pour l'Histoire |
| `tests/` | Les tests automatiques, et la recette dans `tests/acceptation/` |
| `tools/` | Les scripts Python qui fabriquent dessins, sons et polices, simulent l'équilibrage et contrôlent la documentation |
| `web/` | Le modèle de page HTML du jeu en ligne (`shell.html`) |

Trois choix expliquent le reste :
- **Peu de scènes, beaucoup de code.** Godot n'a que cinq scènes `.tscn` : l'écran titre, la partie, la caméra, le villageois et les tests. Tout le reste se crée par `new()`.
- **Pas d'autoload.** Aucun objet global n'est déclaré dans `project.godot`. L'état partagé vit dans des **variables de classe** (`static var`) : `Techniques`, `Trade`, `Taxes`, `Conditions`, `Settings`, `StoryWorld`, `ResourceNode.index`… `Game._ready` les remet à zéro.
- **Les chiffres sont dans les réglages.** Le code lit une clé et donne une valeur de secours.

```mermaid
flowchart LR
    main["main.tscn<br/>écran titre"] -->|"Jouer, Continuer"| game["game.tscn<br/>la partie"]
    main -.->|"décor animé"| backdrop["TitleBackdrop<br/>une partie en vitrine"]
    backdrop -.-> game
    game -->|"Quitter"| main
    game -->|"voyage de l'Histoire"| game
    cfg[("resources/*.cfg")] --> catalogues["catalogues de scripts/"]
    catalogues --> game
    game <--> save[("user://partie.json")]
```

Dans la scène de la partie, `Game` porte `MapContainer` (le sol), `UnitsContainer` (personnages, bâtiments et ressources, triés en profondeur par leur ordonnée), `IsoCamera` et `UILayer` (l'interface, au-dessus de tout). Les gestionnaires (`Marine`, `Raids`, `EnemyCamp`, `Weather`, `GameClock`…) sont des nœuds enfants de `Game`, qui leur donne une référence vers lui.

## 14.2 Les familles de classes

### Personnages, animaux et bateaux

```mermaid
classDiagram
    CharacterBody2D <|-- Unit
    Unit <|-- Human
    Unit <|-- Animal
    Unit <|-- Boat
    Human <|-- Villager
    Human <|-- Artisan
    Human <|-- Scholar
    Human <|-- Soldier
    Human <|-- Archer
    Human <|-- Knight
    Human <|-- Witch
    Soldier <|-- Hero
    Soldier <|-- Raider
    Animal <|-- Boar
    Animal <|-- SmallGame
    SmallGame <|-- Rabbit
    SmallGame <|-- Deer
    Boat <|-- FishingBoat
    Boat <|-- WarShip
    Boat <|-- RaidBoat
    RaidBoat <|-- HeronBoat
```

`Unit` porte ce qui est commun : fiche, points de vie, déplacement, chemin, combat, sélection. `Human` ajoute les métiers et la vie du village. **Une classe de métier ne change presque que ses dessins et ses valeurs** : tous les humains savent tout faire, et le comportement est dans `human.gd`.

### Bâtiments

```mermaid
classDiagram
    Node2D <|-- Building
    Building <|-- TownCenter
    Building <|-- House
    Building <|-- Farm
    Building <|-- Camp
    Building <|-- Barracks
    Building <|-- Stable
    Building <|-- Hospital
    Building <|-- Shelter
    Building <|-- Market
    Building <|-- Port
    Building <|-- WitchHut
    Building <|-- HeronTent
    Building <|-- Workshop
    Workshop <|-- Library
    Workshop <|-- Forge
    Workshop <|-- Observatory
    Building <|-- Wall
    Wall <|-- Palisade
    Palisade <|-- PalisadeGate
    Wall <|-- Dike
    Dike <|-- DikeGate
```

`Building` porte le chantier, les fondations, l'usure, les dégâts, la réparation et la file de production. Une sous-classe donne ses images, l'ancre de son dessin et sa zone de clic. `Workshop` est un bâtiment où l'on entre travailler ; `Wall`, un bâtiment posé tuile par tuile.

### Le reste
- **Les points de ressource** : `ResourceNode` (arbre, rocher, baies, carcasse, débris, champ), et `Shoal`, le banc de poissons.
- **Les catalogues** : des classes sans instance qui lisent un `.cfg` et répondent à des questions (`BuildingCatalog.cost("forge")`, `Techniques.factor("recolte")`).
- **Les guides** : `Tutorial`, dont hérite `StoryGuide`, et `StoryQuest`, dont héritent les quêtes 5 à 11 du chapitre 2.

## 14.3 Le déroulé d'une partie

```mermaid
sequenceDiagram
    participant T as Écran titre
    participant G as Game
    participant M as MapGen
    participant S as SaveGame
    T->>G: change_scene (SaveGame.pending rempli si « Continuer »)
    G->>G: remettre à zéro Techniques, Trade, Taxes, Conditions
    G->>S: prepare() : graine, mode, difficulté, climat
    G->>M: tirer la carte de sa graine
    G->>G: sol, eau, Maison commune, camp ennemi, interface, ressources, villageois, faune
    G->>S: apply() : remettre l'état enregistré
    loop chaque image
        G->>G: temps, monde, caméra, recherche, forge, cours, impôts, panneaux
    end
    G->>S: save() chaque minute, au retour au titre, à l'onglet caché
```

1. **Le lancement** (`Game._ready`). L'ordre compte : la grille de chemins avant les obstacles, le camp ennemi avant les arbres, l'interface avant les ressources pour que rien ne naisse sous un panneau, l'état enregistré à la fin.
2. **La carte** vient toujours de la graine : la sauvegarde ne garde que ce qui a changé.
3. **Chaque image**, `Game._process` fait avancer les règles communes. Les personnages, les bâtiments et les gestionnaires ont leur propre `_process`. La vitesse de jeu est `Engine.time_scale` : tout accélère ensemble, sauf la caméra.
4. **Un ordre** : `Game._unhandled_input` reçoit le clic ou le doigt, cherche ce qui est dessous, puis appelle un ordre de `Human` (`human.gd`) ou de `Marine`. Le personnage exécute l'ordre seul et prévient par des signaux (`struck`, `build_tick`, `left_map`…).
5. **Le temps long** : `GameClock` émet aube, midi, crépuscule, nuit, nouveau mois, nouvelle saison et nouvelle période de vie (30 minutes de jeu, 6 mois du calendrier). L'âge, les repas, les naissances et l'usure suivent la période de vie.
6. **La fin** : `Game` vérifie le but du mode et montre `EndScreen`.

Au doigt et à la souris, les mêmes fonctions sont appelées ; seul le geste change.

## 14.4 Où est chaque script

### La partie et l'écran titre
| Script | Rôle |
|---|---|
| `game.gd` | La partie : montage, entrées, sélection, ordres, réserves, construction, objectifs, catastrophes, interface |
| `main.gd` | L'écran titre : mode, réglages, « Continuer » |
| `title_backdrop.gd` | La carte vivante derrière l'écran titre |
| `iso_camera.gd` | Le déplacement et le zoom de la caméra |

### Personnages, animaux et bateaux
| Script | Rôle |
|---|---|
| `unit.gd` | Socle : déplacement, orientation, combat, points de vie, sélection |
| `human.gd` | Récolte, dépôt, chantier, repos, abri, ateliers, humeur au travail |
| `villager.gd`, `artisan.gd`, `scholar.gd` | Villageois, artisan, intellectuel |
| `soldier.gd`, `archer.gd`, `knight.gd`, `raider.gd` | Soldat, archer, chevalier, pillard des vagues |
| `witch.gd` | Le personnage de la sorcière (son comportement est dans `forest_witch.gd`) |
| `hero.gd`, `hero_tag.gd`, `puppy.gd`, `extra.gd` | L'Histoire : Ewen et son nom, Bao, les figurants |
| `animal.gd`, `boar.gd`, `boar_pack.gd` | Socle des animaux, sanglier, meute |
| `small_game.gd`, `rabbit.gd`, `deer.gd` | Petit gibier : lapin, cerf |
| `boat.gd`, `fishing_boat.gd`, `war_ship.gd` | Socle des bateaux, barque de pêche, navire de guerre (le transport est un `Boat`) |
| `raid_boat.gd`, `heron_boat.gd` | Barque des pillards, barque de Port-Héron |
| `unit_stats.gd`, `unit_animations.gd` | La fiche de caractéristiques ; les animations par activité et direction |
| `health.gd`, `life.gd`, `life_rules.gd`, `mood.gd` | Points de vie ; âge, fatigue, santé, expérience ; leurs réglages ; humeur |
| `selection_ring.gd`, `hit_spark.gd`, `fishing_line.gd` | Anneau de sélection, éclat d'un coup, ligne du pêcheur |

### Bâtiments
| Script | Rôle |
|---|---|
| `building.gd` | Socle : chantier, fondations, usure, dégâts, réparation, production |
| `town_center.gd`, `house.gd`, `farm.gd`, `camp.gd` | Maison commune, maison, ferme, camps de récolte |
| `barracks.gd`, `stable.gd` | Caserne, écurie |
| `workshop.gd`, `library.gd`, `forge.gd`, `observatory.gd` | Ateliers : bibliothèque, forge, observatoire |
| `hospital.gd`, `shelter.gd`, `market.gd`, `port.gd` | Hôpital, abri, marché, port de pêche et chantier naval |
| `wall.gd`, `palisade.gd`, `palisade_gate.gd`, `dike.gd`, `dike_gate.gd` | Murs : palissade, digue et leurs portes |
| `witch_hut.gd`, `witch_cabin.gd`, `heron_tent.gd` | Hutte de la sorcière, cabane de l'Histoire, tente de Port-Héron |
| `cave.gd` | Une grotte : repaire ou abri (ce n'est pas un `Building`) |
| `building_catalog.gd`, `costs.gd`, `damage_states.gd`, `upkeep.gd` | Fiches et prix, écriture des prix, états de dégâts, usure et entretien |
| `building_motion.gd`, `flames.gd` | Drapeaux et chevaux qui bougent, flammes |

### Carte, temps et nature
| Script | Rôle |
|---|---|
| `map_gen.gd`, `carte.gd` | Le tirage de la carte ; ses réglages |
| `iso_utils.gd`, `echelle.gd`, `distances.gd` | Tuiles et écran, mètres et pixels, distances du jeu |
| `path_grid.gd`, `spatial_grid.gd` | Recherche de chemin ; index des objets par case |
| `resource_node.gd`, `tree_sizes.gd`, `shoal.gd` | Points de ressource, tailles et espèces d'arbres, bancs de poissons |
| `game_clock.gd`, `climate.gd`, `weather.gd`, `conditions.gd` | Heure et date, saisons, météo, effets du ciel sur le jeu |
| `wildlife.gd`, `trails.gd` | Naissances et arrivées d'animaux ; sentiers |
| `grass_ground.gd`, `ground_overlay.gd` | L'herbe ; ce qui se dessine par-dessus |
| `ambience.gd`, `fireflies.gd`, `puffs.gd`, `smoke_column.gd`, `foam.gd` | Décor vivant : nuages et oiseaux, lucioles, particules, fumée, écume |
| `weather_fx.gd` | Pluie, neige et éclairs à l'écran |
| `lod_layer.gd`, `offscreen_culler.gd` | La vue de loin ; ce qui est hors de l'écran ne coûte rien |

### Mer
| Script | Rôle |
|---|---|
| `marine.gd` | Eau navigable, bâtiments de la rive, embarquement, ordres en mer |
| `helm.gd` | Le barreur : deux coques ne se traversent jamais |
| `volley.gd` | Les volées de flèches, en mer comme à terre |

### Apocalypses
| Script | Rôle |
|---|---|
| `apocalypses.gd` | Le socle : quand, où, de quelle force, avec quels signes |
| `cracks.gd` | Séisme : fissures, faille et gorge |
| `tornado.gd`, `meteor_shower.gd`, `crater.gd`, `tsunami.gd` | Tornade, météorites, cratère, tsunami |
| `forest_witch.gd` | La sorcière de la forêt : visites, emprise, prédictions |
| `forecast_zone.gd`, `doom_countdown.gd` | Zones annoncées par l'observatoire, compte à rebours |

### Ennemi, savoir et commerce
| Script | Rôle |
|---|---|
| `factions.gd`, `game_modes.gd` | Les camps ; les modes de jeu |
| `waves.gd`, `raids.gd`, `sea_raid.gd`, `enemy_camp.gd` | Calendrier des vagues, mode Survie, raid par la mer, mode Conquête |
| `techniques.gd` | L'arbre des techniques et leurs effets |
| `trade.gd`, `taxes.gd`, `caravan.gd` | Cours des ressources et krach, impôts, marchand de passage |

### Interface
| Script | Rôle |
|---|---|
| `charte.gd`, `pixels.gd`, `ui_scale.gd`, `art.gd` | Charte graphique, formes tracées en pixel art, taille de l'interface, rangement des dessins |
| `selection_panel.gd`, `building_panel.gd`, `boat_panel.gd`, `cave_panel.gd` | Les fiches : personnage, bâtiment, bateau, grotte |
| `build_menu.gd`, `placement_ghost.gd` | Menu « Construire », fantôme de pose |
| `research_panel.gd`, `price_board.gd`, `cataclysm_panel.gd` | Arbre des techniques, tableau des cours, mode Cataclysme |
| `mini_map.gd`, `clock_display.gd`, `mood_face.gd`, `health_bar.gd` | Mini-carte, horloge, visage d'humeur, barre de vie |
| `help_bar.gd`, `toast_stack.gd`, `pause_banner.gd`, `multi_select_bar.gd` | Instructions, notifications, pause, multi-sélection au doigt |
| `game_menu.gd`, `end_screen.gd`, `encyclopedia_panel.gd`, `chronicle_panel.gd` | Menu de la partie, écran de fin, encyclopédie, chronique |
| `action_icons.gd` | L'icône d'action au-dessus de chacun |

### Récits, son et réglages
| Script | Rôle |
|---|---|
| `recits.gd`, `narrator.gd`, `narrator_box.gd` | Les textes, le narrateur, son encadré |
| `bubbles.gd`, `speech_bubble.gd` | Qui parle et quand ; une bulle |
| `encyclopedia.gd` | Les articles, et leurs chiffres lus dans les réglages |
| `music.gd`, `ambient_sound.gd` | Musique et bruitages ; sons de la nature |
| `settings.gd`, `save_game.gd` | Réglages du joueur ; sauvegarde |

### Tutoriel et mode Histoire
Le détail est dans [le mode Histoire](15-mode-histoire.md).

| Script | Rôle |
|---|---|
| `tutorial.gd`, `tutorial_pointer.gd` | Le tutoriel et sa flèche |
| `story_guide.gd` | Le guide de l'Histoire : quêtes du chapitre 1 et 1 à 4 du chapitre 2, caméra, bannière |
| `story_quest.gd` | Socle d'une quête dans sa propre classe |
| `quest_bearer.gd`, `quest_sailing.gd`, `quest_islet.gd`, `quest_looted.gd`, `quest_witch.gd`, `quest_duel.gd`, `quest_ring.gd`, `quest_please.gd` | Les quêtes 5 à 11 du chapitre 2 (la sixième en deux parties) |
| `story_village.gd`, `story_world.gd`, `world_map.gd` | La ville posée en dur, les lieux du monde, la carte où l'on voyage |
| `story_scene.gd`, `story_flag.gd`, `story_ping.gd`, `tide_gauge.gd`, `dike_line.gd` | Scènes de dialogue, bannière, bouton « Objectif », jauge des marées, tracé de la digue |
| `heron_landing.gd`, `heron_assault.gd`, `heron_camp.gd`, `heron_islet.gd`, `sky_islet.gd` | Port-Héron : arrivée, débarquement, camp, îlot aux pierres, second îlot |

## 14.5 Les réglages
Tous dans `resources/`. Une section entre crochets, des clés, des commentaires qui expliquent chaque valeur ; ils se modifient sans toucher au code.

| Fichier | Ce qu'il règle | Lu par |
|---|---|---|
| `classes.cfg` | Fiches des personnages, animaux et bateaux | `UnitStats` |
| `batiments.cfg` | Prix, PV, chantier, emprise, production ; prix de base du marché | `BuildingCatalog`, `Trade` |
| `vie.cfg` | Âge, expérience, fatigue, santé, repas, entraînement, humeur, faune | `LifeRules`, `Life`, `Mood`, `Wildlife` |
| `techniques.cfg` | Techniques : prix, savoir, prérequis, effets | `Techniques` |
| `marchand.cfg` | Monnaie, marchand, cours, krach, impôts | `Trade`, `Caravan`, `Taxes` |
| `carte.cfg` | Taille de la carte, paysages, gisements, eau, îlots, réserves de départ | `Carte`, `MapGen`, `Shoal` |
| `arbres.cfg`, `echelle.cfg`, `distances.cfg` | Arbres ; mètres et pixels ; distances du jeu | `TreeSizes`, `Echelle`, `Distances` |
| `climats.cfg`, `meteo.cfg` | Saisons ; temps qu'il fait et ses effets | `Climate`, `Weather` |
| `modes.cfg`, `factions.cfg` | Modes de jeu ; camps et couleurs | `GameModes`, `Factions` |
| `vagues.cfg`, `camp_ennemi.cfg` | Vagues de la Survie ; camp de la Conquête | `Waves`, `EnemyCamp` |
| `apocalypses.cfg`, `sorciere.cfg` | Catastrophes, abri, alerte ; sorcière | `Apocalypses`, `ForestWitch` |
| `recits.cfg` | Narrateur, bulles et prénoms | `Recits` |
| `tutoriel.cfg` | Étapes du tutoriel | `Tutorial` |
| `histoire.cfg`, `port_heron.cfg`, `ilot.cfg` | Les trois lieux de l'Histoire | `StoryVillage`, `StoryGuide`, `StoryWorld` |
| `monde.cfg` | Les lieux du monde et leur carte | `StoryWorld`, `WorldMap` |
| `musique.cfg` | Morceaux : fabriqué par `tools/music/build.py`, à ne pas modifier à la main | `Music` |
| `ambiance_sonore.cfg` | Sons de la nature selon l'heure, la saison et le temps | `AmbientSound` |
| `dessins.cfg` | Dans quel dossier est rangé chaque dessin | `Art`, et `art_paths.py` pour les scripts de dessin |

L'encyclopédie est dans `resources/encyclopedie/` : un fichier par article, l'ordre dans son sommaire. Ses chiffres entre accolades sont lus dans ces réglages.

## 14.6 La sauvegarde
`SaveGame` écrit un seul fichier JSON, `partie.json`, dans le dossier du joueur (`user://`, le stockage du navigateur en ligne). Dans l'Histoire, chaque lieu quitté a le sien, nommé d'après le lieu. Les réglages du joueur sont à part (`reglages.cfg`, classe `Settings`).

| Clés | Contenu |
|---|---|
| `version`, `graine`, `ilots`, `mode`, `lieu`, `difficulte`, `climat` | De quoi redessiner la même carte |
| `temps`, `horloge`, `date`, `meteo` | Le calendrier et le ciel |
| `habitants`, `bilan`, `narrateur_temps`, `deja_dit` | Le résumé, les comptes de la partie, ce que le narrateur a déjà expliqué |
| `reserves`, `ressources` | Le stock ; ce qu'il reste dans chaque point de ressource |
| `batiments`, `humains`, `meutes`, `gibier`, `marine` | Les entités, une par une |
| `recherche`, `marche`, `impots`, `marchand` | Techniques ; cours et krach ; taux et impôts dus ; marchand de passage |
| `failles`, `tornades`, `meteores`, `crateres`, `tsunamis`, `apocalypses`, `sorciere` | Les catastrophes en cours et leurs traces |
| `vagues`, `camp` | L'ennemi |
| `histoire`, `voyageurs`, `neuf` | La quête en cours, qui arrive d'un autre lieu, un lieu jamais visité |
| `renouvellement`, `camera` | Le renouvellement automatique, la vue |

**Ce qui n'est pas gardé** : l'humeur du moment, les bulles, les toasts, la chronique, les ruines, les carcasses, les flèches en vol.

**La compatibilité.** `SaveGame.VERSION` vaut 1 depuis le début. Une sauvegarde d'une autre version est refusée, et l'écran titre le dit. Pour ne pas en arriver là :
- une clé **nouvelle** se lit avec une valeur de secours (`d.get("impots", {})`) : les anciennes parties s'ouvrent ;
- une clé **qui change de forme** se convertit à la lecture, comme l'ancien `cran` du marché devenu un écart au sprint 26 ;
- on n'augmente `VERSION` que si aucune conversion n'est possible : cela fait perdre leur partie aux joueurs.

## 14.7 Trois recettes

### Ajouter un bâtiment
1. Sa fiche dans `batiments.cfg` : nom, prix, PV, travail, emprise, matériaux, technique éventuelle. Il apparaît aussitôt au menu « Construire », en bloc de couleur.
2. Son dessin : un script de `tools/pixel-art/`, ses états (abîmé, en feu, ruine, négligé), son rayon dans `dessins.cfg` ; puis `tools/building_hit_shapes.py` pour sa zone de clic.
3. Sa classe, sur le modèle de `market.gd` : images, ancre, flammes, zone de clic. Hériter de `Workshop` si l'on y entre travailler, de `Wall` s'il se pose en ligne.
4. Sa ligne dans `BuildingCatalog.instantiate`.
5. S'il fait quelque chose de nouveau : l'ordre dans `game.gd`, la fiche dans `building_panel.gd`, ce qu'il faut garder dans `SaveGame.capture` et `_apply_buildings`.
6. Ses textes (`recits.cfg`), son article d'encyclopédie, sa fiche dans [Bâtiments](05-batiments.md), son test.

### Ajouter un personnage
1. Sa fiche dans `classes.cfg` : valeurs, prix, places, `taches`.
2. Ses dessins : `make_humans_v2.py`, `make_gaits.py`, son portrait et sa tête vue de loin (`make_far_heads.py`), son rayon dans `dessins.cfg`.
3. Sa classe, qui hérite de `Human` ou de `Soldier`, sur le modèle de `artisan.gd`.
4. Ses entrées dans `game.gd` : `_make_human`, `_portrait` et `SCOUT_CLASSES` (les jumelles) ; dans `lod_layer.gd`, sa tête.
5. Qui le produit : la clé `produit` d'un bâtiment.
6. Ses prénoms et répliques (`recits.cfg`), son article, sa fiche dans [Humains](03-humains.md) et le tableau de [Caractéristiques](02-caracteristiques.md), son test.

### Ajouter une technique
1. Sa section dans `techniques.cfg` : prix, savoir, prérequis, résumé, `effets`. Elle apparaît dans l'arbre.
2. Un effet chiffré se lit là où il joue : `Techniques.factor("nom_de_l_effet")` vaut 1 tant que la technique est inconnue.
3. Une technique qui débloque un bâtiment : sa clé `technique` dans `batiments.cfg` suffit. Pour une action : `Techniques.is_known("id")`.
4. Rien à faire pour la sauvegarde.
5. L'article « La recherche », le tableau de [Savoir](10-ennemi-savoir-commerce.md#102-recherche-et-développement), le test.

Pour une quête ou un lieu de l'Histoire : voir [Ajouter une quête](15-mode-histoire.md#157-ajouter-une-quête-un-lieu-ou-une-scène).

## 14.8 Les points fragiles
- **`game.gd` fait plus de 9 500 lignes**, 570 fonctions et 250 variables. C'est le centre de tout : chaque nouveauté le touche, et deux branches ouvertes en même temps s'y heurtent. Ses parties sont séparées par des titres en commentaire. Les morceaux les plus faciles à sortir seraient les catastrophes (à partir de « Les apocalypses », environ 1 500 lignes) et la sélection au doigt. Rien n'est décidé.
- **`story_guide.gd` fait 2 000 lignes** : les premières quêtes y sont encore ensemble. Les nouvelles ont leur propre classe, dans `scenes/ui/quests/`.
- **L'état partagé** : une variable de classe oubliée dans `Game._ready` passe d'une partie à la suivante, et d'un test au suivant. Toute nouvelle classe à état a une fonction `reset`, appelée là.
- **Lire un objet effacé** ne donne qu'un message dans les tests, mais fige le jeu en ligne : voir les [conventions](HANDOFF.md#tests).
- **Des champs privés lus de l'extérieur** : `SaveGame` lit des variables `_…` de `Game`. Les renommer casse la sauvegarde sans erreur à la compilation ; les tests de sauvegarde le voient.
- **Une règle écrite deux fois** : le cours du marché, dans `trade.gd` et dans `tools/balance/market.py`.
- **Les numéros de version de Godot** : le projet se teste et s'exporte avec Godot 4.3, mais `project.godot` porte l'étiquette « 4.6 » d'un éditeur plus récent. Ne pas enregistrer le projet avec une autre version que 4.3.

## 14.9 Tests, export et publication
- **Les tests** : chaque fichier `test_*.gd` ouvre sa propre partie et la joue. Le socle est `base_test.gd` (`marine_test.gd` pour la mer), le lanceur `run_tests.gd`. Commandes dans les [conventions](HANDOFF.md#tests).
- **À chaque PR** (`tests.yml`) : le contrôle de la documentation, puis toute la batterie deux fois, à vitesse normale et à 20 images par seconde.
- **À chaque fusion sur `main`** (`deploy.yml`) : export Web avec Godot 4.3, puis GitHub Pages. L'export embarque les images, les sons, les `.cfg` et l'encyclopédie, pas les tests. Un nouveau type de fichier s'ajoute à `include_filter` dans `export_presets.cfg`, sinon il manque en ligne.
- **Sans threads** : le jeu est exporté avec `thread_support=false`. N'importe quel hébergement statique suffit, sans en-têtes particuliers.
