# Journal du 19 et du 20 décembre : nouveau style, son, séisme et Cataclysme

Ce journal raconte ce qui a été livré à l'époque : un chiffre ou un nom de fichier peut avoir changé depuis. L'état du jour est dans la [passation](../HANDOFF.md) et dans les [pages du jeu](../README.md). Retour au [journal](README.md).

## Nouveau style (1) : les personnages et les animaux
Choix du PO du 19/12, après une recherche sur le style Konami des jeux Super Nintendo : un style plus doux et plus arrondi, décors façon Pop'n TwinBee, personnages façon Chrono Trigger, résolution actuelle gardée (décisions 83 et 84). Les règles, la palette et la méthode sont dans [la direction artistique](../12-direction-artistique.md). Une première maquette (formes géométriques réduites) a été jugée ratée ; la deuxième, écrite pixel par pixel, est validée (« Très beau ! »), ainsi que l'arbre en « sucette ». Puis le PO a demandé d'enchaîner les personnages, avec des impressions à regarder. Pas de ticket GitHub : un commit par personnage, puis la documentation.
### Ce qui est livré
- `tools/pixel-art/make_humans_v2.py` : tous les dessins des humains à pied, au nouveau style. (Les démarches et l'entraînement sont dans `make_gaits.py`.) Un même corps (5 vues dessinées, 3 en miroir), une tenue par métier (`LOOKS`) et un objet en main. Pour chacun : repos, marche (8 images depuis #300), geste (hache, marteau, épée, bâton), charges (bois, or, pierre, viande, baies), chute et portrait. `python3 -B tools/pixel-art/make_humans_v2.py villager artisan soldier witch [--sheet planche.png]`.
- Villageois, artisan, soldat (le pillard reprend ses dessins, en rouge) et sorcière : échelle 1, `Villager.SPRITE_SCALE` = 1 et `SPRITE_OFFSET` = (0, −41), pieds au même endroit qu'avant. Les anciennes constantes `OLD_STYLE_*` et l'ancrage `HUMAN_OLD` de l'atelier sont retirés.
- `tools/pixel-art/make_knight_v2.py` : le chevalier, le soldat redessiné sur un cheval bai sous un caparaçon clair (couleur du camp). Images de 96 × 100, 5 directions ; repos (une image), marche, coup d'épée, chute (le cheval s'affaisse) et portrait. Le cheval est dessiné × 1,2 pour garder 2,4 m du sabot au casque (`test_scale`). `Knight.SPRITE_SCALE` = 1, `SPRITE_OFFSET` = (0, −45), zone de clic recalculée.
- `tools/pixel-art/make_animals_v2.py` : sanglier et marcassin (5 directions), lapin et lapereau, cerf et faon (de profil), tirés de modèles en volumes (celui du sanglier vient de `make_boar.py`). Rendu au nouveau style : teintes douces sans noir, aplats, contour coloré, ombre prune. Échelle 1 ; tailles gardées (lapin 30 cm, cerf 1,8 m). Cadrages et zones de clic recalculés dans `boar.gd`, `rabbit.gd`, `deer.gd`.
- Les anciens scripts (`make_artisan.py`, `make_soldier.py`, `make_witch.py`, `make_knight.py`, `make_boar.py`, `make_small_game.py`, `make_young.py`) sont marqués remplacés ; ceux qui partaient des anciens dessins du villageois (`make_food.py`, `make_stone.py`, `make_berry_bush.py`, `make_villager_combat.py`, `add_axe_to_walk.py`) préviennent qu'il ne faut plus les relancer tels quels.
- Recette : `tests/acceptation/RESULTATS-2026-12-19-nouveau-style.md`, captures et planches dans `/mnt/project-files/recette-nouveau-style/`.
- Tests : 82 fichiers, 2 026 vérifications, vertes en passe normale et en passe lente (`test_births` compare la taille du marcassin à 0,001 près : il grandit d'un rien pendant l'attente).
### Points à surveiller
- Les petits (marcassin, faon, lapereau) sont affichés à une échelle qui grandit avec eux (60 % à 100 %) : leurs pixels ne sont pas réguliers tant qu'ils grandissent.
- Après avoir régénéré des dessins, lancer `godot --headless --path . --import` avant les tests et les captures : sinon le jeu garde les anciennes images importées.
- En miroir (ouest, sud-ouest, nord-ouest), l'objet change de main.
- Le repos du chevalier est une seule image (le jeu n'anime pas le repos).
- La Maison commune, les maisons et les arbres restent à l'ancien style, à des échelles non entières (0,6, 0,72…) : leurs pixels restent inégaux jusqu'à leur redessin.
### Reste à faire (suite du redesign, voir la direction artistique § 12.6)
- Les bâtiments et l'environnement (sol, arbres, ressources, eau, nuages) sont confiés à d'autres fils ; puis l'interface.

## Nouveau style (2) : les bâtiments
Demande du PO du 19/12 : redessiner les bâtiments en parallèle des personnages. La Maison commune a servi de modèle (validée : « Génial ! Continue »), puis les autres ont été faits en trois lots. Pas de ticket GitHub.
### Ce qui est livré
- `tools/pixel-art/twinbee.py` : le moteur commun (palette Pop'n soir plus les rampes bois et pierre, projection, faces peintes par motifs : tuiles en écailles, pierres rondes, colombages, planches ; fenêtres, porte, jardinières, toit à quatre pans, contour coloré, ombre portée claire, trous, suie, mousse, zones de clic). `twinbee_rustique.py` : volumes ronds (hutte, tonneaux, chaudron) avec profondeur par pixel.
- Un script par bâtiment, `make_<nom>_v2.py` : Maison commune (`town_center`), maison (bois et pierre), ferme, chantier, abri, caserne et écurie (bois, pierre, et versions ennemies : rampe prune ajoutée par `make_barracks_v2.py`), camps, hôpital, hutte de la sorcière, palissade. Chacun écrit l'image intacte et ses états, affiche les zones de clic et les foyers des flammes, et sait faire une planche (`--sheet`).
- Tous dessinés à la taille de leur emprise et montrés à l'échelle 1 : `_sprite_scale()` = 1 et `_drawing_tiles()` = emprise réelle. La Maison commune fait 800 × 780 (centre de l'emprise en (400, 570)) ; ses vitres du soir sont tirées par le même script.
- Chantier : un dessin par taille d'emprise (1, 2, 3, 4, 5, 8) ; `Building.site_texture/site_scale/site_offset/site_hit_polygon(n, échafaudage)`. `SITE_SCALE`/`SITE_OFFSET` restent pour la version d'une tuile (l'atelier les lit). Une taille non dessinée reprendrait la version d'une tuile, agrandie d'un facteur entier.
- Anciens scripts retirés (`make_barracks`, `make_house`, `make_farm`, `make_construction_site`, `make_shelter`, `make_enemy_camp`, `make_hospital`, `make_witch_hut`, `make_camps`, `make_night_lights`) ; `make_town_center_damage.py` n'écrit plus que les flammes ; `make_neglected.py` n'a plus rien à traiter. Atelier republié.
- Tests : `test_click_zones` couvre tous les dessins (maison en pierre, abri, caserne, écurie, ennemis, chantier de chaque taille) ; `test_construction` compare au dessin de chantier de la bonne taille ; `test_building_damage` vise le haut du nouveau toit.
- Planches et captures : `/mnt/project-files/style-twinbee/batiments/` ; recette : `tests/acceptation/RESULTATS-2026-12-19-batiments.md`.
### Points à surveiller
- Flammes redessinées après coup (`make_fire_v2.py`, 6 images de 64 × 104).
- En jeu, les couleurs sortent plus saturées que sur les planches (teinte d'ambiance de jour).
- Zones de clic : elles suivent maintenant la silhouette du dessin (`tools/building_hit_shapes.py`, à relancer après un redessin) ; `Building.point_in_shape()` remplace `Geometry2D.is_point_in_polygon`, qui se trompait parfois sur ces polygones non convexes alignés sur les pixels.
- Les barres de vie et d'avancement d'un chantier suivent encore la hauteur du bâtiment terminé.
- Petits détails peu lisibles de loin : têtes de chevaux, emblèmes des étendards, outils du camp de mineurs.
- L'encyclopédie montre les dessins à hauteur fixe : les grands bâtiments y sont réduits.

## Nouveau style (3) : l'environnement
Demande du PO du 19/12 : redessiner tout le décor en parallèle des personnages et des bâtiments, lot par lot, avec une planche et une capture en jeu pour chacun. Choix du PO en cours de route : garder la prairie pastel plutôt que le sol de sable de la maquette. Pas de ticket GitHub. Branche fusionnée avec celle des bâtiments (qui contient celle des personnages) : les trois PR se fusionnent dans l'ordre #191, #192, #194.
### Ce qui est livré
- **Sol** : `tools/terrain/generate_grass.py` (palettes `prairie`, par défaut, et `sable`) : grands aplats, touffes claires, fleurs et cailloux pastel, sans grain. `ground.gdshader` : collines, sous-bois, sentiers (sable, cailloux crème, terre battue claire), herbe sèche, flaques bleutées, neige lilas. Hors de la carte : brume lilas (`Game.COLOR_OUTSIDE_MAP`).
- **Arbres** : `tools/pixel-art/make_trees_v2.py`, arbres « sucettes » pour les 5 espèces × 3 tailles × 3 saisons, plus une souche par espèce et par taille (60 images), dessinés à leur hauteur d'affichage (210, 420, 600 pixels) et montrés à l'échelle 1. `TreeSizes.texture(espèce, saison, taille)`, `stump_texture`, `foot`, `sprite_offset`, `hit_shape` par espèce et taille. Les étapes de coupe du chêne (entaille, haut qui tombe) disparaissent : toutes les espèces penchent sous la moitié de leur bois et tombent entières depuis leur pied. Anciens dessins et scripts retirés (`tree*.png`, `make_tree_stages.py`, `make_seasonal_trees.py`, `make_tree_species.py`).
- **Ressources** : `tools/pixel-art/make_resources_v2.py` : rocher d'or (taupe rosé, pépites abricot), carrière de pierre (lilas, faces taillées), vides aux creux prune, 2,55 m, échelle 1 ; buisson de baies pastel. `make_stone.py` et `make_berry_bush.py` n'écrivent plus que les porteurs et l'icône (à ne plus relancer tels quels). La grotte (`make_cave.py`) passe au granit pastel, bouche prune.
- **Nuages et ambiance** : `make_living_world.py` (nuages ronds en brume lilas, touffes, feuilles, reflets ; oiseaux et papillons laissés au fil des animaux, option `--tout`), ombres de nuages prune, poussière et éclats pastel.
- **Saisons, météo, nuit** : teintes de l'herbe par saison (`climats.cfg`), brouillard lilas, fissures prune de la canicule, crépuscule pêche et nuit lilas (`game_clock.gd`).
- **Ciel et minicarte** : soleil, lune et icônes de météo pastel (`make_sky_icons.py`), ciel de l'horloge ; minicarte aux couleurs du décor (or abricot, pierre lilas, baies framboise, grotte taupe, cadre prune).
- `Game._is_under_start_ui` réserve aussi la place de la minicarte : plus de ressource sous la carte au départ.
- Planches et captures : `/mnt/project-files/style-twinbee/environnement/` ; recette : `tests/acceptation/RESULTATS-2026-12-19-environnement.md`.
- Tests : 82 fichiers, 2 063 vérifications (passe normale) et 2 064 (passe lente), vertes, sur les trois branches fusionnées. `test_living_world` pose la vue sur l'arbre dont il vérifie le balancement.
### Points à surveiller
- ~~Le réglage « couleurs vives » avive les pastels~~ : adouci (voir « Retouches de l'environnement »).
- L'eau n'existe pas encore en jeu (#73) : sa rampe est prête dans la palette.
- Les dessins d'arbres ne se retouchent plus dans l'atelier sans être écrasés par `make_trees_v2.py`.

## Retouches de l'environnement
Journée « détente graphisme » du PO (19/12) : après la fusion du nouveau style, des retouches. Ce fil adoucit le réglage « couleurs vives » ; le fil des bâtiments s'occupe des flammes et des zones de clic. Pas de ticket GitHub.
### Ce qui est livré
- `color_grade.gdshader` : une « vibrance » qui avive surtout les couleurs passées et laisse les teintes déjà franches. `Game.COLOR_VIBRANCE` 0,2, `COLOR_SATURATION` 1 (au lieu de 1,25), `COLOR_CONTRAST` 1,03 (au lieu de 1,08) : les pastels restent pastel et les ombres prune ne tirent plus vers le noir. Aide du réglage mise à jour.
- `test_ui_scale` vérifie que la passe garde les pastels (vibrance positive, saturation et contraste au plus 1,05).
- **Calendrier rapide** (choix du PO : voir les saisons défiler) : une journée de 5 minutes fait un mois, une saison dure 15 minutes, une année une heure. La vie garde son rythme (choix du PO) : `GameClock.LIFE_PERIOD_SECONDS` = 30 minutes (6 mois), signal `new_life_period` ; `Life.month_seconds()`, `Upkeep.MINUTES_PER_MONTH`, les repas (`feed_village`), les naissances et la repousse des sentiers la suivent, F8 l'avance. Âges dits en mois et en années (`GameClock.life_text`, « 1 an et demi »), date du bandeau sans le jour (« Printemps · Mois 3 · An 1 »), chronique « Mois 1, an 1, 14 h 05 ». Textes du narrateur et de l'encyclopédie revus (« tous les 6 mois »).
- **Saisons au complet** (demande du PO) : printemps fleuri, avec un aspect d'arbre de plus (`ResourceNode.Look.SPRING`, « fleuri » dans `climats.cfg`, dessins `_spring.png` de `make_trees_v2.py` : fleurs roses du chêne, vert tendre du bouleau et du saule, pousses claires des résineux) et une herbe d'un vert tendre. En hiver, buissons de baies nus (`berry_bush_winter*.png`, `ResourceNode.berry_texture()`) et neige sur les rochers, les buissons et la grotte : couches `_snow.png` de `tools/pixel-art/make_snow_caps.py`, un seul matériau (`ResourceNode.SNOW_MATERIAL`, `set_snow`) réglé par `game.snow_level`, partagé avec la neige des toits (PR #197, fusionnée dans cette branche). Capture : `/mnt/project-files/style-twinbee/environnement/10-saisons-printemps-hiver.png`.
- Captures avant/après : `/mnt/project-files/style-twinbee/environnement/08-couleurs-avant-apres.png`.
- **Couleurs vives, dosage franc** (retour du PO du 22/12 : « je vois pas la diff ») : l'adoucissement ci-dessus ne changeait l'image que de 1,5 %. `COLOR_VIBRANCE` 0,6, `COLOR_SATURATION` 1,1, `COLOR_CONTRAST` 1,06 (🟡 à valider) : environ 5 %. Le réglage s'applique aussitôt à la carte derrière l'écran titre. Capture : `/mnt/project-files/reglage-couleurs/comparaison.png`.
## Les jumelles (demande du PO du 19/12, hors sprint)
« Dur de trouver mon artisan » quand le village a beaucoup de métiers : le bouton des inactifs (#147) devient un bouton **jumelles**.
- Les jumelles gardent le nombre d'inactifs ; un clic déroule dessous une ligne par métier (Inactifs, Villageois, Artisans, Soldats, Chevaliers) avec portrait et nombre ; un clic sur une ligne sélectionne le suivant de ce métier et glisse la vue vers lui ; Échap ou un clic sur les jumelles replie. Voir `docs/09` (« Les jumelles »).
- Code : `game.set_scout_open`, `units_of_class`, `select_next_of_class`, `_focus_unit` (partagé avec `select_next_idle`) ; `get_idle_button()` rend la ligne « Inactifs ». Dessin `icon_binoculars.png` (`make_binoculars.py`), au nouveau style.
- Tests : `test_binoculars` (nouveau), `test_idle` adapté.
- 21/12 (demande du PO) : le chiffre des jumelles devient le **total** des personnages (il donnait les inactifs, d'où « 0 alors qu'il y a 2 villageois ») ; les inactifs restent la première ligne. Suggestion du PO, pas prioritaire : un bouton à part, au doigt qui pointe, pour les inactifs.

## À l'abri dans une ruine (demande du PO du 21/12, hors sprint)
- Un bâtiment qui tombe en ruine avec du monde à l'abri dedans (repos dans une maison, refuge, alarme) les laisse voir : ils errent au hasard sur son sol, restent hors d'atteinte, se sélectionnent ; un ordre les fait sortir par où ils étaient entrés. Voir `docs/05` (« À l'abri dans une ruine »).
- Code : `Unit.shelter_building`, `is_in_ruin`, `outside_position` (enregistrement) ; `find_covers` ne fait pas s'effacer leur propre ruine. Tests : `test_ruin_shelter` (nouveau), `test_binoculars` complété.
- 🟡 Proposé : ils restent protégés dans la ruine (pas de décision du PO sur les coups).
- 🟡 Proposé : liste ouverte jusqu'à un nouveau clic ou Échap ; ligne grisée plutôt que cachée à 0 ; pas de ligne pour la sorcière (elle n'est jamais du village).

## Icônes d'action et têtes de loin
Demande du PO du 19/12 (même journée graphisme) : « j'aimerais voir l'image de la cible plus que l'outil », et la tête des personnages à la place des points quand on dézoome. Pas de ticket GitHub.
### Ce qui est livré
- `tools/pixel-art/make_action_icons_v2.py` (remplace `make_action_icons.py`) : douze icônes de 18 × 18, à l'échelle 1 : planches (`bois`), briques (`pierre`), pépites (`or`), panier (`baies`, gardé à la demande du PO), gerbe (`ble`), cuisse (`viande`), charpente (`chantier`), maison rapiécée (`reparation`), écu fendu (`ennemi`), mur en feu (`siege`), mannequin (`entrainement`), zzz sous la lune (`repos`). Pastille crème bordée de bois rosé, sans noir.
- `Human.activity()` rend ces clés : la nourriture se distingue par la ressource visée (champ, buisson, bête) ou, sans elle, par la charge ; une attaque sur un animal est une chasse (`viande`). `SelectionPanel.TASK_WORDS` suit (« taille la pierre », « moissonne », « chasse », « répare »…).
- `tools/pixel-art/make_far_heads.py` : le buste de chaque humain, sans outil, dans un médaillon (`far_<qui>.png`, 28 × 38). `LodLayer.HEADS`, `head_for()`, `medal_center()` ; bord du médaillon à la couleur du camp (`dot_color`), dessinés du haut vers le bas. Les animaux aussi (demande du PO) : tête de profil du sanglier, du cerf et du lapin, et de leurs petits (`YOUNG_HEADS`), médaillon brun ou rouge. En vue de loin, la pastille d'action passe en haut à droite du médaillon.
- Tests : `test_action_icons` (clés, tailles, position de loin), `test_far_view` (têtes, pillard, médaillon). Atelier régénéré (`build.py` : nouvelles icônes et têtes).
- Planche et captures : `/mnt/project-files/icones-cibles/`.
### Points à surveiller
- Le chevalier vu de loin avait la même tête que le soldat : il porte maintenant un plumet rouge (voir « Érable roux et plumet du chevalier »).
- Les icônes ne sont pas tirées des dessins des ressources : retoucher la grille du script, pas l'atelier.

## Écran titre animé
Demande du PO du 19/12 : « un écran titre dans le thème, avec le nom du jeu et les menus, quelque chose de classe ; en fond, un peu grisée, une carte aléatoire un peu zoomée qui défile vite, comme une caméra de drone ; des séquences aléatoires qui bouclent, avec des changements de saisons, d'animaux, de ville ». C'est aussi le premier point de la charte graphique (textes, menus, boutons). Pas de ticket GitHub.
### Ce qui est livré
- `scripts/charte.gd` (`Charte`) : polices, couleurs, styles des boutons (principal, normal, discret, à bascule), panneaux, nom du jeu, texte sur la carte ([direction artistique § 12.7](../12-direction-artistique.md)). Polices libres ajoutées : Cinzel Decorative, Philosopher (`assets/fonts/`, licences OFL à côté).
- `scenes/main/title_backdrop.gd` (`TitleBackdrop`) : la vitrine, une vraie partie (`game.tscn`) dans un `SubViewport`, avec `Game.showcase` : sans interface (`UILayer` caché et arrêté), sans commandes, sans sauvegarde, sans transparence des dessins, mode libre, sans apocalypses, météo et horloge menées par la vitrine. Elle ne touche ni à `SaveGame.pending`, ni à `Settings.tutorial_requested`, ni à la taille de la vraie carte (`Echelle.map_override` rendu aussitôt). `TitleBackdrop.enabled` (faux dans les tests, `base_test`).
- Village de la vitrine : maisons, ferme, caserne, écurie, camp de bûcheron, hôpital finis (`restore_building`), un chantier de maison, 13 habitants de plus (villageois, artisans, soldats) envoyés récolter ou bâtir.
- Plans, ambiance, nouvelle carte : voir § 12.7. `scenes/main/title_veil.gdshader` : le voile.
- `main.gd` : le menu habillé par la charte, menu à gauche sur écran large (`_layout_menu`), dégradé prune sous le menu, filet d'or sous le titre ; tailles des boutons réduites pour tenir dans 520 pixels.
- Maquette (vidéo filmée par le mode « movie » de Godot) : `/mnt/project-files/ecran-titre/`.
- Tests : `test_title_screen` (27 vérifications : charte sans noir, vitrine sans interface ni commandes, village, globales intactes, plans variés, saisons, nouvelle carte, menu à gauche ou au centre).
### Points à surveiller
- Les images par seconde n'ont pas été mesurées sur une vraie carte graphique (machine de développement sans carte graphique) : à vérifier sur l'ordinateur et le téléphone du PO. Leviers si le téléphone peine : carte de 48 tuiles, moins d'habitants, ambiance coupée.
- Le tirage d'une nouvelle carte gèle l'image environ une demi-seconde, caché par le fondu.

## Petits défauts d'interface (#187, #188, #189)
Retours du test en ligne du 19/12, mis en todo par le PO. Livré dans la même PR que l'écran titre animé, les jumelles et la défense du village (PR 202).
### Ce qui est livré
- **#187** : Échap ferme les Réglages de l'écran titre (`main.gd`, `_unhandled_input`, `close_settings`), même quand la case de la graine a la main (elle garde Échap pour elle : `gui_input` de la case).
- **#188** : la fenêtre « Nouvelle partie » se mesurait avant que son texte soit replié à sa vraie largeur et gardait la hauteur d'un texte en colonne étroite (169 pixels au lieu de 103 dans le test). Largeur de lecture fixe (`CONFIRM_TEXT_WIDTH`, 480 pixels), puis `reset_size()` et `move_to_center()` (`_popup_confirm`).
- Trouvé en route : avec la charte, le texte prune de cette fenêtre tombait sur le fond gris par défaut des fenêtres de Godot, presque illisible. `Charte.panel_theme()` habille désormais les fenêtres de confirmation : parchemin (`AcceptDialog`), cadre de bois sombre et titre d'or (`Window`).
- **#189** : pas un défaut du jeu. Vérifié sur la version en ligne dans Chromium avec de vrais événements de molette (Playwright) : l'encyclopédie défile et la carte zoome. Le pilotage à distance du test du 19/12 ne produisait pas de vrais événements de molette. Un test garde le zoom à la molette.
- Tests : `test_title_windows` (11 vérifications).
- Recette : [`tests/acceptation/RESULTATS-2026-12-19-petits-defauts.md`](../../tests/acceptation/RESULTATS-2026-12-19-petits-defauts.md), captures dans `/mnt/project-files/petits-defauts-interface/`.
### Points à surveiller
- Le Godot sans écran des tests ne sait pas viser un élément d'interface à la souris (aucun survol) : le défilement de l'encyclopédie à la molette n'a pas de test automatique, seulement la recette.

## Après le sprint 21 : la défense du village
Retour du PO du 19/12 (décision 85) : « les soldats ne bougeaient pas et à 10 m la ville était en feu ». Un soldat arrêté n'attaquait que l'ennemi qu'il voyait (15 m) ; un bâtiment frappé ne faisait qu'une alerte.

### Ce qui est livré
- `Game.call_defenders` (branché sur `Building.attacked`) : un ennemi frappe un de vos bâtiments ; les vigilants (soldats, chevaliers) à `[village] defense` mètres ou moins de l'agresseur l'attaquent sans ordre (`attack(foe, false)`), puis reprennent leur tâche. `Game.call_for_help` (l'entraide) prend aussi les vigilants à cette distance quand un villageois est frappé ; les villageois gardent 10 m.
- Qui ne vient pas (`Game._can_answer`) : ceux qui se battent déjà (l'ennemi tout proche passe avant), ceux qui fuient, qui sont à l'abri, qu'on envoie ailleurs (décision 20) ou qui attaquent un bâtiment ennemi sur ordre (Conquête).
- Récit `defense` (la première fois), bulles `defense`, articles « Le combat » et « Courage » (`{defense.distance}`).
- Tests : `test_defense` (13 vérifications : soldat qui récolte à 45 m, chevalier à 70 m, soldat à 125 m qui reste, ordre de déplacement, combat en cours, villageois à 20 m, récit, Maison commune sauvée, reprise de la récolte, villageois défendu à 60 m).

### Valeur proposée (🟡, à régler en jouant)
- 100 m (`resources/distances.cfg`) : un soldat (3,7 m/s) les parcourt en 27 s. Le PO proposait « 200 m au plus » : c'est un tiers de la carte (576 m), qui viderait les camps éloignés à chaque pillard.

## Érable roux et plumet du chevalier
Demande du PO du 19/12 (journée graphisme), validée avant de tester chez lui. Pas de ticket GitHub.
### Ce qui est livré
- **Érable roux**, sixième espèce d'arbre (`resources/arbres.cfg [erable]`, part 10 % ; les autres parts baissent un peu : chêne 27, sapin 22, bouleau 18, pin 13, saule 10). Dessins `tree_erable_<taille>{,_spring,_autumn,_winter,_stump}.png` tirés par `make_trees_v2.py` (`make_erable`) : cime en œuf plus étroite en haut, tronc gris lisse (`BARK_MAPLE`) qui se fourche ; printemps vert tendre semé de fleurs rouges (`spring_touch`), été vert un peu olive, automne rouge vif avec une touffe sur quatre orangée, hiver nu. Les dessins des cinq autres espèces sont identiques (même tirage).
- Aucun code de jeu ne change : l'espèce est lue dans `arbres.cfg`. Pas d'érable près de la Maison commune à exclure : sa cime est moins large que celle du saule.
- **Plumet du chevalier** : `make_far_heads.py` plante un plumet rouge dans une douille dorée sur le casque, dans le médaillon seulement (`far_knight.png`) ; il dépasse au-dessus du cercle comme le chapeau de la sorcière. Le dessin du chevalier en jeu ne change pas.
- Encyclopédie (`bois`, `saisons`, `commandes`), docs 06, 07, 09, 12, atelier (`build.py`), plan de recette.
- Tests : `test_trees` passe à six espèces (nom « Érable roux », dessins de chaque saison et souche).
### Points à surveiller
- 🟡 Couleur du plumet : rouge, comme le bord des médaillons ennemis ; il est hors du cercle, sur le fond de la carte. À changer dans `PLUME_COLORS` si le PO le préfère doré ou blanc.
- 🟡 Part de l'érable (10 %) et nouvelles parts des autres espèces.

## Réglages lisibles (demande du PO du 20/12)
Le PO lisait mal les Réglages de l'écran titre : texte prune de la charte sur le fond sombre d'avant la charte, aides encore assombries (`modulate` 0,8), fond légèrement transparent.
### Ce qui est livré
- Fond plein, parchemin crème (`Charte.panel_box()`, `bg_color = Charte.CREME`, opaque) : le titre du jeu ne transparaît plus.
- Titre « Réglages » en bois sombre ; aides en prune adouci (`HELP_COLOR = Charte.PRUNE_MOYEN`, plus de `modulate`).
- Test : `test_title_windows` vérifie le fond opaque et le contraste de chaque texte (au moins 4,5:1, règle WCAG ; le pire est à 4,7:1). 13 vérifications.
- Capture avant/après : `/mnt/project-files/reglages-lisibles/avant-apres.png`.

## Musique et bruitages 8 bits (#59, demande du PO du 19/12)
Le PO veut du 8 bits médiéval, des signaux codés plutôt qu'enregistrés, une musique qui change brutalement sur les événements, et des bruitages par-dessus (décision 86). Il donnera des mélodies à une voix et des idées (gamme, accords), en notation ABC. Référence : [docs/13](../13-musique-et-bruitages.md).
- **Atelier** `tools/music/` : `chiptune.py` (moteur numpy : deux carrés, triangle en 16 marches, bruit 15 bits, enveloppes en 16 niveaux), `partitions.py` (les sections en ABC, les accords, la batterie en grilles de 16 pas, les bruitages), `build.py` (OGG 22 050 Hz mono dans `assets/shared/audio/` et `resources/musique.cfg`). Lancer `python3 -B tools/music/build.py` après chaque changement de partition, puis `godot --headless --import`.
- **Sections** : paix (ré dorien, 96), nuit (berceuse, 76), alerte (1 mesure, puis tension), tension (ré phrygien, 120), combat (ré mineur harmonique, 150), victoire (une fois, puis le calme), défaite (une fois, puis le silence). Une boucle est rendue deux fois, on garde le second passage : raccord sans couture.
- **Chef d'orchestre** `scripts/music.gd` (`Music`, un nœud de la partie, `game.music`, absent du showcase de l'écran titre) : `play(section, "brutal" | "mesure")`, `wave_warned`, `wave_started`, `wave_repelled`, `fight`, `set_night`, `game_over`, `sfx(nom, position)`. Temps réel (`Time.get_ticks_msec`, `fake_time` pour les tests) : la musique ignore la pause et la vitesse de jeu. Combat lancé par un coup entre humains de camps différents ou sur un bâtiment ; retour au calme 15 s après le dernier coup (🟡) s'il n'y a pas de vague.
- **Bruitages** : hache, pioche (`_on_struck`), marteau (chantier, réparation), pièce (unité produite par un bâtiment du joueur), épée, coup (bête), foudre, écroulement. `AudioStreamPlayer2D` (8 voix, portée 1 400 px 🟡, délai par son).
- **Bus** « Musique » et « Bruitages » déclarés dans `default_bus_layout.tres` : créés par le code, ils restaient muets dans la version web (Godot 4.3 y joue les sons en « samples » Web Audio). Vérifié dans Chromium : le signal sort, 0,5 à 0,7 crête.
- **Réglages** : `Settings.music_level` et `sfx_level` (coupé, doux, normal, fort ; normal par défaut, section `[son]` de `reglages.cfg`), sur l'écran titre et dans le menu de la partie ; `Music.apply_volumes()`.
- **Écran titre** : la section « titre », le thème sans basse ni batterie ; en partie, « paix » le reprend avec la basse, le charleston et un clap électronique (`c`), couches de batterie séparées par `+` (demande du PO du 20/12). Le navigateur coupe le son jusqu'au premier geste : `web/shell.html` suit les contextes audio et les réveille au premier clic, touche ou doigt, même pendant le chargement, puis pose `window.eoeAudioWoke` ; l'écran titre (`main.gd`, dix fois par seconde) relance alors le thème depuis son début.
- Tests : `tests/test_music.gd` (37 vérifications) ; suite complète verte dans les deux passes (2 203 vérifications). Article d'encyclopédie `musique.md` (thème « Le village »).
- À venir (#59) : les mélodies du PO, l'ambiance (oiseaux, grillons, vent, pluie), la musique des apocalypses, la sorcière, le cri du sanglier, le dépôt, l'ordre donné, les voix.

## Le séisme cataclysmique (demande du PO du 20/12)
Le PO a vu un séisme en jeu : « c'était très mignon », mais c'est un cataclysme, « il ne faut pas hésiter à faire fort ». Il a demandé des failles persistantes et plus grandes, en chemins aléatoires, larges de 2 à 3 m, infranchissables ; tout ce qui s'y trouve détruit ; des débris à ramasser selon ce qui a été englouti ; les vibrations qui fragilisent les bâtiments. Pas de ticket GitHub.
### Ce qui est livré
- `Cracks` (`scenes/world/cracks.gd`) : `setup_fault()` tire un chemin qui traverse l'épicentre (deux bras de `faille_longueur` m par point de magnitude, branches dès magnitude 4, serpente sans se replier, contourne les tuiles interdites), géométrie en tuiles (`tile_lines`), `contains()`, `blocked_cells()` (au moins 0,4 tuile de chaque côté : aucun passage en diagonale), `tiles()`, `nearest_edge()`, `points_beside()`, `to_dict()` et `restore_fault()`. Dessin en profondeur (demande du PO du 20/12, « un effet de profondeur ») : ombre et lèvre de terre éboulée avec cailloux sur l'herbe, puis le trou (nœud « Trou », `clip_children`) où des copies du trou décalées vers le bas, une par strate (`STRATA`, tous les `DEPTH_STEP` = 5 px), montrent la paroi du fond qui descend de la terre éclairée au prune du gouffre ; effilé au bout. Les répliques gardent les fissures fines, qui s'effacent (`setup()`).
- `Game._open_fault()` : cases bloquées (`_blocking`, les personnages recalculent leur chemin), tuiles interdites (`_fault_tiles`, vérifiées par `can_place`, les filons et les débris) ; bâtiments touchés effondrés (chantiers détruits), ressources englouties (`SaveGame._remove_resource`), personnages tués (pas à l'abri, pas la sorcière), corps posé au bord. `fault_width()`, `fault_origin()` et `_fault_forbidden()` (la Maison commune, une tuile de marge), `quake_wear()` (fragilisation), `restore_fault()`, `get_faults()`, `in_fault()`.
- Débris : `ResourceNode.debris` (tas de rondins, de pierres, d'or ; `is_tree()` remplace les tests « arbre » qui se faisaient sur le type bois : saisons, vent, oiseaux, faune, sorcière, transparence, éclairs, lucioles), dessins `tools/pixel-art/make_debris_v2.py` (`debris_wood/stone/gold.png`, 84 × 56, échelle 1) ; se traversent, disparaissent vides ; icône bois de loin.
- Sauvegarde : `failles` (lignes en tuiles, largeur, magnitude) et `debris` par ressource.
- Réglages `[seisme]` : `faille_longueur`, `largeur_min`, `largeur_max`, `debris_batiment`, `debris_ressource`, `tas`, `fragilise`.
- Encyclopédie « Le séisme » et narrateur réécrits ; docs/08 § 8.4 ; recette dans `PLAN.md`.
- Tests : `test_earthquake` (71 vérifications).
### Points à surveiller
- Choix de Claude, à valider par le PO : la faille épargne la Maison commune (sinon une partie avec objectif serait perdue d'un coup) ; les personnages dans la faille meurent (« tout ce qui s'y trouve est détruit ») ; un bâtiment englouti reste en ruine (règle des ruines) en plus de ses débris.
- Les failles s'accumulent sur une longue partie : sur une carte de 192 tuiles, une faille de magnitude 5 fait au plus 160 m. Une région peut se retrouver isolée si plusieurs failles se croisent.

## Le mode Cataclysme (demande du PO du 20/12)
Le PO a demandé, à côté du Village paisible, un mode « Cataclysme » où l'on lance un type de cataclysme à la fois, « super pour tester ». Pas de ticket GitHub.
### Ce qui est livré
- `GameModes.CATACLYSM` (« cataclysme »), section `[cataclysme]` de `resources/modes.cfg`, `Settings.MODES` ; à l'écran titre, les quatre modes passent sur deux lignes (`GridContainer`, boutons de 200 px : quatre de front débordaient du menu de 520 px).
- `Game._build_cataclysm()` : planificateur des apocalypses à « jamais » (rien n'arrive seul), bouton « Alarme », bouton « Cataclysme » qui ouvre et ferme `CataclysmPanel` (`scenes/ui/cataclysm_panel.gd`, en bas à gauche, ajouté aux obstacles du narrateur). `Game.trigger_cataclysm(type, force, signes)` passe par `Apocalypses.trigger()` au centre de l'écran (la position de la caméra, ramenée sur la carte) et refuse tant que le précédent n'est pas arrivé.
- Le panneau liste `Apocalypses.KINDS` : un nouveau type d'apocalypse y apparaîtra seul.
- Encyclopédie « Les modes de jeu » et « Les apocalypses », aide du réglage « Apocalypses », docs/08 et 09, recette dans `PLAN.md`.
- Tests : `test_cataclysm` (23 vérifications) ; `test_peaceful` compte quatre modes.
### Points à surveiller
- Choix de Claude, à valider par le PO : le cataclysme frappe au centre de l'écran (pas de clic sur la carte) ; force de 1 à 5, 3 par défaut ; les signes cochés par défaut ; les répliques du séisme suivent comme en partie normale et n'empêchent pas d'en déclencher un autre.
- La sorcière ne vient pas dans ce mode (elle n'a rien à prévoir). La chute de la Maison commune n'y arrête pas la partie (pas d'objectif) ; depuis le 20/12, « Le village a disparu » l'arrête quand il ne reste plus personne (voir plus bas).

## Retours de la version en ligne (20/12, après les PR 209 à 212)
Avis : `/mnt/project-files/impressions-seisme-en-ligne/AVIS.md`. Le PO garde la ruine posée sur la faille et la profondeur qui dépend du sens (« le cerveau interprète »). Corrigés :
- **Séisme en forêt** : les arbres à `arbres_abattus` m (8 🟡) des bords de la faille tombent aussi (`ResourceNode.topple()`, souche, pas de récit d'abattage), leur bois part en débris : la faille se voit.
- **Panneau Cataclysme sous le menu « Construire »** : `Game._update_cataclysm_panel()` le replie tant qu'une fiche ou un menu occupe la colonne de gauche ; le rouvrir par son bouton vide la sélection.
- **Écran titre au premier lancement** : la phrase « Première partie ? » passe à la ligne (460 px) au lieu d'élargir le menu, qui débordait à gauche.
- **Épicentre** (décision du PO : « c'est possible, mais la probabilité doit être faible que ça tombe sur le centre-ville ») : `Apocalypses.epicenter_offset()` tire dans l'anneau de 40 à 120 m (`zone loin_du_centre`), sauf une fois sur dix (`pres_du_centre`) dans le disque du centre. La faille épargne toujours la Maison commune ; ses vibrations peuvent encore la ruiner.
- Correctif : `_cracks` gardait des fissures libérées, et le filtre typé échouait au séisme suivant.
- Tests : `test_earthquake` (79), `test_cataclysm` (26), `test_title_screen` (29).

## Le séisme : sons, ferme engloutie, village disparu (20/12, soir)
Retours du PO sur la version en ligne :
- **La ferme engloutie** (« La ferme est détruite ? ») : sa ruine (le dessin du champ en chaume, clôture comprise) restait intacte par-dessus la faille. `Game._swallow_building()` : une ferme avalée est détruite, puis retirée avec son champ (`SaveGame._remove_resource`) ; les autres bâtiments gardent leur ruine sur la faille (décision du PO). `Game.is_gone()` pour les tests. À noter : une ferme détruite autrement (ennemis, usure) a toujours le dessin d'un champ en chaume.
- **Les sons** (« ça manque de son de tremblement, de bruit de destruction et d'une musique qui montre l'alerte ») : bruitages `grondement` et `fracas` (`tools/music/partitions.py`), section `seisme` (ré phrygien, 132). `Music.sfx()` prend un volume ; `Game.quake_volume_db()` (−3 dB par point sous 5, plus doux loin de la caméra). Aux signes : grondement −12 dB, `Music.quake_warned()` (alerte puis tension) ; au choc : grondement (−6 dB pour une réplique), fracas si la faille avale quelque chose, `Music.quake_struck()` (section `seisme`, `QUAKE_MUSIC` = 20 s 🟡, puis le calme, ou la tension si une vague est annoncée : `wave_coming`). Pendant un combat, la musique ne change pas.
- **Le village disparu** (« ça détruit la maison mère et tout le monde ; en général le jeu s'arrête ? », décision du PO : écran de fin avec Rejouer) : `Game.village_gone()` (plus un habitant, aucun bâtiment debout qui produise ce qu'on peut payer, file vide) et `_check_village_gone()` (après une mort, à la chute de la Maison commune ; pas au tutoriel). Mode Cataclysme : `end_game(false, …, "Le village a disparu")` ; ailleurs : la défaite. `EndScreen.show_end()` prend un titre.
- Tests : `test_earthquake` (83), `test_music` (47), `test_cataclysm` (31).
