extends Building

class_name Wall

## Un mur, un tronçon par tuile (#193) : la base commune de la digue de pierre
## (Dike), de la palissade de pieux (Palisade) et de leurs portes. Personne ne
## le franchit : on le contourne, dès le chantier ; en ruine, il laisse passer
## tout le monde. Chaque tronçon se dessine vers ses voisins de la même
## famille, pour former une ligne continue.
##
## Une porte (`gate`) est un tronçon où les habitants du village passent ; elle
## reste fermée aux animaux et aux ennemis (PathGrid.add_gate), et s'ouvre
## quand un habitant approche (dessin seulement). En chantier, c'est un mur.

## Les planches ont 4 × 4 cases, une par combinaison de voisins (bit 1 :
## x + 1, 2 : x − 1, 4 : y + 1, 8 : y − 1), centre de la tuile en ANCHOR,
## échelle 1. Celle d'une porte a 2 × 4 cases : colonnes, la ligne du mur
## (selon x, selon y) ; rangées, fermée, ouverte, fermée abîmée, ouverte abîmée.
const CELL: Vector2 = Vector2(160, 160)
const ANCHOR: Vector2 = Vector2(80, 116)
const LINK_BITS: Dictionary = {Vector2i(1, 0): 1, Vector2i(-1, 0): 2, Vector2i(0, 1): 4, Vector2i(0, -1): 8}
## Une porte s'ouvre pour un habitant à moins de 3,6 m, regardé cinq fois par seconde.
const OPEN_TILES: float = 1.2
const LOOK_INTERVAL: float = 0.2

## Ses voisins de mur, en bits (voir LINK_BITS) : le jeu les règle à la pose
## et quand un voisin apparaît ou disparaît.
var links: int = 0
## Vrai pour une porte.
var gate: bool = false
var is_open: bool = false
var _textures: Array[Texture2D] = []
var _look_left: float = 0.0

## Les planches du mur : intact, endommagé, en ruine.
func _wall_sheets() -> Array[Texture2D]:
	return []

## La planche de la porte.
func _gate_sheet() -> Texture2D:
	return null

## Les voisins de mur de la tuile `tile`, parmi `walls` (tuile -> vrai).
static func links_of(tile: Vector2i, walls: Dictionary) -> int:
	var bits: int = 0
	for d: Vector2i in LINK_BITS:
		if walls.has(tile + d):
			bits |= int(LINK_BITS[d])
	return bits

## Vrai s'ils forment une même ligne : digue avec digue, palissade avec palissade.
func joins(other: Wall) -> bool:
	return other != null and (self is Dike) == (other is Dike)

## Change ses voisins : le dessin suit.
func set_links(bits: int) -> void:
	if bits == links:
		return
	links = bits
	_textures.clear()
	if is_inside_tree() and _sprite != null:
		_refresh_look()

## Vrai si le mur suit l'axe y des tuiles (des voisins en y, aucun en x).
func along_y() -> bool:
	return (links & 3) == 0 and (links & 12) != 0

func _state_textures() -> Array[Texture2D]:
	if _textures.is_empty():
		var sheets: Array[Texture2D] = _wall_sheets()
		@warning_ignore("integer_division")
		var row: int = links / 4
		var ruin: Texture2D = _cell(sheets[2], links % 4, row)
		if gate:
			var col: int = 1 if along_y() else 0
			var opened: int = 1 if is_open else 0
			var damaged: Texture2D = _cell(_gate_sheet(), col, opened + 2)
			_textures = [_cell(_gate_sheet(), col, opened), damaged, damaged, ruin]
		else:
			var worn: Texture2D = _cell(sheets[1], links % 4, row)
			# en feu : le dessin endommagé (les flammes par-dessus)
			_textures = [_cell(sheets[0], links % 4, row), worn, worn, ruin]
	return _textures

## Une case d'une planche.
static func _cell(sheet: Texture2D, col: int, row: int) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = sheet
	t.region = Rect2(Vector2(col, row) * CELL, CELL)
	return t

## Un mur : on le contourne. En ruine, la brèche est un passage ; une porte
## bâtie aussi, pour le village.
func is_walkable() -> bool:
	return _ruined or (gate and built)

func _process(delta: float) -> void:
	super._process(delta)
	if not gate or not built or _ruined:
		return
	_look_left -= delta
	if _look_left > 0.0:
		return
	_look_left = LOOK_INTERVAL
	set_open(_someone_near())

func set_open(on: bool) -> void:
	if on == is_open:
		return
	is_open = on
	_textures.clear()
	_refresh_look()

func _someone_near() -> bool:
	if Unit.crowd == null:
		return false
	for node: Variant in Unit.crowd.near(position, OPEN_TILES):
		var u := node as Unit if is_instance_valid(node) else null
		if u != null and u.faction == Unit.Faction.PLAYER and u.visible and not u.is_dead() \
				and IsoUtils.screen_to_tile(u.position - position).length() <= OPEN_TILES:
			return true
	return false

func _drawing_tiles() -> int:
	return 1

func _sprite_scale() -> float:
	return 1.0

func _sprite_offset() -> Vector2:
	return CELL / 2.0 - ANCHOR
