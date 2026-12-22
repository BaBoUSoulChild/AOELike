extends Building

class_name Dike

## La digue (#76, décision du PO du 13/12) : un muret de pierre, un par
## tuile, que l'on bâtit le long de la côte contre le tsunami. Elle arrête la
## vague tant qu'elle tient ; la vague la frappe (selon sa force et
## l'entretien) et, si elle cède, l'eau passe par la brèche, affaiblie.
## Personne ne la franchit (décision du PO, 22/12) : on la contourne, dès le
## chantier. En ruine, elle laisse passer.
## Chaque tuile se dessine vers ses voisines de digue, comme la palissade.
## Fiche : [digue] dans resources/batiments.cfg.

## Planches de 4 × 4 cases tirées par tools/pixel-art/make_dike.py : une case
## de 160 × 160 par combinaison de voisins (bit 1 : x + 1, 2 : x − 1, 4 :
## y + 1, 8 : y − 1), centre de la tuile en (80, 116), échelle 1.
const SHEETS: Array[Texture2D] = [
	preload("res://assets/shared/buildings/dike.png"),
	preload("res://assets/shared/buildings/dike_damaged.png"),
	preload("res://assets/shared/buildings/dike_ruin.png"),
]
const CELL: Vector2 = Vector2(160, 160)
const ANCHOR: Vector2 = Vector2(80, 116)
const LINK_BITS: Dictionary = {Vector2i(1, 0): 1, Vector2i(-1, 0): 2, Vector2i(0, 1): 4, Vector2i(0, -1): 8}
const HIT_SPRITE: Array[Vector2] = [Vector2(-64.0, 0.0), Vector2(-48.0, -44.0), Vector2(-16.0, -60.0),
	Vector2(17.0, -60.0), Vector2(49.0, -44.0), Vector2(64.0, 0.0), Vector2(29.7, 22.9), Vector2(-6.1, 33.9)]
const HIT_RUIN: Array[Vector2] = [Vector2(-64.0, 0.0), Vector2(-29.0, -18.0), Vector2(0.0, -32.0),
	Vector2(34.0, -17.0), Vector2(64.0, 0.0), Vector2(36.0, 17.0), Vector2(0.0, 32.0), Vector2(-33.8, 17.7)]
## Pas de flammes : une digue de pierre ne brûle pas.
const FIRE_SPOTS: Array[Vector2] = []

## Ses voisines de digue, en bits (voir LINK_BITS) : le jeu les règle à la
## pose et quand une voisine apparaît ou disparaît.
var links: int = 0
var _textures: Array[Texture2D] = []

func _init() -> void:
	type_id = "digue"

## Les voisines de digue de la tuile `tile`, parmi `dikes` (tuile -> vrai).
static func links_of(tile: Vector2i, dikes: Dictionary) -> int:
	var bits: int = 0
	for d: Vector2i in LINK_BITS:
		if dikes.has(tile + d):
			bits |= int(LINK_BITS[d])
	return bits

## Change ses voisines : le dessin suit.
func set_links(bits: int) -> void:
	if bits == links:
		return
	links = bits
	_textures.clear()
	if is_inside_tree() and _sprite != null:
		_refresh_look()

func _state_textures() -> Array[Texture2D]:
	if _textures.is_empty():
		var cells: Array[Texture2D] = []
		for sheet: Texture2D in SHEETS:
			cells.append(_cell(sheet, links % 4, links >> 2))
		# en feu : le dessin endommagé
		_textures = [cells[0], cells[1], cells[1], cells[2]]
	return _textures

## Une case d'une planche.
static func _cell(sheet: Texture2D, col: int, row: int) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = sheet
	t.region = Rect2(Vector2(col, row) * CELL, CELL)
	return t

## Un mur : on la contourne. En ruine, la brèche est un passage.
func is_walkable() -> bool:
	return _ruined

## Vrai si elle arrête encore l'eau : bâtie et debout.
func holds_water() -> bool:
	return built and not _ruined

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
	return 70.0
