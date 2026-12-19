# Atelier pixel art

Éditeur de sprites calé sur les dimensions, l'échelle et l'ancrage au sol
réels du jeu. Il couvre tous les sprites dessinés à la main :
- le villageois au nouveau style ([direction artistique](../../docs/12-direction-artistique.md)) :
  repos et marche dans les 8 directions, tirés de
  `tools/pixel-art/make_villager_v2.py`, à l'échelle 1 : relancer ce script
  écrase leurs retouches. Son coup de hache, ses charges et sa chute sont
  encore les anciens dessins, réduits une fois pour toutes par
  `tools/pixel-art/bake_villager_scale.py` ;
- le villageois, sa marche et son coup de hache dans les 8 directions, sa
  chute et ses trois charges (bois, or, viande) ;
- le sanglier (#41) : repos, marche, attaque, coup reçu, mort et carcasse
  (pleine, puis entamée), dans 5 directions (le jeu retourne les 3 autres). Ses ébauches viennent de
  `tools/pixel-art/make_boar.py` : relancer ce script écrase les retouches ;
- l'arbre, ses étapes de coupe (entaillé, penché, le haut qui tombe) et sa
  souche, le rocher d'or et la mine vide, le buisson de baies plein et
  cueilli (#103, ébauches de `tools/pixel-art/make_berry_bush.py`, qui
  dessine aussi le villageois qui porte un panier de baies). Les étapes de coupe (#44) sont
  tirées de l'arbre par `tools/pixel-art/make_tree_stages.py` : relancer ce
  script écrase leurs retouches ;
- la Maison commune au nouveau style et ses états de dégâts (négligée,
  endommagée, en feu, ruine), tirés de `tools/pixel-art/make_town_center_v2.py`,
  ses flammes animées (#45, `tools/pixel-art/make_town_center_damage.py`), et
  les anneaux de sélection (villageois et bâtiment) : relancer ces scripts
  écrase les retouches ;
- le chantier (#53) au nouveau style : les fondations, puis l'échafaudage,
  tirés de `tools/pixel-art/make_construction_site_v2.py` (l'atelier montre
  la version d'une tuile) : relancer ce script écrase leurs retouches ;
- la maison au nouveau style, en bois (#90) et en pierre (#70), avec ses
  états de dégâts, tirés de `tools/pixel-art/make_house_v2.py` : relancer
  ce script écrase leurs retouches ;
- la pierre (#70) : la carrière pleine et vide, le villageois qui porte
  des pierres, l'icône. Ils viennent de `tools/pixel-art/make_stone.py`,
  qui recolore les dessins de l'or : relancer ce script écrase leurs
  retouches ;
- l'artisan (#54) : repos, marche et coup de marteau dans les 8
  directions, mort, ses charges et son portrait. Ils viennent de
  `tools/pixel-art/make_artisan.py`, qui recolore les dessins du villageois
  (chemise bleue, tablier de cuir, marteau) : relancer ce script écrase
  leurs retouches ;
- les bâtiments négligés (#55), sous 50 % d'entretien : Town Center, maison
  en bois et en pierre. Ils viennent de `tools/pixel-art/make_neglected.py`
  (couleurs passées, mousse, planches disjointes) : relancer ce script
  écrase leurs retouches ;
- les icônes du HUD (bois, or, nourriture, population) et les portraits.
  L'icône de nourriture et le villageois qui porte la viande viennent de
  `tools/pixel-art/make_food.py`.

L'herbe n'y est pas : elle est générée par `tools/terrain/generate_grass.py`.

- Ouvrir `index.html` dans un navigateur : rien à installer.
- Le sprite actuel s'affiche en calque fantôme pour le retracer.
- L'aperçu « en jeu » pose le sprite sur une tuile 128×64 comme dans Godot.
  Les bandes (marche, attaque, mort) y défilent comme en jeu, et les icônes s'affichent à
  leur taille à l'écran.
- « Télécharger le PNG » produit un fichier aux dimensions exactes, à déposer
  dans `assets/shared/...` à la place de l'ancien.

## Qui gère l'atelier

Ce dossier est la seule source de l'atelier. La version en ligne (artefact
« Atelier pixel art — AOELike » sur claude.ai) est republiée à partir de
`index.html` après chaque changement. On ne modifie pas l'artefact
directement, sinon le repo et l'artefact divergent.

## Ébauches de Claude

Quand Claude prépare une ébauche de sprite, il la dépose dans `bases/` sous le
nom du sprite du jeu (par exemple `bases/villager.png`), aux mêmes dimensions.
Le bouton « Charger la base de Claude » apparaît alors sur ce sprite et copie
l'ébauche dans la grille pour la retoucher. Une fois le sprite intégré au jeu,
l'ébauche est retirée de `bases/`.

## Régénérer la page

`index.html` est généré à partir de `template.html`. Les sprites de référence
et leurs constantes (`SPRITE_SCALE`, `SPRITE_OFFSET`, `WALK_FRAMES`,
`HUD_ICON_SIZE`…) sont lus dans `assets/` et dans les scripts GDScript. Après
un changement de sprite, de constante ou d'ébauche :

```
python3 tools/pixel-editor/build.py
```

Modifier `template.html`, jamais `index.html` directement. Pour ajouter un
sprite, ajouter une ligne dans la liste `SPRITES` de `build.py`.

Le dossier `tools/` contient un `.gdignore` : Godot l'ignore entièrement.

## Après un nouveau sprite d'arbre, de rocher ou de Town Center

La zone de clic de ces objets suit la forme du dessin. Elle est calculée à
partir du PNG par :

```
python3 tools/hit_shapes.py
```

Le script affiche les constantes `HIT_WOOD`, `HIT_GOLD` et `HIT_SPRITE` à
recopier dans `scripts/resource_node.gd` et `scenes/entities/town_center.gd`.
Si on oublie, le test des zones de clic (`tests/`) échoue et le signale.
