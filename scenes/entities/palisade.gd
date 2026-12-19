extends Building

class_name Palisade

## La palissade du camp ennemi (#80) : un pieu par tuile, posé en anneau
## autour du camp. Chaque pieu se dessine vers ses voisins de palissade
## (links), pour former un mur continu ; une porte est un trou dans
## l'anneau. Elle se frappe et tombe comme n'importe quel bâtiment ; on la
## contourne (elle bouche ses cases de la recherche de chemin).
## Fiche : [palissade] dans resources/batiments.cfg.

## Planches de 4 × 4 cases tirées par tools/pixel-art/make_enemy_camp.py :
## une case de 160 × 160 par combinaison de voisins (bit 1 : x + 1,
## 2 : x − 1, 4 : y + 1, 8 : y − 1), centre de la tuile en (80, 116).
const SHEETS: Array[Texture2D] = [
	preload("res://assets/shared/buildings/palisade.png"),
	preload("res://assets/shared/buildings/palisade_damaged.png"),
	preload("res://assets/shared/buildings/palisade_ruin.png"),
]
const CELL: Vector2 = Vector2(160, 160)
const ANCHOR: Vector2 = Vector2(80, 116)
const LINK_BITS: Dictionary = {Vector2i(1, 0): 1, Vector2i(-1, 0): 2, Vector2i(0, 1): 4, Vector2i(0, -1): 8}
## Zone de clic : la tuile et la hauteur des pieux.
const HIT_SPRITE: Array[Vector2] = [Vector2(-64.0, 0.0), Vector2(-64.0, -70.0), Vector2(0.0, -110.0),
	Vector2(64.0, -70.0), Vector2(64.0, 0.0), Vector2(0.0, 32.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-64.0, 0.0), Vector2(0.0, -32.0), Vector2(64.0, 0.0), Vector2(0.0, 32.0)]
const FIRE_SPOTS: Array[Vector2] = [Vector2(80.0, 70.0)]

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
	return 90.0
