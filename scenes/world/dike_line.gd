extends Node2D

class_name DikeLine

## Le tracé de la digue du mode Histoire (chapitre 2, quête 3) : une ligne de
## craie d'un quai à l'autre, que l'on touche pour poser tous les tronçons et
## la porte d'un coup. Il lit l'état de la digue sur la carte : une partie
## reprise retrouve ce qui est posé et ce qui est bâti.
## Le tracé et la porte : resources/histoire.cfg, [digue] ; la digue en rond de
## l'îlot (quête 10) a le sien, sans porte.

const CHALK: Color = Color("fff6dc")
const GATE: Color = Color("f0c65e")
const PULSE: float = 1.6
## On touche le tracé à tant de tuiles près : au doigt, une tuile est étroite.
const REACH: float = 1.1

var game: Node2D = null
var tiles: Array[Vector2i] = []
## Sans porte : hors de la carte.
var gate: Vector2i = Vector2i(-1, -1)
var _time: float = 0.0

## Les tuiles du tracé : la ligne brisée du fichier, coude après coude.
static func path_tiles(section: String = "digue") -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var bends: Array = StoryVillage.cfg().get_value(section, "trace", [])
	for i in bends.size():
		var to := Vector2i(int(bends[i][0]), int(bends[i][1]))
		if i == 0:
			out.append(to)
			continue
		while out[-1] != to:
			out.append(out[-1] + (to - out[-1]).sign())
	return out

## Cette place est sur la plage, entre les deux quais, du côté de la mer.
static func on_the_sand(t: Vector2) -> bool:
	var line: Array[Vector2i] = path_tiles()
	return t.x > line[0].x and t.x < line[-1].x and t.y > line.reduce(func(a: float, l: Vector2i) -> float: return minf(a, l.y), INF) - 0.5

func setup(g: Node2D, section: String = "digue") -> void:
	game = g
	tiles = path_tiles(section)
	var at: Array = StoryVillage.cfg().get_value(section, "porte", [])
	if at.size() == 2:
		gate = Vector2i(int(at[0]), int(at[1]))
	var foot: Vector2i = gate if tiles.has(gate) else tiles[0]
	position = IsoUtils.tile_to_screen(foot.x, foot.y)

func type_of(tile: Vector2i) -> String:
	return "porte_digue" if tile == gate else "digue"

## Bâtie, ou déjà fermée par autre chose qu'une digue.
func _holds(tile: Vector2i) -> bool:
	var d: Dike = game.dike_at(tile)
	if d == null:
		return game._occupied_tiles.has(tile) and not _can_clear(tile)
	return d.holds_water()

## Un arbre ou un rocher : on le retire pour poser le tronçon.
func _can_clear(tile: Vector2i) -> bool:
	return game._building_at(IsoUtils.tile_to_screen(tile.x, tile.y)) == null

func total() -> int:
	return tiles.size()

func built() -> int:
	return tiles.filter(_holds).size()

func is_closed() -> bool:
	return built() == total()

## Il reste des tuiles sans rien dessus.
func is_laid() -> bool:
	return tiles.all(func(t: Vector2i) -> bool: return game.dike_at(t) != null or _holds(t))

## Le chantier le plus proche de ce point, ou null.
func next_site(from: Vector2) -> Dike:
	var best: Dike = null
	for t: Vector2i in tiles:
		var d: Dike = game.dike_at(t)
		if d != null and d.needs_work() and not d.is_ruined() \
				and (best == null or d.position.distance_squared_to(from) < best.position.distance_squared_to(from)):
			best = d
	return best

## Le prix de ce qui n'est pas encore posé.
func cost() -> Dictionary:
	var out: Dictionary = {}
	for t: Vector2i in _bare():
		var one: Dictionary = BuildingCatalog.cost(type_of(t), "pierre")
		for k: String in one:
			out[k] = int(out.get(k, 0)) + int(one[k])
	return out

func _bare() -> Array[Vector2i]:
	return tiles.filter(func(t: Vector2i) -> bool: return game.dike_at(t) == null and not _holds(t))

## Pose toute la ligne ; les bâtisseurs se la partagent.
func lay(builders: Array[Human]) -> void:
	var bare: Array[Vector2i] = _bare()
	var crews: Dictionary = {}
	for i in builders.size():
		@warning_ignore("integer_division")
		var t: Vector2i = bare[mini(bare.size() - 1, i * bare.size() / builders.size())]
		if not crews.has(t):
			crews[t] = [] as Array[Human]
		(crews[t] as Array[Human]).append(builders[i])
	for t: Vector2i in bare:
		game.clear_area(t, Vector2i.ONE)
		game.place_building(type_of(t), t, crews.get(t, [] as Array[Human]), "pierre")
	queue_redraw()

## La quête passée : la digue est là quand même, pour la suivante.
func finish() -> void:
	for t: Vector2i in tiles:
		if _holds(t):
			continue
		var d: Dike = game.dike_at(t)
		if d != null:
			game._remove_dike(d)
		game.clear_area(t, Vector2i.ONE)
		game.restore_building(type_of(t), t, "pierre", true)
	queue_redraw()

func touch_test(world_pos: Vector2) -> bool:
	var at: Vector2 = IsoUtils.screen_to_tile(world_pos)
	return tiles.any(func(t: Vector2i) -> bool: return at.distance_to(Vector2(t)) <= REACH)

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var glow: float = 0.8 + 0.2 * sin(_time / PULSE * TAU)
	for t: Vector2i in tiles:
		if game.dike_at(t) != null:
			continue
		var c: Vector2 = IsoUtils.tile_to_screen(t.x, t.y) - position
		var ring := PackedVector2Array([c + Vector2(0.0, -28.0), c + Vector2(56.0, 0.0), c + Vector2(0.0, 28.0), c + Vector2(-56.0, 0.0)])
		var ink: Color = GATE if t == gate else CHALK
		Pixels.fill(self, ring, Color(ink, 0.35 * glow), 2)
		ring.append(ring[0])
		Pixels.path(self, ring, Color(ink, glow), 4.0, 2)
