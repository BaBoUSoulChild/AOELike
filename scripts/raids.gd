extends Node

class_name Raids

## Le mode Survie (#79) : il fait venir les vagues de pillards au bon moment
## (calendrier de Waves), les annonce, les lance sur la Maison commune et
## compte celles qui sont repoussées. Quand la dernière vague est tombée,
## la partie est gagnée (signal all_repelled).

signal warned(index: int, side: String)
signal started(index: int, side: String)
signal repelled(index: int)
signal all_repelled

## Les pillards apparaissent à quelques tuiles de la pointe de la carte.
const EDGE_INSET: int = 3
## Écart entre deux pillards d'une même vague, en tuiles.
const SPACING: int = 1

var game: Node2D = null
var waves: Waves = null
## Secondes de jeu écoulées depuis le début de la partie (la vitesse de jeu
## les accélère, comme tout le reste, #57).
var elapsed: float = 0.0
## La prochaine vague à arriver (0 = la première).
var next: int = 0
var _warned: int = -1
## Le côté de chaque vague, tiré à l'avance avec la carte.
var sides: Array[String] = []
## La plage de chaque vague venue par la mer (#230), choisie à son annonce.
var landings: Dictionary = {}
var _sea_rng := RandomNumberGenerator.new()
## Les pillards encore debout, par vague.
var _alive: Dictionary = {}
var repelled_count: int = 0
var finished: bool = false

func setup(g: Node2D, w: Waves, rng: RandomNumberGenerator) -> void:
	game = g
	waves = w
	sides.clear()
	for i in w.count():
		sides.append(Waves.SIDES[rng.randi() % Waves.SIDES.size()])
	_sea_rng.seed = hash(str(rng.seed) + ":mer")

func _process(delta: float) -> void:
	if finished or waves == null:
		return
	elapsed += delta
	tick()

## Annonce et lance les vagues dont l'heure est venue.
func tick() -> void:
	while _warned + 1 < waves.count() and elapsed >= waves.time_of(_warned + 1) - Waves.warning():
		_warned += 1
		if waves.by_sea.has(_warned):
			var at: Vector2 = SeaRaid.find_landing(game, _sea_rng)
			if at != Vector2.INF:
				landings[_warned] = at
		warned.emit(_warned, sides[_warned])
	while next < waves.count() and elapsed >= waves.time_of(next):
		_start(next)
		next += 1

## Avance le temps jusqu'à l'arrivée de la prochaine vague (touche de mise
## au point et tests).
## Un premier appui mène à l'annonce, le suivant à l'arrivée.
func skip_to_next() -> void:
	if next >= waves.count():
		return
	if _warned < next:
		elapsed = maxf(elapsed, waves.time_of(next) - Waves.warning())
	else:
		elapsed = maxf(elapsed, waves.time_of(next))
	tick()

## Secondes avant la prochaine vague, ou -1 s'il n'en reste plus à venir.
func time_to_next() -> float:
	return waves.time_of(next) - elapsed if next < waves.count() else -1.0

## Les pillards encore debout, toutes vagues confondues.
func foes_left() -> int:
	var n: int = 0
	for i: int in _alive:
		n += (_alive[i] as Array).size()
	return n

func is_wave_alive(i: int) -> bool:
	return _alive.has(i)

## La plage où débarque la vague i, ou INF si elle vient par la terre.
func landing_of(i: int) -> Vector2:
	return landings.get(i, Vector2.INF)

## Le point d'apparition d'un côté : près de sa pointe, sur une case libre.
func spawn_tile(side: String) -> Vector2i:
	var w: int = game.MAP_W
	var h: int = game.MAP_H
	var tile: Vector2i
	match side:
		"nord":
			tile = Vector2i(EDGE_INSET, EDGE_INSET)
		"est":
			tile = Vector2i(w - 1 - EDGE_INSET, EDGE_INSET)
		"sud":
			tile = Vector2i(w - 1 - EDGE_INSET, h - 1 - EDGE_INSET)
		_:
			tile = Vector2i(EDGE_INSET, h - 1 - EDGE_INSET)
	# une pointe dans la mer (#73) : ils arrivent par la côte
	if game.is_water_tile(tile):
		var p: Vector2 = game.land_point(game._tile_to_screen(tile.x, tile.y), game._tile_to_screen(game.TC_TILE.x, game.TC_TILE.y))
		tile = IsoUtils.round_tile(IsoUtils.screen_to_tile(p))
	return tile

func _start(i: int) -> void:
	if landing_of(i) != Vector2.INF:
		_start_by_sea(i)
		return
	var side: String = sides[i]
	var base: Vector2i = spawn_tile(side)
	var toward: Vector2i = Vector2i(signi(game.TC_TILE.x - base.x), signi(game.TC_TILE.y - base.y))
	var group: Array = []
	var k: int = 0
	var tc: Node2D = game._town_center
	# les plus rapides devant, les archers derrière
	for class_id: String in ["chevalier", "soldat", "pillard", "archer"]:
		for n in int(waves.composition(i).get(class_id, 0)):
			# en rangs serrés, de la pointe vers le village
			@warning_ignore("integer_division")
			var t: Vector2i = base + Vector2i(k % 3, k / 3) * SPACING * toward
			t = t.clamp(Vector2i.ZERO, Vector2i(game.MAP_W - 1, game.MAP_H - 1))
			var pos: Vector2 = game._tile_to_screen(t.x, t.y)
			var grid: PathGrid = game.path_grid
			if grid != null:
				var c: Vector2i = grid.nearest_free(PathGrid.cell_of(pos))
				if grid.in_bounds(c):
					pos = PathGrid.cell_center(c)
			var u: Human = game.spawn_foe(class_id, pos)
			u.died.connect(_on_foe_died.bind(i, u))
			if tc != null:
				u.raid(tc.position)
			group.append(u)
			k += 1
	_alive[i] = group
	started.emit(i, side)
	if group.is_empty():
		_on_wave_down(i)

## Par la mer (#230) : les barques partent du large vers la plage.
func _start_by_sea(i: int) -> void:
	var landing: Vector2 = landing_of(i)
	var group: Array = SeaRaid.launch(game, waves.composition(i), SeaRaid.find_offing(game, landing, _sea_rng), landing)
	for u: Human in group:
		u.died.connect(_on_foe_died.bind(i, u))
	_alive[i] = group
	started.emit(i, sides[i])
	if group.is_empty():
		_on_wave_down(i)

func _on_foe_died(_unit: Unit, i: int, u: Human) -> void:
	if not _alive.has(i):
		return
	(_alive[i] as Array).erase(u)
	if (_alive[i] as Array).is_empty():
		_on_wave_down(i)

func _on_wave_down(i: int) -> void:
	_alive.erase(i)
	repelled_count += 1
	repelled.emit(i)
	if next >= waves.count() and _alive.is_empty() and not finished:
		finished = true
		all_repelled.emit()
