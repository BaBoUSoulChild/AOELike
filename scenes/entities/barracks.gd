extends Building

class_name Barracks

## La caserne (#46) : elle produit le soldat. Son prix, ses PV, son chantier
## et ce qu'elle produit viennent de sa fiche dans resources/batiments.cfg ;
## le reste de la base commune Building (#53). Emprise de deux tuiles.
## Son dessin breton, en bois ou en pierre (#70), avec ses états de dégâts
## (#45), sa cour d'entraînement (mannequins de paille, râtelier, cible) et
## son étendard.

## Dessins au nouveau style (tools/pixel-art/make_barracks_v2.py), à la
## bonne taille : emprise de 5 tuiles, échelle 1. Toile 680 × 580, centre
## de l'emprise en (340, 400).
const TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/barracks.png")
const TEX_DAMAGED: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/barracks_damaged.png")
const TEX_BURNING: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/barracks_burning.png")
const TEX_RUIN: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/barracks_ruin.png")
const TEX_STONE: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/barracks_stone.png")
const TEX_STONE_DAMAGED: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/barracks_stone_damaged.png")
const TEX_STONE_BURNING: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/barracks_stone_burning.png")
const TEX_STONE_RUIN: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/barracks_stone_ruin.png")
## Celle du camp ennemi (#80) : mêmes formes, aux couleurs des pillards
## (toit prune, bois sombre, étendard rouille, pieux), en bois seulement ;
## tirée par le même script, elle a la même zone de clic et les mêmes foyers.
const TEX_ENEMY: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/barracks/enemy_barracks.png"),
	preload("res://assets/civilizations/bretons/buildings/barracks/enemy_barracks_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/barracks/enemy_barracks_burning.png"),
	preload("res://assets/civilizations/bretons/buildings/barracks/enemy_barracks_ruin.png"),
]
## La bannière de l'étendard, au vent, et sa place dans le dessin (tirée par
## make_motion.py) : celle du village, celle des pillards.
const TEX_FLAG: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/motion_flag.png")
const TEX_FLAG_BURNING: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/motion_flag_burning.png")
const TEX_FLAG_ENEMY: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/motion_flag_enemy.png")
const TEX_FLAG_ENEMY_BURNING: Texture2D = preload("res://assets/civilizations/bretons/buildings/barracks/motion_flag_enemy_burning.png")
const FLAG_AT: Vector2 = Vector2(212.0, 118.0)
const SPRITE_SCALE: float = 1.0
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -110.0)
## En feu : les flammes sortent de ces trous du toit (pixels du dessin).
const FIRE_SPOTS: Array[Vector2] = [Vector2(327.0, 141.0), Vector2(472.0, 178.0), Vector2(387.0, 195.0)]

## Zones de clic du dessin, en coordonnées locales : enveloppes des pixels
## opaques, affichées par tools/pixel-art/make_barracks_v2.py.
const HIT_SPRITE: Array[Vector2] = [Vector2(-320.0, 0.0), Vector2(-298.0, -10.0), Vector2(-298.0, -28.0), Vector2(-294.0, -30.0), Vector2(-290.0, -28.0),
	Vector2(-290.0, -23.0), Vector2(-285.0, -21.0), Vector2(-285.0, -32.0), Vector2(-283.0, -34.0), Vector2(-283.0, -32.0),
	Vector2(-281.0, -32.0), Vector2(-280.0, -30.0), Vector2(-280.0, -25.0), Vector2(-278.0, -20.0), Vector2(-268.0, -25.0),
	Vector2(-268.0, -27.0), Vector2(-266.0, -26.0), Vector2(-132.0, -93.0), Vector2(-132.0, -204.0), Vector2(-131.0, -204.0),
	Vector2(-130.0, -293.0), Vector2(-128.0, -292.0), Vector2(-128.0, -285.0), Vector2(-102.0, -273.0), Vector2(-65.0, -363.0),
	Vector2(228.0, -217.0), Vector2(235.0, -208.0), Vector2(235.0, -206.0), Vector2(238.0, -204.0), Vector2(240.0, -199.0),
	Vector2(246.0, -193.0), Vector2(248.0, -188.0), Vector2(251.0, -186.0), Vector2(253.0, -181.0), Vector2(259.0, -175.0),
	Vector2(261.0, -170.0), Vector2(264.0, -168.0), Vector2(266.0, -163.0), Vector2(272.0, -157.0), Vector2(274.0, -152.0),
	Vector2(280.0, -146.0), Vector2(282.0, -141.0), Vector2(285.0, -139.0), Vector2(287.0, -134.0), Vector2(295.0, -125.0),
	Vector2(295.0, -12.0), Vector2(321.0, 0.0), Vector2(321.0, 1.0), Vector2(1.0, 161.0), Vector2(-320.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-320.0, 0.0), Vector2(-298.0, -10.0), Vector2(-298.0, -14.0), Vector2(-290.0, -14.0), Vector2(-272.0, -23.0),
	Vector2(-270.0, -29.0), Vector2(-266.0, -26.0), Vector2(-130.0, -94.0), Vector2(-130.0, -108.0), Vector2(-128.0, -108.0),
	Vector2(-128.0, -96.0), Vector2(-110.0, -104.0), Vector2(-108.0, -192.0), Vector2(-83.0, -203.0), Vector2(-83.0, -140.0),
	Vector2(-71.0, -145.0), Vector2(-69.0, -149.0), Vector2(-58.0, -154.0), Vector2(-58.0, -208.0), Vector2(-47.0, -214.0),
	Vector2(-45.0, -214.0), Vector2(-45.0, -208.0), Vector2(-43.0, -208.0), Vector2(-33.0, -214.0), Vector2(-31.0, -209.0),
	Vector2(-19.0, -215.0), Vector2(-19.0, -190.0), Vector2(-17.0, -190.0), Vector2(-6.0, -196.0), Vector2(-6.0, -218.0),
	Vector2(3.0, -222.0), Vector2(3.0, -192.0), Vector2(15.0, -187.0), Vector2(15.0, -233.0), Vector2(27.0, -228.0),
	Vector2(28.0, -221.0), Vector2(41.0, -215.0), Vector2(41.0, -181.0), Vector2(53.0, -176.0), Vector2(53.0, -191.0),
	Vector2(66.0, -185.0), Vector2(66.0, -181.0), Vector2(78.0, -175.0), Vector2(79.0, -188.0), Vector2(91.0, -182.0),
	Vector2(92.0, -191.0), Vector2(105.0, -185.0), Vector2(105.0, -138.0), Vector2(117.0, -133.0), Vector2(117.0, -128.0),
	Vector2(130.0, -122.0), Vector2(130.0, -175.0), Vector2(143.0, -169.0), Vector2(144.0, -141.0), Vector2(156.0, -136.0),
	Vector2(156.0, -157.0), Vector2(169.0, -151.0), Vector2(169.0, -100.0), Vector2(179.0, -95.0), Vector2(181.0, -95.0),
	Vector2(181.0, -124.0), Vector2(194.0, -118.0), Vector2(194.0, -135.0), Vector2(207.0, -129.0), Vector2(207.0, -96.0),
	Vector2(219.0, -90.0), Vector2(220.0, -137.0), Vector2(232.0, -132.0), Vector2(234.0, -127.0), Vector2(244.0, -123.0),
	Vector2(245.0, -64.0), Vector2(256.0, -59.0), Vector2(270.0, -65.0), Vector2(272.0, -85.0), Vector2(272.0, -24.0),
	Vector2(321.0, 0.0), Vector2(321.0, 1.0), Vector2(265.0, 28.0), Vector2(265.0, 31.0), Vector2(258.0, 32.0),
	Vector2(258.0, 35.0), Vector2(254.0, 34.0), Vector2(254.0, 43.0), Vector2(252.0, 43.0), Vector2(252.0, 46.0),
	Vector2(248.0, 46.0), Vector2(247.0, 37.0), Vector2(242.0, 40.0), Vector2(242.0, 42.0), Vector2(237.0, 42.0),
	Vector2(237.0, 49.0), Vector2(232.0, 49.0), Vector2(231.0, 45.0), Vector2(1.0, 161.0), Vector2(-320.0, 1.0)]
const HIT_STONE: Array[Vector2] = [Vector2(-320.0, 0.0), Vector2(-298.0, -10.0), Vector2(-298.0, -28.0), Vector2(-294.0, -30.0), Vector2(-290.0, -28.0),
	Vector2(-289.0, -22.0), Vector2(-280.0, -19.0), Vector2(-132.0, -93.0), Vector2(-132.0, -204.0), Vector2(-131.0, -204.0),
	Vector2(-130.0, -293.0), Vector2(-128.0, -292.0), Vector2(-128.0, -285.0), Vector2(-102.0, -273.0), Vector2(-65.0, -363.0),
	Vector2(228.0, -217.0), Vector2(235.0, -208.0), Vector2(235.0, -206.0), Vector2(238.0, -204.0), Vector2(240.0, -199.0),
	Vector2(246.0, -193.0), Vector2(248.0, -188.0), Vector2(251.0, -186.0), Vector2(253.0, -181.0), Vector2(259.0, -175.0),
	Vector2(261.0, -170.0), Vector2(264.0, -168.0), Vector2(266.0, -163.0), Vector2(272.0, -157.0), Vector2(274.0, -152.0),
	Vector2(280.0, -146.0), Vector2(282.0, -141.0), Vector2(285.0, -139.0), Vector2(287.0, -134.0), Vector2(295.0, -125.0),
	Vector2(295.0, -12.0), Vector2(321.0, 0.0), Vector2(321.0, 1.0), Vector2(1.0, 161.0), Vector2(-320.0, 1.0)]
const HIT_STONE_RUIN: Array[Vector2] = [Vector2(-320.0, 0.0), Vector2(-298.0, -10.0), Vector2(-298.0, -14.0), Vector2(-290.0, -14.0), Vector2(-130.0, -94.0),
	Vector2(-130.0, -108.0), Vector2(-128.0, -108.0), Vector2(-128.0, -96.0), Vector2(-110.0, -104.0), Vector2(-108.0, -192.0),
	Vector2(-83.0, -203.0), Vector2(-83.0, -140.0), Vector2(-71.0, -145.0), Vector2(-69.0, -149.0), Vector2(-58.0, -154.0),
	Vector2(-58.0, -208.0), Vector2(-47.0, -214.0), Vector2(-45.0, -214.0), Vector2(-45.0, -208.0), Vector2(-43.0, -208.0),
	Vector2(-33.0, -214.0), Vector2(-31.0, -209.0), Vector2(-19.0, -215.0), Vector2(-19.0, -190.0), Vector2(-17.0, -190.0),
	Vector2(-6.0, -196.0), Vector2(-6.0, -218.0), Vector2(3.0, -222.0), Vector2(3.0, -192.0), Vector2(15.0, -187.0),
	Vector2(15.0, -233.0), Vector2(27.0, -228.0), Vector2(28.0, -221.0), Vector2(41.0, -215.0), Vector2(41.0, -181.0),
	Vector2(53.0, -176.0), Vector2(53.0, -191.0), Vector2(66.0, -185.0), Vector2(66.0, -181.0), Vector2(78.0, -175.0),
	Vector2(79.0, -188.0), Vector2(91.0, -182.0), Vector2(92.0, -191.0), Vector2(105.0, -185.0), Vector2(105.0, -138.0),
	Vector2(117.0, -133.0), Vector2(117.0, -128.0), Vector2(130.0, -122.0), Vector2(130.0, -175.0), Vector2(143.0, -169.0),
	Vector2(144.0, -141.0), Vector2(156.0, -136.0), Vector2(156.0, -157.0), Vector2(169.0, -151.0), Vector2(169.0, -100.0),
	Vector2(179.0, -95.0), Vector2(181.0, -95.0), Vector2(181.0, -124.0), Vector2(194.0, -118.0), Vector2(194.0, -135.0),
	Vector2(207.0, -129.0), Vector2(207.0, -96.0), Vector2(219.0, -90.0), Vector2(220.0, -137.0), Vector2(232.0, -132.0),
	Vector2(234.0, -127.0), Vector2(244.0, -123.0), Vector2(245.0, -64.0), Vector2(256.0, -59.0), Vector2(270.0, -65.0),
	Vector2(272.0, -85.0), Vector2(272.0, -24.0), Vector2(321.0, 0.0), Vector2(321.0, 1.0), Vector2(265.0, 28.0),
	Vector2(265.0, 31.0), Vector2(258.0, 32.0), Vector2(258.0, 35.0), Vector2(254.0, 34.0), Vector2(254.0, 43.0),
	Vector2(252.0, 43.0), Vector2(252.0, 46.0), Vector2(248.0, 46.0), Vector2(247.0, 37.0), Vector2(242.0, 40.0),
	Vector2(242.0, 42.0), Vector2(237.0, 42.0), Vector2(237.0, 49.0), Vector2(232.0, 49.0), Vector2(231.0, 45.0),
	Vector2(1.0, 161.0), Vector2(-320.0, 1.0)]

func _init() -> void:
	type_id = "caserne"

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

func _make_motions() -> Array[BuildingMotion]:
	if faction != Unit.Faction.PLAYER:
		return [BuildingMotion.wind(TEX_FLAG_ENEMY, TEX_FLAG_ENEMY_BURNING, FLAG_AT)]
	return [BuildingMotion.wind(TEX_FLAG, TEX_FLAG_BURNING, FLAG_AT)]

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	if build_material == "pierre":
		return HIT_STONE_RUIN if _ruined else HIT_STONE
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 340.0
