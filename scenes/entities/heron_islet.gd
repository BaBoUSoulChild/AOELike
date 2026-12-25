extends Node

class_name HeronIslet

## L'îlot aux pierres vu de près (mode Histoire, quête 6) : les quatre tentes de
## Kevin, ses pierres taillées et numérotées, la maquette sur sa table, et six
## lances qui se sauvent dès que l'armée approche. Les tentes sont de vrais
## bâtiments ; le reste est du décor. Une fois pris, le camp reste en ruine.
## Les places : resources/ilot.cfg, [camp].

const RUN: float = 3.4
const SAIL: float = 2.6
const LOOK_EVERY: float = 0.4

var game: Node2D = null
var tents: Array[Building] = []
var guards: Array[Extra] = []
var boat: Node2D = null
var smoke: SmokeColumn = null
var fleeing: bool = false
var _away: float = 0.0
var _look: float = 0.0
var _hull: Sprite2D = null

static func value(key: String, fallback: Variant = []) -> Variant:
	return StoryWorld.place_cfg().get_value("camp", key, fallback)

static func spot(key: String) -> Vector2:
	return HeronCamp.place(value(key))

func setup(g: Node2D, taken: bool) -> void:
	game = g
	for t: Array in value("tentes"):
		var top := Vector2i(int(t[0]), int(t[1]))
		game.clear_area(top, Vector2i.ONE * 2)
		if taken:
			_decor(HeronTent.TEXTURES[3], HeronTent.ANCHOR, game.footprint_center(top, 2))
		else:
			tents.append(game.add_camp_building("tente_heron", top, Unit.Faction.ENEMY))
	var piles: Array = value("blocs")
	for i in piles.size():
		_stand(Art.texture("resources", "carved_blocks_%d" % (i % 3)), Vector2(105, 110), HeronCamp.place(piles[i]), 1)
	_stand(preload("res://assets/story/herons/dike_model.png"), Vector2(75, 86), spot("maquette"), 0)
	for t: Array in value("navires"):
		_decor(load("res://assets/civilizations/bretons/boats/transport/transport_monte_ne.png"), Vector2.INF, HeronCamp.place(t))
	if taken:
		return
	for t: Array in value("gardes"):
		var e := Extra.new("lancier")
		e.position = HeronCamp.place(t)
		game._units_container.add_child(e)
		e.face_along(IsoUtils.tile_to_screen(0.0, 1.0))
		guards.append(e)
	boat = Node2D.new()
	boat.position = spot("barque")
	_hull = Sprite2D.new()
	_hull.texture = HeronLanding._ship_art("vide0", "e")
	_hull.offset = RaidBoat.SPRITE_OFFSET
	boat.add_child(_hull)
	game._units_container.add_child(boat)

func _decor(art: Texture2D, anchor: Vector2, at: Vector2) -> Node2D:
	var n := Node2D.new()
	n.position = at
	var s := Sprite2D.new()
	s.texture = art
	s.offset = RaidBoat.SPRITE_OFFSET if anchor == Vector2.INF else art.get_size() * 0.5 - anchor
	n.add_child(s)
	game._units_container.add_child(n)
	return n

## Un décor posé au sol, que l'on contourne.
func _stand(art: Texture2D, anchor: Vector2, at: Vector2, reach: int) -> void:
	var n: Node2D = _decor(art, anchor, at)
	var middle: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(at))
	game.clear_area(middle - Vector2i.ONE * reach, Vector2i.ONE * (2 * reach + 1))
	var tiles: Array[Vector2i] = [middle]
	if reach > 0:
		tiles.append(middle + Vector2i(-1, 0))
	game._block(n, tiles)

func left() -> int:
	return tents.filter(func(b: Building) -> bool: return is_instance_valid(b) and not b.is_ruined()).size()

## La tente encore debout la plus proche de là.
func next_tent(from: Vector2) -> Building:
	var best: Building = null
	for b: Building in tents:
		if is_instance_valid(b) and not b.is_ruined() \
				and (best == null or from.distance_squared_to(b.position) < from.distance_squared_to(best.position)):
			best = b
	return best

## La fumée, à l'horizon, du côté de la ville.
func raise_smoke() -> void:
	if smoke == null:
		smoke = SmokeColumn.new(Color(0.32, 0.26, 0.34), 460.0)
		smoke.position = spot("ville")
		game._units_container.add_child(smoke)

func flee() -> void:
	if fleeing:
		return
	fleeing = true
	var pace: float = RUN * IsoUtils.TILE_WIDTH * 0.5
	for e: Extra in guards:
		var way: PackedVector2Array = game.path_grid.find_path(e.position, spot("quai"))
		way.append(spot("quai"))
		way.append(boat.position)
		e.walk(way, pace)

func is_empty() -> bool:
	return guards.all(func(e: Variant) -> bool: return not is_instance_valid(e))

func _process(delta: float) -> void:
	if boat == null:
		return
	if not fleeing:
		_look -= delta
		if _look <= 0.0:
			_look = LOOK_EVERY
			var near: float = float(value("peur", 8.0))
			for h: Human in game._villagers:
				if guards.any(func(e: Extra) -> bool: return Boar.tile_distance(e.position, h.position) < near):
					flee()
					break
		return
	for e: Variant in guards:
		if is_instance_valid(e) and (e as Extra).is_there():
			(e as Extra).vanish()
	if is_empty():
		_away += delta
		_hull.texture = HeronLanding._ship_art("monte%d" % (floori(_away * 3.0) % 4), "e")
		boat.position += IsoUtils.tile_to_screen(1.0, -1.0) * SAIL * delta
		boat.modulate.a = clampf(6.0 - _away, 0.0, 1.0)
		if _away > 6.0:
			boat.queue_free()
			boat = null
