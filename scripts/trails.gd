extends Node

class_name Trails

## Les sentiers (#97) : l'herbe s'use là où les personnages passent souvent.
## Chaque tuile compte les passages (un personnage qui y entre, humain ou
## animal) ; à 10 passages l'herbe est foulée, à 33 c'est un sentier, à 83
## de la terre battue (décision du PO du 15/12, question 45). Une tuile où
## personne n'est passé de tout le mois repousse d'un état. Sur un sentier
## et sur la terre battue, on marche 10 % plus vite.
##
## Les états sont rangés dans une petite image (une tuile = un pixel), que le
## shader du sol lit pour dessiner l'usure avec des bords irréguliers et sans
## couture (scenes/world/ground.gdshader). L'image n'est mise à jour que
## quand une tuile change d'état.

enum State { GRASS, TRODDEN, PATH, DIRT }
const STATE_NAMES: Array[String] = ["herbe", "herbe foulée", "sentier", "terre battue"]
## Passages pour atteindre chaque état (foulée, sentier, terre battue).
const THRESHOLDS: Array[int] = [10, 33, 83]
## Vitesse de marche sur un sentier ou de la terre battue.
const PATH_SPEED: float = 1.1

## Les sentiers de la partie en cours (un seul à la fois).
static var current: Trails = null
## Tous les combien de secondes de jeu on regarde où sont les personnages.
const SCAN: float = 0.2

## Une tuile a changé d'état (plus usée ou repoussée).
signal changed(tile: Vector2i, state: int)

var width: int = 0
var height: int = 0
var passes := PackedInt32Array()
var states := PackedByteArray()
var texture: ImageTexture = null
var _image: Image = null
var _visited := PackedByteArray()
var _last: Dictionary = {}
var _scan: float = 0.0

func setup(map_w: int, map_h: int) -> void:
	if is_inside_tree():
		current = self
	width = map_w
	height = map_h
	passes.resize(width * height)
	passes.fill(0)
	states.resize(width * height)
	states.fill(0)
	_visited.resize(width * height)
	_visited.fill(0)
	_image = Image.create(width, height, false, Image.FORMAT_L8)
	_image.fill(Color.BLACK)
	texture = ImageTexture.create_from_image(_image)

## L'état qu'atteint une tuile après tant de passages.
static func state_for(count: int) -> int:
	var s: int = 0
	for t: int in THRESHOLDS:
		if count >= t:
			s += 1
	return s

func _index(tile: Vector2i) -> int:
	return tile.y * width + tile.x

func in_bounds(tile: Vector2i) -> bool:
	return tile.x >= 0 and tile.y >= 0 and tile.x < width and tile.y < height

func state_at(tile: Vector2i) -> int:
	return states[_index(tile)] if in_bounds(tile) else State.GRASS

func passes_at(tile: Vector2i) -> int:
	return passes[_index(tile)] if in_bounds(tile) else 0

func _exit_tree() -> void:
	if current == self:
		current = null

## La vitesse de marche à cet endroit : ×1,1 sur un sentier ou de la terre
## battue, ×1 ailleurs (ou sans partie en cours).
static func speed_at(pos: Vector2) -> float:
	var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(pos))
	# le sol détrempé par un tsunami (#76) ralentit
	var f: float = float(soggy.get(tile, 1.0)) if not soggy.is_empty() else 1.0
	if current == null:
		return f
	return f * (PATH_SPEED if current.state_at(tile) >= State.PATH else 1.0)

## Le sol détrempé par un tsunami (#76) : tuile -> vitesse de marche (0,6).
## Le tsunami le pose quand l'eau se retire et l'efface quand la boue a séché.
static var soggy: Dictionary = {}

## Vrai si au moins une tuile est usée.
func any_wear() -> bool:
	for s: int in states:
		if s > 0:
			return true
	return false

func _process(delta: float) -> void:
	_scan -= delta
	if _scan > 0.0:
		return
	_scan = SCAN
	scan(get_tree().get_nodes_in_group(Unit.UNIT_GROUP))

## Regarde où sont les personnages : chacun qui est entré dans une autre
## tuile depuis la dernière fois y compte un passage.
func scan(units: Array) -> void:
	var seen: Dictionary = {}
	for node: Node in units:
		var u := node as Unit
		if u == null or u.is_dead() or u is Boat:
			continue
		var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(u.position))
		var id: int = u.get_instance_id()
		seen[id] = tile
		if _last.has(id) and _last[id] != tile:
			step(tile)
	_last = seen

## Un passage sur la tuile.
func step(tile: Vector2i) -> void:
	if not in_bounds(tile):
		return
	var i: int = _index(tile)
	passes[i] += 1
	_visited[i] = 1
	var s: int = state_for(passes[i])
	if s != states[i]:
		_set_state(tile, s)
		texture.update(_image)

func _set_state(tile: Vector2i, s: int) -> void:
	states[_index(tile)] = s
	var v: float = float(s) / 3.0
	_image.set_pixel(tile.x, tile.y, Color(v, v, v))
	changed.emit(tile, s)

## Nouveau mois : chaque tuile usée où personne n'est passé repousse d'un
## état ; son compte revient au seuil de l'état atteint.
func regrow() -> void:
	var any: bool = false
	for i in states.size():
		if states[i] > 0 and _visited[i] == 0:
			var s: int = states[i] - 1
			passes[i] = 0 if s == 0 else THRESHOLDS[s - 1]
			_set_state(Vector2i(i % width, i / width), s)
			any = true
	_visited.fill(0)
	if any:
		texture.update(_image)
