extends Building

class_name Stable

## L'écurie (#47) : elle produit le chevalier ; c'est le bâtiment le plus
## cher. Son prix, ses PV, son chantier et ce qu'elle produit viennent de sa
## fiche dans resources/batiments.cfg ; le reste de la base commune Building
## (#53). Emprise de deux tuiles. Son dessin breton, en bois ou en pierre
## (#70), avec ses états de dégâts (#45) : une grange basse aux grandes
## portes, ses box où passent des têtes de chevaux, son paddock (abreuvoir,
## bottes de foin, barre d'attache).

## Dessins au nouveau style (tools/pixel-art/make_stable_v2.py), à la
## bonne taille : emprise de 5 tuiles, échelle 1. Toile 680 × 560, centre
## de l'emprise en (340, 390).
const TEXTURE: Texture2D = preload("res://assets/shared/buildings/stable.png")
const TEX_DAMAGED: Texture2D = preload("res://assets/shared/buildings/stable_damaged.png")
const TEX_BURNING: Texture2D = preload("res://assets/shared/buildings/stable_burning.png")
const TEX_RUIN: Texture2D = preload("res://assets/shared/buildings/stable_ruin.png")
const TEX_STONE: Texture2D = preload("res://assets/shared/buildings/stable_stone.png")
const TEX_STONE_DAMAGED: Texture2D = preload("res://assets/shared/buildings/stable_stone_damaged.png")
const TEX_STONE_BURNING: Texture2D = preload("res://assets/shared/buildings/stable_stone_burning.png")
const TEX_STONE_RUIN: Texture2D = preload("res://assets/shared/buildings/stable_stone_ruin.png")
## Celle du camp ennemi (#80) : mêmes formes, aux couleurs des pillards
## (toit prune, bois sombre, étendard rouille, pieux), en bois seulement ;
## tirée par le même script, elle a la même zone de clic et les mêmes foyers.
const TEX_ENEMY: Array[Texture2D] = [
	preload("res://assets/shared/buildings/enemy_stable.png"),
	preload("res://assets/shared/buildings/enemy_stable_damaged.png"),
	preload("res://assets/shared/buildings/enemy_stable_burning.png"),
	preload("res://assets/shared/buildings/enemy_stable_ruin.png"),
]
const SPRITE_SCALE: float = 1.0
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -110.0)
## En feu : les flammes sortent de ces trous du toit (pixels du dessin).
const FIRE_SPOTS: Array[Vector2] = [Vector2(233.0, 232.0), Vector2(370.0, 185.0), Vector2(285.0, 175.0)]

## Zones de clic du dessin, en coordonnées locales : enveloppes des pixels
## opaques, affichées par tools/pixel-art/make_stable_v2.py.
const HIT_SPRITE: Array[Vector2] = [Vector2(-320.0, 0.0), Vector2(-294.0, -12.0), Vector2(-294.0, -93.0), Vector2(-218.0, -171.0), Vector2(-119.0, -220.0),
	Vector2(-119.0, -268.0), Vector2(-84.0, -295.0), Vector2(-84.0, -335.0), Vector2(-80.0, -335.0), Vector2(-80.0, -332.0),
	Vector2(-73.0, -332.0), Vector2(-73.0, -338.0), Vector2(-72.0, -332.0), Vector2(-65.0, -332.0), Vector2(-65.0, -334.0),
	Vector2(-61.0, -332.0), Vector2(-61.0, -296.0), Vector2(-25.0, -267.0), Vector2(74.0, -316.0), Vector2(150.0, -162.0),
	Vector2(150.0, -85.0), Vector2(253.0, -33.0), Vector2(255.0, -33.0), Vector2(256.0, -216.0), Vector2(258.0, -215.0),
	Vector2(259.0, -207.0), Vector2(289.0, -193.0), Vector2(290.0, -20.0), Vector2(293.0, -21.0), Vector2(293.0, -27.0),
	Vector2(298.0, -29.0), Vector2(301.0, -37.0), Vector2(301.0, -35.0), Vector2(303.0, -35.0), Vector2(303.0, -8.0),
	Vector2(321.0, 0.0), Vector2(321.0, 1.0), Vector2(1.0, 161.0), Vector2(-320.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-320.0, 0.0), Vector2(-273.0, -23.0), Vector2(-273.0, -102.0), Vector2(-261.0, -107.0), Vector2(-259.0, -111.0),
	Vector2(-247.0, -116.0), Vector2(-247.0, -93.0), Vector2(-235.0, -98.0), Vector2(-235.0, -83.0), Vector2(-222.0, -89.0),
	Vector2(-222.0, -70.0), Vector2(-209.0, -76.0), Vector2(-209.0, -125.0), Vector2(-196.0, -131.0), Vector2(-196.0, -117.0),
	Vector2(-183.0, -123.0), Vector2(-183.0, -145.0), Vector2(-173.0, -150.0), Vector2(-171.0, -150.0), Vector2(-171.0, -123.0),
	Vector2(-159.0, -128.0), Vector2(-158.0, -158.0), Vector2(-146.0, -164.0), Vector2(-145.0, -164.0), Vector2(-145.0, -128.0),
	Vector2(-132.0, -134.0), Vector2(-131.0, -174.0), Vector2(-121.0, -179.0), Vector2(-119.0, -179.0), Vector2(-119.0, -174.0),
	Vector2(-118.0, -174.0), Vector2(-107.0, -180.0), Vector2(-107.0, -158.0), Vector2(-105.0, -158.0), Vector2(-94.0, -164.0),
	Vector2(-93.0, -174.0), Vector2(-81.0, -179.0), Vector2(-81.0, -190.0), Vector2(-69.0, -196.0), Vector2(-68.0, -196.0),
	Vector2(-68.0, -161.0), Vector2(-55.0, -167.0), Vector2(-55.0, -194.0), Vector2(-43.0, -199.0), Vector2(-43.0, -218.0),
	Vector2(-30.0, -224.0), Vector2(-30.0, -185.0), Vector2(-29.0, -185.0), Vector2(-17.0, -191.0), Vector2(-17.0, -231.0),
	Vector2(-5.0, -237.0), Vector2(-4.0, -237.0), Vector2(-3.0, -225.0), Vector2(7.0, -220.0), Vector2(9.0, -220.0),
	Vector2(9.0, -227.0), Vector2(11.0, -227.0), Vector2(19.0, -222.0), Vector2(21.0, -222.0), Vector2(22.0, -225.0),
	Vector2(34.0, -219.0), Vector2(34.0, -228.0), Vector2(35.0, -228.0), Vector2(47.0, -222.0), Vector2(48.0, -207.0),
	Vector2(60.0, -202.0), Vector2(60.0, -213.0), Vector2(73.0, -207.0), Vector2(73.0, -148.0), Vector2(84.0, -142.0),
	Vector2(85.0, -142.0), Vector2(85.0, -171.0), Vector2(98.0, -165.0), Vector2(98.0, -196.0), Vector2(111.0, -190.0),
	Vector2(112.0, -169.0), Vector2(124.0, -164.0), Vector2(124.0, -180.0), Vector2(129.0, -178.0), Vector2(129.0, -95.0),
	Vector2(255.0, -32.0), Vector2(256.0, -32.0), Vector2(256.0, -37.0), Vector2(258.0, -37.0), Vector2(259.0, -30.0),
	Vector2(291.0, -14.0), Vector2(293.0, -14.0), Vector2(293.0, -27.0), Vector2(298.0, -29.0), Vector2(299.0, -27.0),
	Vector2(301.0, -27.0), Vector2(301.0, -9.0), Vector2(321.0, 0.0), Vector2(321.0, 1.0), Vector2(287.0, 17.0),
	Vector2(287.0, 25.0), Vector2(271.0, 33.0), Vector2(257.0, 32.0), Vector2(1.0, 161.0), Vector2(-244.0, 38.0),
	Vector2(-246.0, 38.0), Vector2(-246.0, 42.0), Vector2(-250.0, 42.0), Vector2(-250.0, 35.0), Vector2(-320.0, 1.0)]
const HIT_STONE: Array[Vector2] = [Vector2(-320.0, 0.0), Vector2(-294.0, -12.0), Vector2(-294.0, -93.0), Vector2(-218.0, -171.0), Vector2(-119.0, -220.0),
	Vector2(-119.0, -268.0), Vector2(-84.0, -295.0), Vector2(-84.0, -335.0), Vector2(-80.0, -335.0), Vector2(-80.0, -332.0),
	Vector2(-73.0, -332.0), Vector2(-73.0, -338.0), Vector2(-72.0, -332.0), Vector2(-65.0, -332.0), Vector2(-65.0, -334.0),
	Vector2(-61.0, -332.0), Vector2(-61.0, -296.0), Vector2(-25.0, -267.0), Vector2(74.0, -316.0), Vector2(150.0, -162.0),
	Vector2(150.0, -85.0), Vector2(283.0, -18.0), Vector2(293.0, -21.0), Vector2(293.0, -27.0), Vector2(298.0, -29.0),
	Vector2(301.0, -27.0), Vector2(301.0, -9.0), Vector2(321.0, 0.0), Vector2(321.0, 1.0), Vector2(1.0, 161.0),
	Vector2(-320.0, 1.0)]
const HIT_STONE_RUIN: Array[Vector2] = [Vector2(-320.0, 0.0), Vector2(-273.0, -23.0), Vector2(-273.0, -102.0), Vector2(-261.0, -107.0), Vector2(-259.0, -111.0),
	Vector2(-247.0, -116.0), Vector2(-247.0, -93.0), Vector2(-235.0, -98.0), Vector2(-235.0, -83.0), Vector2(-222.0, -89.0),
	Vector2(-222.0, -70.0), Vector2(-209.0, -76.0), Vector2(-209.0, -125.0), Vector2(-196.0, -131.0), Vector2(-196.0, -117.0),
	Vector2(-183.0, -123.0), Vector2(-183.0, -145.0), Vector2(-173.0, -150.0), Vector2(-171.0, -150.0), Vector2(-171.0, -123.0),
	Vector2(-159.0, -128.0), Vector2(-158.0, -158.0), Vector2(-146.0, -164.0), Vector2(-145.0, -164.0), Vector2(-145.0, -128.0),
	Vector2(-132.0, -134.0), Vector2(-131.0, -174.0), Vector2(-121.0, -179.0), Vector2(-119.0, -179.0), Vector2(-119.0, -174.0),
	Vector2(-118.0, -174.0), Vector2(-107.0, -180.0), Vector2(-107.0, -158.0), Vector2(-105.0, -158.0), Vector2(-94.0, -164.0),
	Vector2(-93.0, -174.0), Vector2(-81.0, -179.0), Vector2(-81.0, -190.0), Vector2(-69.0, -196.0), Vector2(-68.0, -196.0),
	Vector2(-68.0, -161.0), Vector2(-55.0, -167.0), Vector2(-55.0, -194.0), Vector2(-43.0, -199.0), Vector2(-43.0, -218.0),
	Vector2(-30.0, -224.0), Vector2(-30.0, -185.0), Vector2(-29.0, -185.0), Vector2(-17.0, -191.0), Vector2(-17.0, -231.0),
	Vector2(-5.0, -237.0), Vector2(-4.0, -237.0), Vector2(-3.0, -225.0), Vector2(7.0, -220.0), Vector2(9.0, -220.0),
	Vector2(9.0, -227.0), Vector2(11.0, -227.0), Vector2(19.0, -222.0), Vector2(21.0, -222.0), Vector2(22.0, -225.0),
	Vector2(34.0, -219.0), Vector2(34.0, -228.0), Vector2(35.0, -228.0), Vector2(47.0, -222.0), Vector2(48.0, -207.0),
	Vector2(60.0, -202.0), Vector2(60.0, -213.0), Vector2(73.0, -207.0), Vector2(73.0, -148.0), Vector2(84.0, -142.0),
	Vector2(85.0, -142.0), Vector2(85.0, -171.0), Vector2(98.0, -165.0), Vector2(98.0, -196.0), Vector2(111.0, -190.0),
	Vector2(112.0, -169.0), Vector2(124.0, -164.0), Vector2(124.0, -180.0), Vector2(129.0, -178.0), Vector2(129.0, -95.0),
	Vector2(291.0, -14.0), Vector2(293.0, -14.0), Vector2(293.0, -27.0), Vector2(298.0, -29.0), Vector2(299.0, -27.0),
	Vector2(301.0, -27.0), Vector2(301.0, -9.0), Vector2(321.0, 0.0), Vector2(321.0, 1.0), Vector2(1.0, 161.0),
	Vector2(-244.0, 38.0), Vector2(-246.0, 38.0), Vector2(-246.0, 42.0), Vector2(-250.0, 42.0), Vector2(-250.0, 35.0),
	Vector2(-320.0, 1.0)]

func _init() -> void:
	type_id = "ecurie"

func _state_textures() -> Array[Texture2D]:
	if faction != Unit.Faction.PLAYER:
		return TEX_ENEMY
	if build_material == "pierre":
		return [TEX_STONE, TEX_STONE_DAMAGED, TEX_STONE_BURNING, TEX_STONE_RUIN]
	return [TEXTURE, TEX_DAMAGED, TEX_BURNING, TEX_RUIN]

## Le dessin est fait à la taille de son emprise (nouveau style).
func _drawing_tiles() -> int:
	return get_footprint_tiles()

func _sprite_scale() -> float:
	return SPRITE_SCALE

func _sprite_offset() -> Vector2:
	return SPRITE_OFFSET

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	if build_material == "pierre":
		return HIT_STONE_RUIN if _ruined else HIT_STONE
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 310.0
