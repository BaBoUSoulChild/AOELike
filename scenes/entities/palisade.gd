extends Building

class_name Palisade

## La palissade du camp ennemi (#80) : un pieu par tuile, posé en anneau
## autour du camp. Chaque pieu se dessine vers ses voisins de palissade
## (links), pour former un mur continu ; une porte est un trou dans
## l'anneau. Elle se frappe et tombe comme n'importe quel bâtiment ; on la
## contourne (elle bouche ses cases de la recherche de chemin).
## Fiche : [palissade] dans resources/batiments.cfg.

## Planches de 4 × 4 cases au nouveau style, tirées par
## tools/pixel-art/make_palisade_v2.py : une case de 160 × 160 par
## combinaison de voisins (bit 1 : x + 1, 2 : x − 1, 4 : y + 1, 8 : y − 1),
## centre de la tuile en (80, 116), échelle 1.
const SHEETS: Array[Texture2D] = [
	preload("res://assets/shared/buildings/palisade.png"),
	preload("res://assets/shared/buildings/palisade_damaged.png"),
	preload("res://assets/shared/buildings/palisade_ruin.png"),
]
const CELL: Vector2 = Vector2(160, 160)
const ANCHOR: Vector2 = Vector2(80, 116)
const LINK_BITS: Dictionary = {Vector2i(1, 0): 1, Vector2i(-1, 0): 2, Vector2i(0, 1): 4, Vector2i(0, -1): 8}
## Zone de clic : la tuile et les pieux de toutes les cases (enveloppe tirée
## par make_palisade_v2.py).
const HIT_SPRITE: Array[Vector2] = [Vector2(-64.0, 0.0), Vector2(-38.7, -89.7), Vector2(26.8, -93.6),
	Vector2(36.4, -88.8), Vector2(64.0, 0.0), Vector2(58.8, 22.0), Vector2(9.5, 35.2), Vector2(-56.0, 13.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-69.4, -4.6), Vector2(-34.8, -39.2), Vector2(29.5, -36.9),
	Vector2(63.0, -19.5), Vector2(64.1, 1.4), Vector2(41.0, 19.0), Vector2(9.3, 35.5), Vector2(-47.8, 13.7)]
const FIRE_SPOTS: Array[Vector2] = [Vector2(80.0, 71.0)]

## Ses voisins de palissade, en bits (voir LINK_BITS) : le jeu les règle à la
## pose de l'anneau, avant l'entrée dans la scène.
var links: int = 3
var _textures: Array[Texture2D] = []

func _init() -> void:
	type_id = "palissade"

## Les voisins de palissade de la tuile `tile`, parmi `ring`, en bits.
static func links_of(tile: Vector2i, ring: Dictionary) -> int:
	var bits: int = 0
	for d: Vector2i in LINK_BITS:
		if ring.has(tile + d):
			bits |= int(LINK_BITS[d])
	return bits

func _state_textures() -> Array[Texture2D]:
	if _textures.is_empty():
		var cells: Array[Texture2D] = []
		for sheet: Texture2D in SHEETS:
			var t := AtlasTexture.new()
			t.atlas = sheet
			@warning_ignore("integer_division")
			t.region = Rect2(Vector2((links % 4) * CELL.x, (links / 4) * CELL.y), CELL)
			cells.append(t)
		# en feu : le dessin endommagé, les flammes par-dessus
		_textures = [cells[0], cells[1], cells[1], cells[2]]
	return _textures

## Un pieu tombé laisse passer : la brèche est un passage.
func is_walkable() -> bool:
	return _ruined

func _drawing_tiles() -> int:
	return 1

func _sprite_scale() -> float:
	return 1.0

func _sprite_offset() -> Vector2:
	return CELL / 2.0 - ANCHOR

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 100.0
