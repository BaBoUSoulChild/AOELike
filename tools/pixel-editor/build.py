"""Génère tools/pixel-editor/index.html à partir de template.html.

Les dimensions, l'échelle et l'ancrage de chaque sprite sont lus directement
dans les PNG de assets/ et dans les scripts GDScript, pour que l'éditeur reste
fidèle au jeu. À relancer après chaque changement de sprite ou de constante :

    python3 tools/pixel-editor/build.py

Ébauches de Claude : un PNG posé dans tools/pixel-editor/bases/ sous le même
nom que le sprite du jeu (ex. bases/villager.png) est embarqué comme « base » ;
le bouton « Charger la base de Claude » apparaît alors sur ce sprite.
"""

import base64
import json
import pathlib
import re
import struct
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
BASES = HERE / "bases"
sys.path.insert(0, str(ROOT / "tools/pixel-art"))
import art_paths  # noqa: E402  (où sont rangés les dessins)

UNITS = art_paths.UNITS
RES = art_paths.RESOURCES
UI = art_paths.UI

# Échelle et ancrage : (script, constante d'échelle, constante d'offset).
VILLAGER = ("scenes/entities/villager.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
BOAR = ("scenes/entities/boar.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
GOLD = ("scripts/resource_node.gd", "SPRITE_SCALE", "OFFSET_GOLD")
STONE = ("scripts/resource_node.gd", "SPRITE_SCALE", "OFFSET_STONE")
BERRY = ("scripts/resource_node.gd", "SPRITE_SCALE", "OFFSET_BERRY")
TOWN_CENTER = ("scenes/entities/town_center.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
FIRE = ("scenes/entities/flames.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
SITE = ("scenes/entities/building.gd", "SITE_SCALE", "SITE_OFFSET")
HOUSE = ("scenes/entities/house.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
BARRACKS = ("scenes/entities/barracks.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
STABLE = ("scenes/entities/stable.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
KNIGHT = ("scenes/entities/knight.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
RABBIT = ("scenes/entities/rabbit.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
DEER = ("scenes/entities/deer.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
FARM = ("scenes/entities/farm.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
AMB = "assets/shared/ambience/"
BOATS = art_paths.BOATS
BUILDINGS = art_paths.BUILDINGS
GAME_ANIMS = [("idle", "repos", "IDLE_FRAMES"), ("walk", "marche", "WALK_FRAMES"),
              ("death", "mort", "DEATH_FRAMES"), ("carcass", "carcasse", None),
              ("carcass_eaten", "carcasse entamée", None)]
BUILDING_STATES = [("", ""), ("_damaged", " endommagé"), ("_burning", " en feu (sans flammes)"), ("_ruin", " : ruine")]
SEASONS = [("autumn", "en automne"), ("winter", "en hiver")]
WEATHERS = [("clear", "soleil"), ("cloudy", "nuageux"), ("fog", "brouillard"), ("rain", "pluie"),
            ("storm", "orage"), ("snow", "neige"), ("heat", "canicule"), ("wind", "vent")]
RAID_BOAT = ("scenes/entities/raid_boat.gd", "SPRITE_SCALE", "SPRITE_OFFSET")
GROUND = None  # posé au sol à l'échelle 1, sans décalage

# Les clés restent stables : les brouillons sont rangés sous ce nom dans le
# navigateur. Pour les icônes, ui = taille affichée à l'écran en pixels.
WALK = [("s", "S"), ("se", "SE"), ("e", "E"), ("ne", "NE"),
        ("n", "N"), ("nw", "NO"), ("w", "O"), ("sw", "SO")]
# Sanglier (#41) : 5 directions dessinées, le jeu retourne les 3 autres.
BOAR_DIRS = [("s", "S"), ("se", "SE"), ("e", "E"), ("ne", "NE"), ("n", "N")]
BOAR_ANIMS = [("idle", "repos", "IDLE_FRAMES"), ("walk", "marche", "WALK_FRAMES"),
              ("attack", "attaque", "ATTACK_FRAMES"), ("hurt", "coup reçu", "HURT_FRAMES"),
              ("death", "mort", "DEATH_FRAMES"), ("carcass", "carcasse", None),
              ("carcass_eaten", "carcasse entamée", None)]
SPRITES = (
    [{"key": "villager", "label": "Villageois", "png": UNITS + "villager.png", "anchor": VILLAGER}]
    + [{"key": f"walk_{d}", "label": f"Marche {lbl}", "png": UNITS + f"villager_walk_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "WALK_FRAMES")}
       for d, lbl in WALK]
    + [{"key": f"attack_{d}", "label": f"Attaque {lbl}", "png": UNITS + f"villager_attack_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in WALK]
    + [{"key": f"villager_mine_{d}", "label": f"Villageois pioche {lbl}", "png": UNITS + f"villager_mine_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"villager_reap_{d}", "label": f"Villageois faucille {lbl}", "png": UNITS + f"villager_reap_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"villager_gather_{d}", "label": f"Villageois cueillette {lbl}", "png": UNITS + f"villager_gather_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"villager_butcher_{d}", "label": f"Villageois couteau {lbl}", "png": UNITS + f"villager_butcher_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"villager_build_{d}", "label": f"Villageois marteau {lbl}", "png": UNITS + f"villager_build_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": "death", "label": "Mort", "png": UNITS + "villager_death.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "DEATH_FRAMES")}]
    + [{"key": "wave", "label": "Coucou", "png": UNITS + "villager_wave.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "WAVE_FRAMES")}]
    # artisan (#54) : mêmes cadrage et bandes que le villageois
    + [{"key": "artisan", "label": "Artisan", "png": UNITS + "artisan.png", "anchor": VILLAGER}]
    + [{"key": f"artisan_walk_{d}", "label": f"Artisan marche {lbl}", "png": UNITS + f"artisan_walk_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "WALK_FRAMES")}
       for d, lbl in WALK]
    + [{"key": f"artisan_attack_{d}", "label": f"Artisan marteau {lbl}", "png": UNITS + f"artisan_attack_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in WALK]
    + [{"key": f"artisan_mine_{d}", "label": f"Artisan pioche {lbl}", "png": UNITS + f"artisan_mine_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"artisan_reap_{d}", "label": f"Artisan faucille {lbl}", "png": UNITS + f"artisan_reap_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"artisan_gather_{d}", "label": f"Artisan cueillette {lbl}", "png": UNITS + f"artisan_gather_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"artisan_butcher_{d}", "label": f"Artisan couteau {lbl}", "png": UNITS + f"artisan_butcher_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": "artisan_death", "label": "Artisan mort", "png": UNITS + "artisan_death.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "DEATH_FRAMES")}]
    + [{"key": "artisan_wave", "label": "Artisan coucou", "png": UNITS + "artisan_wave.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "WAVE_FRAMES")}]
    + [{"key": f"artisan_{r}", "label": f"Artisan + {lbl}", "png": UNITS + f"artisan_carry_{f}.png", "anchor": VILLAGER}
       for r, f, lbl in [("wood", "wood", "bois"), ("gold", "gold", "or"), ("metal", "metal", "métal céleste"), ("stone", "stone", "pierre"),
                         ("meat", "meat", "viande"), ("berries", "berries", "baies")]]
    # soldat (#46) : mêmes cadrage et bandes que le villageois
    + [{"key": "soldier", "label": "Soldat", "png": UNITS + "soldier.png", "anchor": VILLAGER}]
    + [{"key": f"soldier_walk_{d}", "label": f"Soldat marche {lbl}", "png": UNITS + f"soldier_walk_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "WALK_FRAMES")}
       for d, lbl in WALK]
    + [{"key": f"soldier_attack_{d}", "label": f"Soldat épée {lbl}", "png": UNITS + f"soldier_attack_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in WALK]
    + [{"key": f"soldier_mine_{d}", "label": f"Soldat pioche {lbl}", "png": UNITS + f"soldier_mine_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"soldier_reap_{d}", "label": f"Soldat faucille {lbl}", "png": UNITS + f"soldier_reap_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"soldier_gather_{d}", "label": f"Soldat cueillette {lbl}", "png": UNITS + f"soldier_gather_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"soldier_butcher_{d}", "label": f"Soldat couteau {lbl}", "png": UNITS + f"soldier_butcher_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"soldier_build_{d}", "label": f"Soldat marteau {lbl}", "png": UNITS + f"soldier_build_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": "soldier_death", "label": "Soldat mort", "png": UNITS + "soldier_death.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "DEATH_FRAMES")}]
    + [{"key": "soldier_wave", "label": "Soldat coucou", "png": UNITS + "soldier_wave.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "WAVE_FRAMES")}]
    + [{"key": f"soldier_{r}", "label": f"Soldat + {lbl}", "png": UNITS + f"soldier_carry_{r}.png", "anchor": VILLAGER}
       for r, lbl in [("wood", "bois"), ("gold", "or"), ("metal", "métal céleste"), ("stone", "pierre"), ("meat", "viande"), ("berries", "baies")]]
    # archer (#248) : mêmes cadrage et bandes que le villageois
    + [{"key": "archer", "label": "Archer", "png": UNITS + "archer.png", "anchor": VILLAGER}]
    + [{"key": f"archer_walk_{d}", "label": f"Archer marche {lbl}", "png": UNITS + f"archer_walk_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "WALK_FRAMES")}
       for d, lbl in WALK]
    + [{"key": f"archer_attack_{d}", "label": f"Archer tir {lbl}", "png": UNITS + f"archer_attack_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in WALK]
    + [{"key": f"archer_knife_{d}", "label": f"Archer couteau au contact {lbl}", "png": UNITS + f"archer_knife_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"archer_mine_{d}", "label": f"Archer pioche {lbl}", "png": UNITS + f"archer_mine_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"archer_reap_{d}", "label": f"Archer faucille {lbl}", "png": UNITS + f"archer_reap_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"archer_gather_{d}", "label": f"Archer cueillette {lbl}", "png": UNITS + f"archer_gather_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"archer_butcher_{d}", "label": f"Archer couteau {lbl}", "png": UNITS + f"archer_butcher_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": f"archer_build_{d}", "label": f"Archer marteau {lbl}", "png": UNITS + f"archer_build_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for d, lbl in BOAR_DIRS]
    + [{"key": "archer_death", "label": "Archer mort", "png": UNITS + "archer_death.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "DEATH_FRAMES")}]
    + [{"key": "archer_wave", "label": "Archer coucou", "png": UNITS + "archer_wave.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "WAVE_FRAMES")}]
    + [{"key": f"archer_{r}", "label": f"Archer + {lbl}", "png": UNITS + f"archer_carry_{r}.png", "anchor": VILLAGER}
       for r, lbl in [("wood", "bois"), ("gold", "or"), ("metal", "métal céleste"), ("stone", "pierre"), ("meat", "viande"), ("berries", "baies")]]
    # caserne (#46)
    + [{"key": f"barracks{m}{st}", "label": f"Caserne{ml}{sl}", "png": f"assets/civilizations/bretons/buildings/barracks/barracks{m}{st}.png",
        "anchor": BARRACKS}
       for m, ml in [("", " (bois)"), ("_stone", " en pierre")]
       for st, sl in [("", ""), ("_damaged", " endommagée"), ("_burning", " en feu (sans flammes)"), ("_ruin", " en ruine")]]
    # écurie (#47)
    + [{"key": f"stable{m}{st}", "label": f"Écurie{ml}{sl}", "png": f"assets/civilizations/bretons/buildings/stable/stable{m}{st}.png",
        "anchor": STABLE}
       for m, ml in [("", " (bois)"), ("_stone", " en pierre")]
       for st, sl in [("", ""), ("_damaged", " endommagée"), ("_burning", " en feu (sans flammes)"), ("_ruin", " en ruine")]]
    # le camp ennemi (#80) : caserne et écurie aux couleurs des pillards,
    # mêmes cadrages que celles du village ; la palissade, une planche de
    # 16 pieux (un par combinaison de voisins) par état
    + [{"key": f"enemy_{k}{st}", "label": f"{kl} ennemie{sl}", "png": BUILDINGS + f"enemy_{k}{st}.png",
        "anchor": anchor}
       for k, kl, anchor in [("barracks", "Caserne", BARRACKS), ("stable", "Écurie", STABLE)]
       for st, sl in [("", ""), ("_damaged", " endommagée"), ("_burning", " en feu (sans flammes)"), ("_ruin", " en ruine")]]
    + [{"key": f"palisade{st}", "label": f"Palissade{sl} (16 pieux)", "png": f"assets/civilizations/bretons/buildings/palisade/palisade{st}.png",
        "anchor": GROUND}
       for st, sl in [("", ""), ("_damaged", " endommagée"), ("_ruin", " en ruine")]]
    # chevalier (#47) : 5 directions, le jeu retourne les 3 autres
    + [{"key": "knight", "label": "Chevalier", "png": UNITS + "knight.png", "anchor": KNIGHT}]
    + [{"key": f"knight_idle_{d}", "label": f"Chevalier repos {dl}", "png": UNITS + f"knight_idle_{d}.png", "anchor": KNIGHT}
       for d, dl in BOAR_DIRS]
    + [{"key": f"knight_{a}_{d}", "label": f"Chevalier {al} {dl}", "png": UNITS + f"knight_{a}_{d}.png",
        "anchor": KNIGHT, "frames": ("scenes/entities/knight.gd", fr)}
       for a, al, fr in [("walk", "marche", "FRAMES"), ("attack", "épée", "ATTACK_FRAMES")] for d, dl in BOAR_DIRS]
    + [{"key": "knight_wave", "label": "Chevalier coucou", "png": UNITS + "knight_wave.png",
        "anchor": KNIGHT, "frames": ("scenes/entities/knight.gd", "FRAMES")}]
    # les poissons vivants (make_shoal.py)
    + [{"key": k, "label": kl, "png": f"assets/shared/fx/{k}.png", "anchor": GROUND}
       for k, kl in (("fish_swim", "Poissons du banc (16 directions × 4)"), ("fish_swim_small", "Petits poissons du banc (16 directions × 4)"),
                     ("fish_jump", "Poisson qui saute (7 images)"), ("fish_caught", "Poisson au bout de la ligne (4 images)"))]
    # l'éclat des coups d'outil (21/12)
    + [{"key": f"hit_{k}", "label": f"Éclat {kl}", "png": f"assets/shared/fx/hit_{k}.png",
        "anchor": GROUND, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for k, kl in [("axe", "hache"), ("hammer", "marteau et pioche"), ("sword", "épée"),
                     ("sickle", "faucille"), ("berry", "cueillette"), ("knife", "couteau")]]
    + [{"key": "knight_death", "label": "Chevalier mort", "png": UNITS + "knight_death.png",
        "anchor": KNIGHT, "frames": ("scenes/entities/knight.gd", "FRAMES")}]
    + [dict({"key": f"boar_{a}_{d}", "label": f"Sanglier {lbl} {dl}",
             "png": UNITS + f"boar_{a}_{d}.png", "anchor": BOAR},
            **({"frames": ("scenes/entities/boar.gd", frames)} if frames else {}))
       for a, lbl, frames in BOAR_ANIMS for d, dl in BOAR_DIRS]
    # petit gibier (#51)
    + [dict({"key": f"{k}_{a}", "label": f"{kl} {lbl}", "png": UNITS + f"{k}_{a}.png", "anchor": anchor},
            **({"frames": ("scenes/entities/small_game.gd", frames)} if frames else {}))
       for k, kl, anchor in [("rabbit", "Lapin", RABBIT), ("deer", "Cerf", DEER)]
       for a, lbl, frames in GAME_ANIMS]
    # les petits (#69) : marcassin, faon, lapereau (le jeu les affiche réduits)
    + [dict({"key": f"boarlet_{a}_{d}", "label": f"Marcassin {lbl} {dl}",
             "png": UNITS + f"boarlet_{a}_{d}.png", "anchor": BOAR},
            **({"frames": ("scenes/entities/boar.gd", frames)} if frames else {}))
       for a, lbl, frames in BOAR_ANIMS[:5] for d, dl in BOAR_DIRS]
    + [dict({"key": f"{k}_{a}", "label": f"{kl} {lbl}", "png": UNITS + f"{k}_{a}.png", "anchor": anchor},
            **({"frames": ("scenes/entities/small_game.gd", frames)} if frames else {}))
       for k, kl, anchor in [("kit", "Lapereau", RABBIT), ("fawn", "Faon", DEER)]
       for a, lbl, frames in GAME_ANIMS[:3]]
    # ferme (#71) : le champ à ses quatre stades
    + [{"key": f"farm_{st}", "label": f"Ferme : {sl}", "png": f"assets/civilizations/bretons/buildings/farm/farm_{st}.png", "anchor": FARM}
       for st, sl in [("sown", "semée"), ("growing", "en pousse"), ("ripe", "mûre"), ("fallow", "en chaume")]]
    # marché (#249), bateaux et ports (sprint 23) ; les ports enneigés sont
    # tirés des autres par make_snow_v2.py, ils n'ont pas à être retouchés
    + [{"key": f"market{st}", "label": f"Marché{sl}", "png": BUILDINGS + f"market{st}.png",
        "canvas": "scenes/entities/market.gd"}
       for st, sl in BUILDING_STATES]
    + [{"key": f"boat_{b}_{st}_{d}", "label": f"{bl} {sl} {lbl}", "png": BOATS + f"{b}_{st}_{d}.png",
        "look": ("scenes/entities/boat.gd", b)}
       for b, bl, states in [("barque", "Barque", [("vide", "vide"), ("peche", "en mer"), ("filet", "au filet")]),
                             ("transport", "Navire de transport", [("vide", "vide"), ("monte", "équipage à bord")]),
                             ("guerre", "Navire de guerre", [("vide", "vide"), ("monte", "soldats à bord"),
                                                             ("archers", "archers à bord"), ("melange", "soldats et archers à bord")])]
       for st, sl in states for d, lbl in BOAR_DIRS]
    + [{"key": f"{p}{m}_{side}{st}", "label": f"{pl}{ml}, {sidel}{sl}", "png": BUILDINGS + f"{p}{m}_{side}{st}.png",
        "look": ("scenes/entities/port.gd", look)}
       for p, pl, look in [("fishing_port", "Port de pêche", "port_peche"), ("shipyard", "Chantier naval", "chantier_naval")]
       for m, ml in [("", " (bois)"), ("_stone", " (pierre)")]
       for side, sidel in [("front", "de face"), ("back", "de dos")]
       for st, sl in BUILDING_STATES]
    # la barque et le port des pillards (#230)
    + [{"key": f"raid_{st}{k}_{d}", "label": f"Barque de pillards {sl}, rame {k + 1} {lbl}",
        "png": BOATS + f"barque_pillards_{st}{k}_{d}.png", "anchor": RAID_BOAT}
       for st, sl in [("monte", "pleine"), ("vide", "au retour")] for k in range(4) for d, lbl in BOAR_DIRS]
    + [{"key": f"enemy_shipyard_{side}{st}", "label": f"Port des pillards, {sidel}{sl}",
        "png": BUILDINGS + f"enemy_shipyard_{side}{st}.png", "look": ("scenes/entities/port.gd", "chantier_naval")}
       for side, sidel in [("front", "de face"), ("back", "de dos")] for st, sl in BUILDING_STATES]
    # pêche à la ligne (#224)
    + [{"key": f"{k}_fish_{d}", "label": f"{kl} pêche {lbl}", "png": UNITS + f"{k}_fish_{d}.png",
        "anchor": VILLAGER, "frames": ("scenes/entities/villager.gd", "ATTACK_FRAMES")}
       for k, kl in [("villager", "Villageois"), ("artisan", "Artisan"), ("soldier", "Soldat"), ("archer", "Archer")] for d, lbl in BOAR_DIRS]
    + [{"key": f"{k}_fish", "label": f"{kl} + poisson", "png": UNITS + f"{k}_carry_fish.png", "anchor": VILLAGER}
       for k, kl in [("villager", "Villageois"), ("artisan", "Artisan"), ("soldier", "Soldat"), ("archer", "Archer")]]
    # arbres au nouveau style : chaque espèce, à chaque taille, dans les
    # trois saisons, et sa souche ; dessinés à l'échelle 1 (make_trees_v2.py)
    + [{"key": f"tree_{sp}_{sz}{suf}", "label": f"{lbl} {szl}{sl}", "png": RES + f"tree_{sp}_{sz}{suf}.png",
        "tree": True}
       for sp, lbl in [("chene", "Chêne"), ("sapin", "Sapin"), ("pin", "Pin parasol"), ("bouleau", "Bouleau"),
                       ("saule", "Saule pleureur"), ("erable", "Érable roux")]
       for sz, szl in [("jeune", "jeune"), ("adulte", "adulte"), ("grand", "grand")]
       for suf, sl in [("", ""), ("_autumn", " en automne"), ("_winter", " en hiver"), ("_spring", " au printemps"), ("_stump", " : souche")]]
    + [
        {"key": "villager_wood", "label": "Villageois + bois", "png": UNITS + "villager_carry_wood.png", "anchor": VILLAGER},
        {"key": "villager_gold", "label": "Villageois + or", "png": UNITS + "villager_carry_gold.png", "anchor": VILLAGER},
        {"key": "villager_metal", "label": "Villageois + métal céleste", "png": UNITS + "villager_carry_metal.png", "anchor": VILLAGER},
        {"key": "villager_stone", "label": "Villageois + pierre", "png": UNITS + "villager_carry_stone.png", "anchor": VILLAGER},
        {"key": "villager_meat", "label": "Villageois + viande", "png": UNITS + "villager_carry_meat.png", "anchor": VILLAGER},
        {"key": "villager_berries", "label": "Villageois + baies", "png": UNITS + "villager_carry_berries.png", "anchor": VILLAGER},
        {"key": "gold", "label": "Rocher d'or", "png": RES + "gold_rock.png", "anchor": GOLD},
        {"key": "gold_empty", "label": "Mine vide", "png": RES + "gold_rock_empty.png", "anchor": GOLD},
        {"key": "stone", "label": "Carrière de pierre", "png": RES + "stone_rock.png", "anchor": STONE},
        {"key": "stone_empty", "label": "Carrière épuisée", "png": RES + "stone_rock_empty.png", "anchor": STONE},
        {"key": "berry_bush", "label": "Buisson de baies", "png": RES + "berry_bush.png", "anchor": BERRY},
        {"key": "berry_bush_empty", "label": "Buisson cueilli", "png": RES + "berry_bush_empty.png", "anchor": BERRY},
        {"key": "town_center", "label": "Town Center", "png": "assets/civilizations/bretons/buildings/town_center/town_center.png", "anchor": TOWN_CENTER},
        {"key": "town_center_damaged", "label": "Town Center endommagé", "png": "assets/civilizations/bretons/buildings/town_center/town_center_damaged.png", "anchor": TOWN_CENTER},
        {"key": "town_center_burning", "label": "Town Center en feu (sans flammes)", "png": "assets/civilizations/bretons/buildings/town_center/town_center_burning.png", "anchor": TOWN_CENTER},
        {"key": "town_center_ruin", "label": "Ruine du Town Center", "png": "assets/civilizations/bretons/buildings/town_center/town_center_ruin.png", "anchor": TOWN_CENTER},
        {"key": "town_center_neglected", "label": "Town Center négligé", "png": "assets/civilizations/bretons/buildings/town_center/town_center_neglected.png", "anchor": TOWN_CENTER},
        {"key": "site_foundation", "label": "Chantier : fondations", "png": "assets/shared/buildings/site_foundation.png", "anchor": SITE},
        {"key": "site_scaffold", "label": "Chantier : échafaudage", "png": "assets/shared/buildings/site_scaffold.png", "anchor": SITE},
        {"key": "house", "label": "Maison (bois)", "png": "assets/civilizations/bretons/buildings/house/house.png", "anchor": HOUSE},
        {"key": "house_damaged", "label": "Maison endommagée", "png": "assets/civilizations/bretons/buildings/house/house_damaged.png", "anchor": HOUSE},
        {"key": "house_burning", "label": "Maison en feu (sans flammes)", "png": "assets/civilizations/bretons/buildings/house/house_burning.png", "anchor": HOUSE},
        {"key": "house_ruin", "label": "Ruine de la maison", "png": "assets/civilizations/bretons/buildings/house/house_ruin.png", "anchor": HOUSE},
        {"key": "house_stone", "label": "Maison en pierre", "png": "assets/civilizations/bretons/buildings/house/house_stone.png", "anchor": HOUSE},
        {"key": "house_stone_damaged", "label": "Maison en pierre endommagée", "png": "assets/civilizations/bretons/buildings/house/house_stone_damaged.png", "anchor": HOUSE},
        {"key": "house_stone_burning", "label": "Maison en pierre en feu (sans flammes)", "png": "assets/civilizations/bretons/buildings/house/house_stone_burning.png", "anchor": HOUSE},
        {"key": "house_stone_ruin", "label": "Ruine de la maison en pierre", "png": "assets/civilizations/bretons/buildings/house/house_stone_ruin.png", "anchor": HOUSE},
        {"key": "house_neglected", "label": "Maison négligée", "png": "assets/civilizations/bretons/buildings/house/house_neglected.png", "anchor": HOUSE},
        {"key": "house_stone_neglected", "label": "Maison en pierre négligée", "png": "assets/civilizations/bretons/buildings/house/house_stone_neglected.png", "anchor": HOUSE},
        {"key": "town_center_lights", "label": "Town Center : fenêtres éclairées (nuit)", "png": "assets/civilizations/bretons/buildings/town_center/town_center_lights.png", "anchor": TOWN_CENTER},
        {"key": "fire", "label": "Flammes (bâtiment en feu)", "png": "assets/shared/buildings/fire.png", "anchor": FIRE,
         "frames": ("scenes/entities/flames.gd", "FRAMES")},
        {"key": "icon_wood", "label": "Icône bois", "png": UI + "icon_wood.png", "ui": ("scenes/game/game.gd", "HUD_ICON_SIZE")},
        {"key": "icon_gold", "label": "Icône or", "png": UI + "icon_gold.png", "ui": ("scenes/game/game.gd", "HUD_ICON_SIZE")},
        {"key": "icon_stone", "label": "Icône pierre", "png": UI + "icon_stone.png", "ui": ("scenes/game/game.gd", "HUD_ICON_SIZE")},
        {"key": "icon_food", "label": "Icône nourriture", "png": UI + "icon_food.png", "ui": ("scenes/game/game.gd", "HUD_ICON_SIZE")},
        {"key": "icon_pop", "label": "Icône population", "png": UI + "icon_population.png", "ui": ("scenes/game/game.gd", "HUD_ICON_SIZE")},
        # icône du bouton de production (52 px de haut, marges comprises)
        {"key": "portrait", "label": "Portrait villageois", "png": UI + "portrait_villager.png", "ui": 44},
        {"key": "portrait_artisan", "label": "Portrait artisan", "png": UI + "portrait_artisan.png", "ui": 44},
        {"key": "portrait_soldier", "label": "Portrait soldat", "png": UI + "portrait_soldier.png", "ui": 44},
        {"key": "portrait_archer", "label": "Portrait archer", "png": UI + "portrait_archer.png", "ui": 44},
        {"key": "portrait_knight", "label": "Portrait chevalier", "png": UI + "portrait_knight.png", "ui": 44},
        # monde vivant (#51) : posés au sol ou dans le ciel, à l'échelle 1
        {"key": "amb_bird_fly", "label": "Oiseau en vol", "png": AMB + "bird_fly.png", "anchor": GROUND,
         "frames": ("scenes/world/ambience.gd", "BIRD_FRAMES")},
        {"key": "amb_bird_perched", "label": "Oiseau posé", "png": AMB + "bird_perched.png", "anchor": GROUND,
         "frames": ("scenes/world/ambience.gd", "PERCHED_FRAMES")},
        {"key": "amb_bird_shadow", "label": "Ombre d'oiseau", "png": AMB + "bird_shadow.png", "anchor": GROUND},
        {"key": "amb_butterfly", "label": "Papillons (3 couleurs)", "png": AMB + "butterfly.png", "anchor": GROUND},
        {"key": "amb_cloud_1", "label": "Nuage 1", "png": AMB + "cloud_1.png", "anchor": GROUND},
        {"key": "amb_cloud_2", "label": "Nuage 2", "png": AMB + "cloud_2.png", "anchor": GROUND},
        {"key": "amb_tuft_1", "label": "Touffe d'herbe 1", "png": AMB + "tuft_1.png", "anchor": GROUND},
        {"key": "amb_tuft_2", "label": "Touffe d'herbe 2", "png": AMB + "tuft_2.png", "anchor": GROUND},
        {"key": "amb_tuft_3", "label": "Touffe d'herbe 3", "png": AMB + "tuft_3.png", "anchor": GROUND},
        {"key": "amb_leaf", "label": "Feuilles (verte, rousse)", "png": AMB + "leaf.png", "anchor": GROUND},
        {"key": "amb_glint", "label": "Scintillement de l'or", "png": AMB + "glint.png", "anchor": GROUND},
        # horloge et météo (#57, #58)
        {"key": "sky_sun", "label": "Soleil (horloge)", "png": UI + "sky_sun.png", "ui": 16},
        {"key": "sky_moon", "label": "Lune (horloge)", "png": UI + "sky_moon.png", "ui": 16},
    ]
    + [{"key": f"weather_{w}", "label": f"Icône météo : {wl}", "png": UI + f"weather_{w}.png",
        "ui": ("scenes/ui/clock_display.gd", "ICON_SIZE")} for w, wl in WEATHERS]
    # icônes d'action au-dessus des villageois (#151) : ce qu'il vise
    + [{"key": f"action_{a}", "label": f"Icône d'action : {al}", "png": UI + f"action_{a}.png",
        "ui": ("scenes/world/action_icons.gd", "ICON_SIZE")} for a, al in [
            ("bois", "bois"), ("pierre", "pierre"), ("or", "or"), ("metal", "métal céleste"), ("baies", "baies"),
            ("ble", "blé"), ("viande", "viande"), ("chantier", "chantier"),
            ("reparation", "réparation"), ("ennemi", "ennemi"), ("siege", "assaut"),
            ("entrainement", "entraînement"), ("repos", "repos")]]
    + [{"key": "tutorial_arrow", "label": "Flèche du tutoriel", "png": UI + "tutorial_arrow.png", "ui": 46,
        "frames": ("scenes/ui/tutorial_pointer.gd", "ARROW_FRAMES")}]
    # têtes de la vue de loin (#128), montrées à l'échelle 1
    + [{"key": f"far_{w}", "label": f"Tête vue de loin : {wl}", "png": UI + f"far_{w}.png", "ui": 38}
       for w, wl in [("villager", "villageois"), ("artisan", "artisan"), ("soldier", "soldat et pillard"), ("archer", "archer"),
                     ("knight", "chevalier"), ("witch", "sorcière"), ("boar", "sanglier"),
                     ("boarlet", "marcassin"), ("deer", "cerf"), ("fawn", "faon"), ("rabbit", "lapin"),
                     ("kit", "lapereau")]]
)


def png_size(data: bytes) -> tuple[int, int]:
    if data[:8] != b"\x89PNG\r\n\x1a\n":
        raise ValueError("pas un PNG")
    return struct.unpack(">II", data[16:24])


def read_const(script: str, name: str) -> str:
    text = (ROOT / script).read_text(encoding="utf-8")
    m = re.search(rf"const\s+{name}\s*:[^=]*=\s*(.+)", text)
    if not m:
        raise ValueError(f"{name} introuvable dans {script}")
    return m.group(1).strip()


def parse_vector2(expr: str) -> tuple[float, float]:
    m = re.match(r"Vector2\(\s*([-\d.]+)\s*,\s*([-\d.]+)\s*\)", expr)
    if not m:
        raise ValueError(f"Vector2 illisible : {expr}")
    return float(m.group(1)), float(m.group(2))


def data_url(data: bytes) -> str:
    return "data:image/png;base64," + base64.b64encode(data).decode("ascii")


def tree_anchor(png: str) -> dict:
    """Arbre au nouveau style : échelle 1, pied du tronc au milieu de la
    largeur, TreeSizes.FOOT_BOTTOM pixels au-dessus du bas de l'image."""
    bottom = float(read_const("scripts/tree_sizes.gd", "FOOT_BOTTOM"))
    w, h = png_size((ROOT / png).read_bytes())
    return {"scale": 1.0, "offset": (0.0, h / 2 - (h - bottom))}


def look_offset(script: str, look: str) -> tuple[float, float]:
    """Bateaux et ports : dessinés à l'échelle 1, décalage dans LOOKS."""
    text = (ROOT / script).read_text(encoding="utf-8")
    m = re.search(rf'^\t"{look}": \{{.*?"offset": (Vector2\([^)]*\))', text, re.S | re.M)
    if not m:
        raise ValueError(f"LOOKS[{look}] introuvable dans {script}")
    return parse_vector2(m.group(1))


def main() -> None:
    config = {}
    bases = 0
    for spec in SPRITES:
        png = ROOT / spec["png"]
        data = png.read_bytes()
        w, h = png_size(data)
        entry = {"label": spec["label"], "filename": png.name, "w": w, "h": h,
                 "scale": 1.0, "offsetX": 0.0, "offsetY": 0.0, "ref": data_url(data)}
        anchor = spec.get("anchor")
        if "tree" in spec:
            tree = tree_anchor(spec["png"])
            entry["scale"] = tree["scale"]
            entry["offsetX"], entry["offsetY"] = tree["offset"]
        elif "canvas" in spec:
            # échelle 1 ; ANCHOR : le point de l'image posé au sol
            cw, ch = parse_vector2(read_const(spec["canvas"], "CANVAS"))
            ax, ay = parse_vector2(read_const(spec["canvas"], "ANCHOR"))
            entry["offsetX"], entry["offsetY"] = cw / 2 - ax, ch / 2 - ay
        elif "look" in spec:
            entry["offsetX"], entry["offsetY"] = look_offset(*spec["look"])
        elif anchor:
            script, scale_name, offset_name = anchor
            entry["scale"] = float(read_const(script, scale_name))
            entry["offsetX"], entry["offsetY"] = parse_vector2(read_const(script, offset_name))
        if "frames" in spec:
            entry["frames"] = int(read_const(*spec["frames"]))
        if "ui" in spec:
            ui = spec["ui"]
            entry["ui"] = float(read_const(*ui)) if isinstance(ui, tuple) else float(ui)
        base = BASES / png.name
        if base.exists():
            base_data = base.read_bytes()
            if png_size(base_data) != (w, h):
                raise ValueError(f"{base.relative_to(ROOT)} : taille {png_size(base_data)} au lieu de {(w, h)}")
            entry["base"] = data_url(base_data)
            bases += 1
        config[spec["key"]] = entry

    payload = json.dumps(config, ensure_ascii=False).replace("<", "\\u003c")
    template = (HERE / "template.html").read_text(encoding="utf-8")
    marker = "/*__SPRITES_JSON__*/null"
    if marker not in template:
        raise ValueError("marqueur absent de template.html")
    out = HERE / "index.html"
    out.write_text(template.replace(marker, payload), encoding="utf-8")
    print(f"{out.relative_to(ROOT)} généré ({len(config)} sprites, {bases} ébauche(s) de Claude)")


if __name__ == "__main__":
    main()
