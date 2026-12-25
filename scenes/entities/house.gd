extends Building

class_name House

## La maison (#90) : 5 places de population, et son dessin breton, en bois
## (colombages et toit rose) ou en pierre (#70 : pierres rondes et toit lilas), avec ses
## états de dégâts (#45). Le reste (coût, PV, chantier) vient de sa
## fiche dans resources/batiments.cfg et de la base commune Building (#53).

## Dessins au nouveau style, tirés par tools/pixel-art/make_house_v2.py, à
## la bonne taille : emprise de 3 tuiles, échelle 1. Toile 400 × 372, centre
## de l'emprise en (200, 266).
const TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/buildings/house/house.png")
const TEX_DAMAGED: Texture2D = preload("res://assets/civilizations/bretons/buildings/house/house_damaged.png")
const TEX_BURNING: Texture2D = preload("res://assets/civilizations/bretons/buildings/house/house_burning.png")
const TEX_RUIN: Texture2D = preload("res://assets/civilizations/bretons/buildings/house/house_ruin.png")
const TEX_STONE: Texture2D = preload("res://assets/civilizations/bretons/buildings/house/house_stone.png")
const TEX_STONE_DAMAGED: Texture2D = preload("res://assets/civilizations/bretons/buildings/house/house_stone_damaged.png")
const TEX_STONE_BURNING: Texture2D = preload("res://assets/civilizations/bretons/buildings/house/house_stone_burning.png")
const TEX_STONE_RUIN: Texture2D = preload("res://assets/civilizations/bretons/buildings/house/house_stone_ruin.png")
## Négligées (#55), sous 50 % d'entretien : tirées par tools/pixel-art/make_house_v2.py.
const TEX_NEGLECTED: Texture2D = preload("res://assets/civilizations/bretons/buildings/house/house_neglected.png")
const TEX_STONE_NEGLECTED: Texture2D = preload("res://assets/civilizations/bretons/buildings/house/house_stone_neglected.png")
const CANVAS: Vector2 = Vector2(400, 372)
const ANCHOR: Vector2 = Vector2(200, 266)
const SPRITE_SCALE: float = 1.0
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -80.0)  # CANVAS / 2 - ANCHOR
## En feu : les flammes sortent de ces trous du toit (pixels du dessin, les
## mêmes pour les deux matériaux).
const FIRE_SPOTS: Array[Vector2] = [Vector2(179.0, 149.0), Vector2(232.0, 140.0)]

## Zones de clic du dessin (toit compris), en coordonnées locales : affichées
## par make_house_v2.py.
const HIT_SPRITE: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(-123.0, -34.0), Vector2(-123.0, -100.0), Vector2(-68.0, -223.0), Vector2(-57.0, -218.0),
	Vector2(-57.0, -249.0), Vector2(-36.0, -259.0), Vector2(-15.0, -249.0), Vector2(-15.0, -196.0), Vector2(69.0, -155.0),
	Vector2(122.0, -88.0), Vector2(124.0, -85.0), Vector2(124.0, -34.0), Vector2(193.0, 0.0), Vector2(193.0, 1.0),
	Vector2(1.0, 97.0), Vector2(-192.0, 1.0)]
const HIT_STONE: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(-123.0, -34.0), Vector2(-123.0, -100.0), Vector2(-68.0, -223.0), Vector2(-57.0, -218.0),
	Vector2(-57.0, -249.0), Vector2(-36.0, -259.0), Vector2(-15.0, -249.0), Vector2(-15.0, -196.0), Vector2(69.0, -155.0),
	Vector2(122.0, -88.0), Vector2(124.0, -85.0), Vector2(124.0, -34.0), Vector2(193.0, 0.0), Vector2(193.0, 1.0),
	Vector2(1.0, 97.0), Vector2(-192.0, 1.0)]
const HIT_STONE_RUIN: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(-106.0, -42.0), Vector2(-106.0, -91.0), Vector2(-80.0, -103.0), Vector2(-80.0, -58.0),
	Vector2(-55.0, -71.0), Vector2(-54.0, -111.0), Vector2(-52.0, -111.0), Vector2(-52.0, -147.0), Vector2(-36.0, -155.0),
	Vector2(-19.0, -147.0), Vector2(-17.0, -97.0), Vector2(-7.0, -92.0), Vector2(-5.0, -93.0), Vector2(-5.0, -123.0),
	Vector2(-3.0, -123.0), Vector2(7.0, -118.0), Vector2(7.0, -113.0), Vector2(20.0, -107.0), Vector2(21.0, -85.0),
	Vector2(33.0, -80.0), Vector2(33.0, -88.0), Vector2(35.0, -88.0), Vector2(57.0, -74.0), Vector2(59.0, -74.0),
	Vector2(59.0, -82.0), Vector2(69.0, -77.0), Vector2(71.0, -77.0), Vector2(71.0, -82.0), Vector2(73.0, -82.0),
	Vector2(84.0, -76.0), Vector2(85.0, -53.0), Vector2(95.0, -49.0), Vector2(95.0, -51.0), Vector2(107.0, -56.0),
	Vector2(107.0, -42.0), Vector2(193.0, 0.0), Vector2(193.0, 1.0), Vector2(1.0, 97.0), Vector2(-192.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(-106.0, -42.0), Vector2(-106.0, -91.0), Vector2(-80.0, -103.0), Vector2(-80.0, -58.0),
	Vector2(-55.0, -71.0), Vector2(-54.0, -111.0), Vector2(-52.0, -111.0), Vector2(-52.0, -147.0), Vector2(-36.0, -155.0),
	Vector2(-19.0, -147.0), Vector2(-17.0, -97.0), Vector2(-7.0, -92.0), Vector2(-5.0, -93.0), Vector2(-5.0, -123.0),
	Vector2(-3.0, -123.0), Vector2(7.0, -118.0), Vector2(7.0, -113.0), Vector2(20.0, -107.0), Vector2(21.0, -85.0),
	Vector2(33.0, -80.0), Vector2(33.0, -88.0), Vector2(35.0, -88.0), Vector2(57.0, -74.0), Vector2(59.0, -74.0),
	Vector2(59.0, -82.0), Vector2(69.0, -77.0), Vector2(71.0, -77.0), Vector2(71.0, -82.0), Vector2(73.0, -82.0),
	Vector2(84.0, -76.0), Vector2(85.0, -53.0), Vector2(99.0, -46.0), Vector2(107.0, -49.0), Vector2(107.0, -42.0),
	Vector2(193.0, 0.0), Vector2(193.0, 1.0), Vector2(1.0, 97.0), Vector2(-192.0, 1.0)]

func _init() -> void:
	type_id = "maison"

func _neglected_texture() -> Texture2D:
	return TEX_STONE_NEGLECTED if build_material == "pierre" else TEX_NEGLECTED

func _state_textures() -> Array[Texture2D]:
	if build_material == "pierre":
		return [TEX_STONE, TEX_STONE_DAMAGED, TEX_STONE_BURNING, TEX_STONE_RUIN]
	return [TEXTURE, TEX_DAMAGED, TEX_BURNING, TEX_RUIN]

## Le dessin est fait à la taille de son emprise, 3 tuiles (nouveau style).
func _drawing_tiles() -> int:
	return 3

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
	return 240.0
