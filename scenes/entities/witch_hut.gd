extends Building

class_name WitchHut

## La hutte de la sorcière (#78) : une hutte ronde sous un toit de chaume
## pointu, un chaudron fumant devant. Disponible dès le début (décidé :
## 75 bois, 150 PV) ; on y produit une sorcière, une seule par hutte.

## Dessins au nouveau style, tirés par tools/pixel-art/make_witch_hut_v2.py,
## à la bonne taille (emprise de 2 tuiles, échelle 1) : toile 300 × 300,
## centre de l'emprise en (150, 200).
const TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/witch_hut/witch_hut.png"),
	preload("res://assets/civilizations/bretons/buildings/witch_hut/witch_hut_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/witch_hut/witch_hut_burning.png"),
	preload("res://assets/civilizations/bretons/buildings/witch_hut/witch_hut_ruin.png"),
]
const CANVAS: Vector2 = Vector2(300, 300)
const ANCHOR: Vector2 = Vector2(150, 200)
## En feu : les trous du chaume (pixels du dessin), tirés par make_witch_hut_v2.py.
const FIRE_SPOTS: Array[Vector2] = [Vector2(130.0, 136.0), Vector2(178.0, 123.0), Vector2(165.0, 98.0)]
## Zone de clic du dessin, en coordonnées locales : tirée par make_witch_hut_v2.py.
const HIT_SPRITE: Array[Vector2] = [Vector2(-128.0, 0.0), Vector2(-90.0, -18.0), Vector2(-87.0, -22.0), Vector2(-82.0, -22.0), Vector2(-74.0, -26.0),
	Vector2(-73.0, -33.0), Vector2(-68.0, -36.0), Vector2(-58.0, -34.0), Vector2(-58.0, -53.0), Vector2(-56.0, -59.0),
	Vector2(-31.0, -98.0), Vector2(-17.0, -112.0), Vector2(-4.0, -121.0), Vector2(17.0, -131.0), Vector2(34.0, -136.0),
	Vector2(34.0, -149.0), Vector2(37.0, -152.0), Vector2(40.0, -152.0), Vector2(40.0, -143.0), Vector2(43.0, -143.0),
	Vector2(43.0, -101.0), Vector2(67.0, -65.0), Vector2(67.0, -30.0), Vector2(129.0, 0.0), Vector2(129.0, 1.0),
	Vector2(1.0, 65.0), Vector2(-128.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-128.0, 0.0), Vector2(-90.0, -18.0), Vector2(-87.0, -22.0), Vector2(-82.0, -22.0), Vector2(-74.0, -26.0),
	Vector2(-74.0, -31.0), Vector2(-72.0, -34.0), Vector2(-68.0, -36.0), Vector2(-62.0, -36.0), Vector2(-58.0, -34.0),
	Vector2(-28.0, -49.0), Vector2(-28.0, -56.0), Vector2(-25.0, -56.0), Vector2(-23.0, -58.0), Vector2(-20.0, -58.0),
	Vector2(-20.0, -56.0), Vector2(-15.0, -58.0), Vector2(-10.0, -58.0), Vector2(0.0, -64.0), Vector2(19.0, -54.0),
	Vector2(23.0, -55.0), Vector2(28.0, -53.0), Vector2(28.0, -55.0), Vector2(30.0, -55.0), Vector2(33.0, -54.0),
	Vector2(34.0, -52.0), Vector2(35.0, -54.0), Vector2(37.0, -54.0), Vector2(43.0, -49.0), Vector2(43.0, -42.0),
	Vector2(129.0, 0.0), Vector2(129.0, 1.0), Vector2(1.0, 65.0), Vector2(-128.0, 1.0)]

func _init() -> void:
	type_id = "hutte_sorciere"

func _state_textures() -> Array[Texture2D]:
	return TEXTURES

func _drawing_tiles() -> int:
	return 2

func _sprite_scale() -> float:
	return 1.0

func _sprite_offset() -> Vector2:
	return CANVAS / 2.0 - ANCHOR

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 166.0
