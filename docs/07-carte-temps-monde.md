# 7. La carte, le temps et le monde

[← Sommaire](README.md)

Statuts : 🟢 en jeu · 🔵 décidé par le PO · 🟡 proposé, à régler · ⚪ à définir.

## 7.1 La carte
| Caractéristique | En jeu aujourd'hui 🟢 | Prévu | Source |
|---|---|---|---|
| Taille | 192 × 192 tuiles de 128 × 64 pixels, une tuile fait 3 m de côté : la carte mesure 576 m (#132). Réglable dans `resources/carte.cfg` (128 × 128 si le mobile ne suit pas) ; les tests jouent sur 32 × 32 avec les ressources semées au hasard d'avant, et sur une graine fixe 🟢 | — | #124, #132 |
| Génération 🟢 | Un paysage tiré d'une graine (`scripts/map_gen.gd`, #132) : massifs de forêt par bruit (27 % de la carte), arbres serrés à 82 % avec trouées et clairières, petits bosquets dans les prés, collines (12 %, dessinées plus claires, la pierre y affleure), groupes de 4 à 7 rochers d'or et de pierre (3 de chaque pour 100 × 100 tuiles), à 120 m au moins de la Maison commune (décision 100). Maison commune tirée dans le milieu de la carte. Départ équitable : rien à moins de 21 m, un bois de 14 arbres au moins entre 27 et 45 m, 3 rochers d'or et 3 de pierre entre 42 et 60 m (décision 100), les baies tout près ; à 11 tuiles ou moins de la Maison commune, pas de grand arbre ni de saule pleureur (ils deviennent adultes ou bouleaux), pour que leur feuillage ne cache pas les villageois au départ (#167, `carte.cfg [depart] zone_sans_grand_arbre`). Tout pré est relié au village : une poche fermée de 6 tuiles au plus est comblée d'arbres, une plus grande ouverte par un passage. Faune du départ : 6 meutes, 8 lapins, 6 cerfs. Toutes ces valeurs 🔵 (validées par le PO, 16/12) | — | #132 |
| Graine 🟢 | Une même graine donne la même carte. Affichée dans le menu de la partie, avec « Rejouer cette carte » ; se choisit dans les réglages de l'écran titre (vide : au hasard). Le narrateur la donne la première fois que la caméra s'éloigne de 120 m du village | — | #132 |
| Grottes 🟢 | Une colline de roche de 10 × 8 tuiles (30 × 24 m), avec une entrée de 2 tuiles sur sa face avant (`scenes/entities/cave.gd`, #133). Une grotte pour 100 × 100 tuiles (4 sur la grande carte), à 30 tuiles au moins de la Maison commune et à 40 tuiles l'une de l'autre, sur les collines de préférence ; 6 à 10 rochers de pierre autour ; l'entrée toujours dégagée et reliée au village. On la contourne et on ne bâtit pas dessus. **Repaire** : les premières meutes vivent dans les grottes (une par grotte), les autres autour d'un arbre ; la meute tourne devant l'entrée. **Abri** : 20 humains au plus, invisibles et hors d'atteinte, qui ne travaillent plus ; refusé tant qu'une meute vivante l'habite (« Une meute vit dans cette grotte ») ou quand elle est pleine. Clic sur la grotte : sa fiche (habitants, humains à l'abri, « Faire sortir »). Toutes ces valeurs 🔵 (validées par le PO, 16/12 ; `carte.cfg [grottes]`, capacité dans `cave.gd`) | servira d'abri pendant les apocalypses (#60), sauf le séisme ; loups et ours (#79) | #133 |
| Sol | Herbe, tirée d'un atlas de 1024 × 512 qui se répète toutes les 8 tuiles, sans couture visible ; sa teinte suit la saison (#72). Nouveau style : une prairie pastel en grands aplats, touffes claires, fleurs et cailloux pastel, sans grain (`tools/terrain/generate_grass.py`, choix du PO : la prairie plutôt que le sable). Collines, sous-bois, sentiers (sable et terre battue claire), herbe sèche, flaques bleutées et neige lilas sont teintés par le shader du sol (`scenes/world/ground.gdshader`) ; hors de la carte, une brume lilas. Pas de noir dans le décor. Depuis #130, toute la carte est dessinée d'un seul bloc par un shader (`scenes/world/grass.gdshader`), plus une image par tuile | sols des autres climats : sable, neige 🔵 | #72, #130 |
| Performances 🟢 | Budget (#130) : 60 images par seconde sur ordinateur, 30 sur mobile ; F9 affiche le compteur et l'objectif (vert, orange, rouge). Index spatial en cases de 8 tuiles (`scripts/spatial_grid.gd`) pour la ressource voisine, les arbres qui cachent un personnage, la ressource sous le doigt, l'écartement des personnages et la vue de loin. Hors de l'écran, le décor dort : vent dans les arbres et les touffes, nuages et oiseaux autour de la vue seulement ; les personnages lointains vivent mais ne sont plus animés ; le moteur ignore les arbres et les rochers (`OffscreenCuller`) et les bancs de poissons (#259). Si le jeu reste sous 60 % du budget pendant 15 s, le compteur F9 le signale avec un conseil ; le narrateur n'en parle plus au joueur (#150) 🟢 | — | #130 |
| Extérieur de la carte | Une brume lilas (`#b2a2c4`), sans bordure ; la caméra n'est pas bloquée au bord | — | #36 |
| Distances | Toutes en mètres dans `resources/distances.cfg` (#129) : baies entre 15 et 21 m du centre de la Maison commune, arbres des meutes à 27 m au moins, gibier à 21 m au moins ; alerte des meutes 9 m, laisse 18 m ; le gibier s'inquiète à 6 m et fuit sur 9 m ; à l'abri du froid à 9 m d'un bâtiment ; ressource voisine à 12 m ; deuil et joie à 15 m 🟡 valeurs proposées au PO | | #129 |
| Contenu au départ | Maison commune de 6 × 6 tuiles (#125), 3 villageois autour d'elle, un bosquet de baies, puis les forêts, les gisements et la faune de la ligne « Génération ». Sur la petite carte des tests : Maison commune en (5, 10), 15 arbres, 8 rochers d'or et 8 carrières | — | #36, #42, #51, #70, #71 |
| Obstacles | Recherche de chemin (#131) : arbres, rochers et bâtiments se contournent, sur une grille de cases de 1,5 m (voir [Humains](03-humains.md)) 🟢 | la mer et les lacs se contournent 🟢 (#73) ; rivière, gués et ponts plus tard 🔵 (décision 33) | #73, #131 |
| Eau 🟢 | La mer sur le bord le plus proche de la Maison commune (en Conquête, jamais du côté du camp ennemi), large de 8 % 🟡 du côté (46 m), sa côte ondule de 5 tuiles 🟡 ; 3 lacs 🟡 sur la grande carte, de 18 à 36 m 🟡 de large, à 78 m 🟡 au moins du village. Une plage de sable la borde, l'écume va et vient, des reflets courent sur l'eau. Personne n'y passe, on n'y bâtit pas, rien n'y pousse ; un ordre dans l'eau s'arrête sur la rive ; depuis le sprint 23, les bateaux y naviguent et deux bâtiments se posent sur la rive (§ 7.8) ; les bêtes n'arrivent pas par la mer, les pillards si, en barque, depuis le 22/12 (#230). Le narrateur la présente la première fois que la caméra s'en approche (décision 90) | rivière et gués (décision 33) ; des îlots au large depuis le 22/12 (#228, § 7.8). La côte est frappée par le tsunami (#76, 🟢 depuis le 21/12, docs/08 § 8.8) | #73 |
| Traces | Fissures du séisme, cratères et débris des apocalypses ([Apocalypses](08-apocalypses.md)) 🟢 | — | #60 |
| Sentiers | L'herbe s'use là où les personnages (humains et animaux) passent souvent : herbe foulée, sentier avec quelques cailloux, puis terre battue, avec des bords irréguliers qui ne dessinent pas les tuiles. Elle repousse d'un état par mois sans passage (`scripts/trails.gd`, dessin par le shader du sol). Seuils 10, 33, 83 passages et repousse d'un état par mois (décision du PO, 15/12) ; un passage = un personnage qui entre sur la tuile 🟡. Sur un sentier ou de la terre battue, on marche 10 % plus vite (décision du PO) | — | #97 |

## 7.2 Le calendrier et les vitesses de jeu (#57)
🟢 En jeu depuis le sprint 12 : l'horloge (`scripts/game_clock.gd`), la vitesse de jeu dans le menu de la partie, la date dans le bandeau. Débogage : F6 passe au moment suivant de la journée, F8 avance d'une période de vie (6 mois).

| Règle | Valeur | Statut |
|---|---|---|
| Vitesse de jeu | Rapide, normale ou lente, choisie dans le menu de la partie (bouton « Menu »). Elle peut changer en cours de partie, et reste choisie pour la partie suivante. | 🔵 🟢 |
| Un mois | Calendrier rapide (choix du PO du 19/12) : 2 min 30 (rapide), 5 minutes (normale), 10 minutes (lente). Une saison dure 15 minutes et une année une heure en vitesse normale. | 🔵 🟢 |
| Ce que la vitesse change | Tout le jeu, comme dans Age of Empires II : les personnages, la production et le calendrier accélèrent ou ralentissent ensemble (le temps du moteur, ×0,5, ×1 ou ×2). La caméra garde sa vitesse. | 🔵 🟢 |
| Un mois | 1 journée (5 minutes). | 🔵 🟢 |
| Période de vie | 30 minutes de jeu, soit 6 mois du calendrier (`GameClock.LIFE_PERIOD_SECONDS`) : l'âge, la santé, l'expérience, l'usure des bâtiments, les repas du village, les naissances des animaux et la repousse des sentiers gardent le rythme d'avant le calendrier rapide (choix du PO). Les âges s'affichent en mois et en années du calendrier (« 1 an et demi »). | 🔵 🟢 |
| Une journée | 2/3 de jour, 1/3 de nuit. L'aube dure les premiers 6 % de la journée, le crépuscule commence à 58 %. Pour l'heure affichée, midi tombe au tiers de la journée : le jour se lève à 4 h, la nuit tombe à 20 h 🟡. | 🔵 🟢 |
| Une saison | 3 mois. | 🔵 (en climat tempéré) |
| Une année | 12 mois. | 🔵 🟢 |
| Signaux | aube, midi, crépuscule, nuit, nouveau jour, nouveau mois, nouvelle saison, nouvelle période de vie. | 🔵 🟢 |
| Affichage | Une icône soleil ou lune qui avance sur un petit cadran, et la date : « Mois 3 · An 1 », en haut à droite. Une icône de météo à côté (#58). La partie commence au matin du premier jour. | 🔵 🟢 |

Ce que cela donne en temps réel 🔵 :

| Vitesse | 1 mois | 1 journée | dont nuit | 1 saison | 1 année | Une vie (8 à 12 périodes de vie, 4 à 6 ans du calendrier) |
|---|---|---|---|---|---|---|
| Rapide | 2 min 30 | 2 min 30 | 50 s | 7 min 30 | 30 min | 2 h à 3 h |
| Normale | 5 min | 5 min | 1 min 40 s | 15 min | 1 h | 4 h à 6 h |
| Lente | 10 min | 10 min | 3 min 20 s | 30 min | 2 h | 8 h à 12 h |

🔵 **Ce qui suit les périodes de vie** : l'âge, la santé, l'alimentation et l'usure des bâtiments. Dans ces pages et dans `resources/vie.cfg`, leur « mois » est une période de vie de 30 minutes de jeu, soit 6 mois du calendrier.

🔵 **Ce qui se compte en secondes de jeu** : la récolte, la construction, la production, la fatigue et l'entraînement. La vitesse les accélère autant que le calendrier : en rapide, un villageois récolte deux fois plus vite et le mois passe deux fois plus vite. Le travail fait en un mois reste donc le même à toutes les vitesses.

## 7.3 Le jour et la nuit (#57)
| Règle | Valeur | Statut |
|---|---|---|
| Lumière | Aube rosée, jour neutre, crépuscule orangé, nuit bleutée. La nuit n'est jamais noire : au moins 62 % de la lumière du jour. L'interface n'est pas teintée. | 🔵 🟢 |
| Ombres | Elles tournent et s'allongent selon l'heure ; ombres fixes si c'est trop coûteux. Aujourd'hui, les ombres restent fixes (elles sont dans les dessins) ; des ombres tournantes demanderaient de séparer l'ombre de chaque dessin. | 🔵 🟡 |
| Ambiance de nuit | Fenêtres de la Maison commune éclairées (tirées par `make_town_center_v2.py`), lucioles près des arbres, anneau de sélection qui garde sa couleur du jour. | 🔵 🟢 |
| Animaux | Plus nombreux et plus actifs ; les sangliers s'éloignent davantage ; les nouveaux arrivent surtout la nuit. En jeu : ils bougent 1,5 fois plus souvent, et les sangliers errent jusqu'à 2,1 tuiles de leur arbre au lieu de 1,5 🟡. Les naissances suivent les périodes de vie (#69). | 🔵 🟢 |
| Froid | −10 % sur les forces, fatigue 1,5 fois plus rapide. Pas d'effet près de la Maison commune ou d'un bâtiment. Dépend du climat et de la saison. En jeu : −10 % sur la récolte et l'attaque, à plus de 3 tuiles d'un bâtiment debout 🟡 ; la fatigue monte aussi plus vite (#65). Une bulle « Brrr, il gèle… ». | 🔵 🟢 |
| Annonce | Un toast à la tombée de la nuit (« La nuit tombe »), et le narrateur la première fois. | 🔵 🟢 |

## 7.4 Les saisons et les climats (#72)
🔵 Un seul climat par carte ; il décide des saisons. On commence par le tempéré.

🟢 En jeu depuis le sprint 12 (`scripts/climate.gd`) : le climat tempéré, choisi dans les réglages de l'écran titre (les autres sont listés, grisés, « bientôt »). Tout est dans `resources/climats.cfg`, modifiable sans toucher au code. La partie commence au printemps ; la saison s'affiche avec la date (« Printemps · Mois 1 · An 1 »), un toast annonce chaque nouvelle saison (« L'hiver arrive ») et le narrateur l'explique la première fois. Pendant le premier mois de la saison, l'herbe change de teinte peu à peu et les arbres changent un par un 🟡.

| Saison (tempéré) | Froid 🟡 | Météo la plus fréquente 🟡 | Décor 🟢 |
|---|---|---|---|
| Printemps | la nuit | pluie, nuages | herbe d'un vert tendre, chênes en fleurs, bouleaux et saules vert tendre, érables semés de fleurs rouges, pousses claires des résineux (nouveau style), papillons et lucioles |
| Été | aucun (nuits douces) | soleil, canicule, orages | herbe un peu jaunie |
| Automne | la nuit | nuages, pluie, vent, brouillard | herbe roussie, arbres roux, érables rouge vif, feuilles qui tombent ; plus d'insectes |
| Hiver | jour et nuit, loin des bâtiments | neige, nuages | herbe terne, feuillus nus, résineux enneigés, buissons de baies nus ; neige sur les rochers, les buissons et la grotte (couches `_snow.png` de `make_snow_caps.py`, un seul réglage `ResourceNode.set_snow`) ; plus d'insectes |

Le froid est celui de la nuit (#57) : −10 % de force loin des bâtiments. Les arbres d'automne et d'hiver ont leurs propres dessins, tirés avec ceux d'été par `tools/pixel-art/make_trees_v2.py` (nouveau style). Rien ne pousse dans les fermes en hiver et les baies donnent 25 % de plus en été 🟢 (#71) ; les naissances plus nombreuses au printemps restent à faire 🔵 (#69).

| Climat | Saisons | Météo typique | Nuits |
|---|---|---|---|
| **Tempéré** (le premier) | printemps, été, automne, hiver, de 3 mois chacun | pluie, brouillard, neige en hiver | fraîches, froides en hiver |
| Méditerranéen | été chaud et sec, hiver doux | canicule, orages | douces |
| Tropical | saison sèche, saison des pluies | fortes pluies, orages, tornades | chaudes |
| Désertique | presque pas de saisons | canicule, tempêtes de sable | très froides |
| Nordique | été court, long hiver | neige, blizzard | glaciales |

Le climat règle 🔵 : la durée des saisons, la fréquence de chaque temps, le froid des nuits, les apocalypses les plus probables (par exemple les tornades en climat tropical), le décor (sol, arbres).

Effets des saisons 🔵 :
- **hiver** : froid permanent, peu de nourriture, rien ne pousse dans les fermes en climat tempéré ;
- **printemps** : davantage de naissances d'animaux ;
- **été** : baies plus abondantes, nuits douces ;
- **décor** : feuilles d'automne, neige au sol, arbres nus en hiver.

## 7.5 La météo (#58)
🔵 Tous les temps sont possibles, et ils changent le jeu. Ils s'enchaînent avec des transitions douces, jamais de neige juste après une canicule 🔵.

🟢 En jeu depuis le sprint 12 (`scripts/weather.gd`). Durées, voisins, fréquences, effets et foudre sont dans `resources/meteo.cfg`, modifiable sans toucher au code ; le climat (#72) donne les fréquences de chaque saison. Chaque temps dure de 2 à 10 minutes de jeu selon le temps, la transition 30 secondes 🟡. Un toast l'annonce (« Il pleut », avec l'icône), l'icône du temps s'affiche à côté de l'horloge, et le narrateur explique chaque temps la première fois. Débogage : F7 passe au temps suivant. Les gouttes, les flocons et le brouillard (un voile blanc) se dessinent sous l'interface ; la neige, les flaques et l'herbe jaunie se dessinent sur le sol par un seul shader (`scenes/world/ground.gdshader`).

| Temps | À l'écran 🔵 | Effet sur le jeu 🔵 (décision 47) |
|---|---|---|
| Grand soleil | — | — 🟢 |
| Nuageux | plus d'ombres de nuages (jusqu'à 9), lumière un peu grise 🟢 | — |
| Vent fort | arbres et herbe plus agités (vent ×2,4), nuages plus rapides 🟢 | un incendie se propage plus vite (avec #60) |
| Brouillard | voile qui se lève dans la matinée : épais la nuit et à l'aube, il s'éclaircit jusqu'au milieu de la matinée 🟢 | on voit moins loin : vue −40 % au plus épais 🟢 |
| Pluie | gouttes, sol plus sombre, flaques ; le sol se mouille en 1 minute et sèche en 4 🟢 | vitesse −10 %, récolte −10 % 🟢 |
| Orage | pluie forte, éclairs (toutes les 6 à 14 secondes), tonnerre avec le son (#59) 🟢 | usure des bâtiments ×1,5 ; une fois sur 10, l'éclair frappe un arbre (il perd la moitié de son bois) ou un bâtiment sous 50 % d'entretien (40 dégâts) 🟢, au plus une frappe par minute 🟡 ; vitesse −10 %, récolte −15 % 🟡 ; peut faire naître une tornade (avec #60) |
| Neige | flocons, sol qui blanchit peu à peu (3 minutes), puis fond (5 minutes) ; les touffes d'herbe disparaissent dessous 🟢 | déplacements −20 %, même froid que la nuit (même le jour, loin des bâtiments), usure ×1,25 🟢 |
| Canicule | air qui ondule, lumière chaude, herbe qui jaunit (4 minutes) 🟢 | récolte −10 % en plein soleil (pas la nuit) 🟢 ; fatigue ×1,3 avec #65 |

Les probabilités sont regroupées dans un réglage (`resources/meteo.cfg`) 🟢, et dépendent du climat et de la saison (#72).

## 7.6 Le monde vivant (#51)
🔵 Toujours quelque chose qui bouge discrètement, sans gêner la lecture du jeu. Un interrupteur « Ambiance » et un réglage d'intensité dans le menu.

🟢 En jeu depuis le sprint 12 (`scenes/world/ambience.gd`) : les quatre lots, l'interrupteur « Ambiance » et l'intensité (discrète ×0,5, moyenne ×1, forte ×1,6) dans le menu de la partie, gardés d'une partie à l'autre. F9 affiche les images par seconde, pour mesurer la fluidité.

| Lot | Contenu 🔵 (décision 48) |
|---|---|
| 1. Ciel et vent | Ombres de nuages (prune transparent), petits nuages ronds en brume lilas (nouveau style, `tools/pixel-art/make_living_world.py`) qui deviennent transparents au zoom, vent dans le feuillage (décalé d'un arbre à l'autre) et dans l'herbe. En jeu : 3 ombres de nuages par beau temps (plus par temps couvert, #58), 2 petits nuages qui s'effacent entre les zooms 0,6 et 1,1 ; 40 touffes d'herbe ; une rafale traverse la carte toutes les 6 à 14 secondes 🟡 🟢 |
| 2. Oiseaux | Vols qui traversent la carte avec leur ombre ; oiseaux posés qui s'envolent ([Animaux](04-animaux.md#45-faune-de-décor-non-cliquable--sprint-12-51)) 🟢 |
| 3. Petite faune | Papillons, lapins, cerfs ([Animaux](04-animaux.md)) 🟢 |
| 4. Détails vivants | Fumée de la Maison commune, poussière sous les pieds, copeaux et éclats, scintillement de l'or, feuilles qui tombent 🟢 |

Règles 🔵 : le décor ne bloque rien, ne passe pas au-dessus de l'interface, et le jeu reste fluide dans le navigateur.

## 7.7 Le son (#59)
🟢 En jeu depuis le 19 décembre 2026 : de la musique et des bruitages en 8 bits, fabriqués par du code (décision 86). Tout est décrit dans [La musique et les bruitages](13-musique-et-bruitages.md).

| Quoi | Contenu |
|---|---|
| Ambiance | Oiseaux le jour, grillons et hibou la nuit, vent, pluie 🟢 (sprint 25). Le tonnerre 🟢 (bruitage « foudre »). |
| Actions | Hache, pioche, chantier et réparation, unité produite, combat, coup d'une bête, effondrement 🟢. Dépôt, ordre donné, cri du sanglier 🟡 à venir. |
| Voix | Les personnages disent leurs ressentis à voix haute ; le narrateur peut être lu 🟡 à venir. |
| Musique | Paix le jour, berceuse la nuit, alerte et tension avant une vague, combat, victoire, défaite 🟢. Un thème sombre pendant le séisme 🟢 ; les autres apocalypses n'ont pas encore le leur 🟡. |
| Règles | Pas dix fois le même son en même temps (8 voix, un délai par son) ; volumes séparés de la musique, des bruitages et de la nature, avec « coupé », mémorisés ; démarrage au premier clic 🟢. Les sons sont fabriqués par le jeu (`tools/music/`) : aucun droit à citer. |

## 7.8 Les bateaux (sprint 23, #223 à #229)
🟢 **En jeu.** Code : `scripts/marine.gd` (`Marine` : plans d'eau, ports, ordres), `scenes/entities/boat.gd` et ses deux filles `fishing_boat.gd` et `war_ship.gd`. Fiches dans `resources/classes.cfg`, famille « bateau ».

| Règle | Valeur | Statut |
|---|---|---|
| Équipage | Un bateau n'avance qu'avec un habitant du village à bord. Il ne prend pas de place de population ; ses occupants, si | 🔵 (PO, 21/12) |
| Places | Barque 1, navire de transport 8, navire de guerre 4 (des soldats et des archers) | 🟢 🟡 |
| Naviguer | Les bateaux cherchent leur chemin sur une grille de l'eau, à une case de la plage ; chacun reste sur son plan d'eau (la mer ou son lac) | 🟢 |
| Ne pas se traverser | Deux coques ne se chevauchent jamais, quel que soit leur camp : un bateau regarde 4 s 🟡 devant lui, contourne (sur sa droite de préférence) en laissant environ 2 m 🟡, ralentit ou attend ; un bateau du même camp à l'arrêt qui bloque le passage se range. Au port, on se serre jusqu'à 0,8 m 🟡. Envoyés au même endroit, ils se rangent côte à côte (`scripts/helm.gd`, retour du PO du 22/12) | 🔵 🟢 |
| Monter à bord | Des personnages sélectionnés, clic droit (ou tap) sur le bateau : ils vont à la rive, il vient les chercher s'il a déjà quelqu'un à bord | 🟢 |
| Débarquer | Le bateau sélectionné, clic droit sur la terre : il va à la rive la plus proche, tout le monde descend et marche jusqu'au point visé ; ou le bouton « Débarquer » de sa fiche | 🟢 🟡 |
| Navire de guerre | Volées de flèches enflammées à 18 m, 6 de dégâts par soldat à bord, 9 par archer (#248), × 2 contre les bateaux ; il ne quitte jamais l'eau et abandonne une cible hors de portée | 🟢 🟡 |
| Naufrage | À 15 m de la rive ou moins, les occupants nagent jusqu'à elle ; plus loin, ils se noient | 🟢 🟡 |
| Orage | En mer, un bateau hors d'un quai perd 1 PV toutes les 5 s | 🟢 🟡 |
| Sauvegarde | Bateaux, occupants, ordres, bancs | 🟢 |

### Les îlots (#228, décision 99)

| Élément | Règle | État |
|---|---|---|
| Nombre | 2 au large sur la grande carte (bord de mer de 160 tuiles ou plus), aucun sur une petite | 🟢 |
| Taille et place | de 24 à 30 m 🟡 de large, à 42 m 🟡 au moins de toute autre terre ; la mer s'élargit face à eux et reste à plus de 66 m du village | 🟢 🟡 |
| Richesses | 500 d'or sur chacun (5 rochers de 100, oui du PO le 22/12) ; le premier a aussi 5 rochers de pierre 🟡 et 2 lapins 🟡, le deuxième 3 rochers de métal céleste de 60 unités 🟡 ; 3 arbres au plus 🟡 sur chacun | 🟢 🟡 |
| À pied | Personne ne traverse : un ordre est refusé (« il faut un bateau »), une tâche s'arrête, on n'attaque pas à travers la mer. Un retraité qui s'y trouve part sur une barque de passage | 🟢 |
| Dépôt | Le dépôt le plus proche du même côté de la mer ; sans dépôt sur l'îlot, on garde sa charge et on peut la ramener en bateau | 🟢 |
| Tsunami | Il frappe l'îlot, côté large, et la côte derrière lui | 🟢 |
| Anciennes parties | Une partie enregistrée avant les îlots garde sa carte, sans eux | 🟢 |

L'ennemi vient aussi par la mer (#230) : [Ennemi](10-ennemi-savoir-commerce.md#le-raid-par-la-mer-230). Pas encore : le transport de ressources (avec le commerce, #87).
