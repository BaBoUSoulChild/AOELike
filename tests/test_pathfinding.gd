extends "res://tests/base_test.gd"

## Recherche de chemin (#131) : une grille de cases de 1,5 m (AStarGrid2D) ;
## arbres, rochers et bâtiments bouchent leurs cases ; chemins lissés et
## gardés en cache ; un chemin partagé par un groupe ; les animaux sur la
## même grille ; un endroit fermé est refusé.

var grid: PathGrid
var tc: TownCenter

func wants_small_game() -> bool:
	return true

func run() -> void:
	game._narrator_box.close()
	grid = game.path_grid
	tc = game._town_center
	_check_grid()
	_check_lines()
	await _check_obstacles()
	await _check_wall()
	await _check_group()
	await _check_animals()
	await _check_closed()

## La carte, en cases de 1,5 m.
func _check_grid() -> void:
	check(grid != null and PathGrid.current == grid and grid.size == Vector2i(game.MAP_W, game.MAP_H) * 2,
		"une grille de cases de 1,5 m : deux par côté de tuile (%s)" % grid.size)
	var p: Vector2 = IsoUtils.tile_to_screen(10.0, 7.0)
	var c: Vector2i = PathGrid.cell_of(p)
	check(c == Vector2i(21, 15) and PathGrid.cell_center(Vector2i(20, 14)).is_equal_approx(IsoUtils.tile_to_screen(9.75, 6.75)),
		"un point de l'écran tombe dans la bonne case, et réciproquement")
	var tc_cells: int = 0
	for t: Vector2i in tc.tiles:
		for k: Vector2i in PathGrid.tile_cells(t):
			if grid.is_solid(k):
				tc_cells += 1
	check(tc_cells == tc.tiles.size() * 4, "la Maison commune bouche toute son emprise (%d cases)" % tc_cells)

## La ligne de vue ne regarde chaque case qu'en y entrant (22/12) : même réponse
## que si on l'examinait à chaque pas.
func _check_lines() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var wrong: int = 0
	var clear: int = 0
	for i in 4000:
		var a := Vector2(rng.randf_range(-3.0, grid.size.x + 3.0), rng.randf_range(-3.0, grid.size.y + 3.0))
		var b: Vector2 = a + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.0, 30.0)
		if i % 3 == 0:
			a = a.floor() + Vector2(0.5, 0.5)
			b = b.floor() + Vector2(0.5, 0.5)
		var leaving: bool = i % 4 == 0
		var seen: bool = grid.line_clear(a, b, leaving)
		clear += 1 if seen else 0
		wrong += 1 if seen != _slow_line_clear(a, b, leaving) else 0
	check(wrong == 0 and clear > 500 and clear < 3500, "la ligne de vue rapide répond comme la complète (%d libres sur 4000)" % clear)

func _slow_line_clear(a: Vector2, b: Vector2, leaving: bool) -> bool:
	var d: Vector2 = b - a
	if d.length() < 0.001:
		return leaving or not grid.is_solid(Vector2i(a.floor()))
	var side: Vector2 = Vector2(-d.y, d.x) / d.length() * PathGrid.CLEARANCE
	var steps: int = ceili(d.length() / 0.25)
	var outside: bool = not leaving
	for k in steps + 1:
		var p: Vector2 = a + d * (float(k) / steps)
		var hit: bool = [p, p + side, p - side].any(func(q: Vector2) -> bool: return grid.is_solid(Vector2i(q.floor())))
		if hit and outside:
			return false
		outside = outside or not hit
	return true

func _check_obstacles() -> void:
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, tc.position)
	var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(tree.position))
	check(PathGrid.tile_cells(tile).all(func(k: Vector2i) -> bool: return grid.is_solid(k)),
		"un arbre bouche sa tuile")
	tree.collect(tree.quantity)
	check(PathGrid.tile_cells(tile).all(func(k: Vector2i) -> bool: return not grid.is_solid(k)),
		"abattu, sa souche se traverse")
	var site_tile: Vector2i = free_site("maison", game.TC_TILE + Vector2i(8, 0))
	var site: Building = game.place_building("maison", site_tile)
	var before: int = grid.blocked_version
	var site_pos: Vector2 = site.position
	check(site != null and grid.is_blocked_at(site_pos), "un chantier posé bouche son emprise")
	game.cancel_site(site)
	await frames(2)
	check(not grid.is_blocked_at(site_pos) and grid.blocked_version == before,
		"annulé, il la libère (et les chemins gardés restent bons)")
	var farm_tile: Vector2i = free_site("ferme", game.TC_TILE + Vector2i(10, 4))
	var farm: Building = game.place_building("ferme", farm_tile)
	check(farm != null and not grid.is_blocked_at(farm.position), "une ferme se traverse : elle ne bouche rien")
	game.cancel_site(farm)

## Un mur d'arbres entre lui et sa destination : il en fait le tour.
func _check_wall() -> void:
	var v: Human = game._villagers[0]
	park_others([v])
	var base: Vector2i = game.TC_TILE + Vector2i(9, -4)
	_clear_area(base + Vector2i(-4, -6), base + Vector2i(6, 6))
	# un mur de 9 tuiles de long entre (base.x + 2) et la cible
	var wall: Array[ResourceNode] = []
	for dy in range(-4, 5):
		wall.append(game._add_resource(ResourceNode.Type.WOOD, base + Vector2i(2, dy)))
	var start: Vector2 = game._tile_to_screen(base.x, base.y)
	var goal: Vector2 = game._tile_to_screen(base.x + 4, base.y)
	v.position = start
	v.move_to(start)
	await frames(2)
	var path: PackedVector2Array = grid.find_path(start, goal)
	check(path.size() >= 2 and path[path.size() - 1] == goal, "un mur d'arbres : le chemin a des virages (%d points)" % path.size())
	var straight: float = Echelle.ground_distance(start, goal)
	var around: float = PathGrid.length_metres(start, path)
	check(around > straight * 1.5, "il fait le tour du mur : %.0f m au lieu de %.0f m" % [around, straight])
	var computed: int = grid.computed
	grid.find_path(start, goal)
	check(grid.computed == computed and grid.cached > 0, "la même demande est servie par le cache")
	Engine.time_scale = 4.0
	v.order_move(goal)
	var touched: Array[bool] = [false]
	var arrived: bool = await wait_until(func() -> bool:
		if grid.is_blocked_at(v.position):
			touched[0] = true
		return not v._moving, 60.0)
	Engine.time_scale = 1.0
	check(arrived and v.position.distance_to(goal) < 2.0 and not touched[0],
		"il arrive sans jamais marcher sur un arbre")
	# un arbre du mur abattu : un passage s'ouvre, le chemin raccourcit
	wall[4].collect(wall[4].quantity)
	var shortcut: PackedVector2Array = grid.find_path(goal, start)
	check(PathGrid.length_metres(goal, shortcut) < around * 0.8, "un arbre abattu ouvre un passage : le chemin raccourcit")
	for n: ResourceNode in wall:
		if not n.is_depleted():
			n.collect(n.quantity)

## Un groupe suit un seul chemin et arrive en formation.
func _check_group() -> void:
	var group: Array[Human] = []
	for v: Human in game._villagers.slice(0, 3):
		group.append(v)
	var base: Vector2i = game.TC_TILE + Vector2i(9, -4)
	var wall: Array[ResourceNode] = []
	for dy in range(-4, 5):
		wall.append(game._add_resource(ResourceNode.Type.WOOD, base + Vector2i(2, dy)))
	for i in group.size():
		group[i].position = game._tile_to_screen(base.x - 1, base.y + i - 1)
		group[i].move_to(group[i].position)
	await frames(2)
	var target: Vector2 = game._tile_to_screen(base.x + 4, base.y)
	check(game._handle_move(target, group), "ordre de groupe derrière le mur")
	var firsts: Array[Vector2] = []
	for v: Human in group:
		var p: PackedVector2Array = v.current_path()
		if p.size() >= 2:
			firsts.append(p[p.size() - 2])
	check(firsts.size() == 3 and firsts.all(func(p: Vector2) -> bool: return p.is_equal_approx(firsts[0])),
		"un seul chemin pour le groupe : les mêmes virages pour les trois")
	check(game.last_move_detour, "un grand détour : ils le disent (bulle « faire le tour »)")
	Engine.time_scale = 4.0
	var all_there: bool = await wait_until(func() -> bool:
		return group.all(func(v: Human) -> bool: return not v._moving), 60.0)
	Engine.time_scale = 1.0
	var apart: bool = true
	for a in group.size():
		for b in range(a + 1, group.size()):
			if group[a].position.distance_to(group[b].position) < 20.0:
				apart = false
	check(all_there and apart and group.all(func(v: Human) -> bool: return Echelle.ground_distance(v.position, target) < 6.0),
		"à l'arrivée, chacun prend sa place dans la formation")
	for n: ResourceNode in wall:
		n.collect(n.quantity)

## Les animaux suivent la même grille : un cerf qui fuit contourne les arbres.
func _check_animals() -> void:
	var deer: SmallGame = null
	for a: SmallGame in game.get_small_game():
		if a is Deer:
			deer = a
	if deer == null:
		check(false, "un cerf sur la carte")
		return
	var base: Vector2i = game.TC_TILE + Vector2i(14, 2)
	_clear_area(base + Vector2i(-5, -5), base + Vector2i(5, 5))
	var wall: Array[ResourceNode] = []
	for dx in range(-3, 4):
		wall.append(game._add_resource(ResourceNode.Type.WOOD, base + Vector2i(dx, 2)))
	deer.position = game._tile_to_screen(base.x, base.y)
	deer.stop()
	await frames(2)
	var hunter: Human = game._villagers[0]
	hunter.position = game._tile_to_screen(base.x, base.y - 2)
	hunter.move_to(hunter.position)
	deer.react_to_threat(hunter)
	var touched: Array[bool] = [false]
	await wait_until(func() -> bool:
		if grid.is_blocked_at(deer.position):
			touched[0] = true
		return not deer._moving, 10.0)
	check(not touched[0] and Echelle.ground_distance(deer.position, hunter.position) > 6.0,
		"un cerf qui fuit contourne les arbres : il ne passe pas à travers")
	for n: ResourceNode in wall:
		n.collect(n.quantity)

## Un endroit fermé de tous côtés : l'ordre est refusé.
func _check_closed() -> void:
	var v: Human = game._villagers[0]
	var c: Vector2i = game.TC_TILE + Vector2i(8, 8)
	_clear_area(c - Vector2i(3, 3), c + Vector2i(3, 3))
	for dx in range(-2, 3):
		for dy in range(-2, 3):
			if maxi(absi(dx), absi(dy)) == 2:
				game._add_resource(ResourceNode.Type.WOOD, c + Vector2i(dx, dy))
	v.position = game._tile_to_screen(c.x - 5, c.y)
	v.move_to(v.position)
	await frames(2)
	game._deselect_all()
	v.set_selected(true)
	game._selected_units.assign([v])
	var who: Array[Human] = [v]
	var ok: bool = game._handle_move(game._tile_to_screen(c.x, c.y), who)
	check(not ok and not v._moving, "une clairière fermée par les arbres : l'ordre est refusé")
	check(game._toasts.find_toast(game.MSG_NO_PATH) != null, "un toast : « %s »" % game.MSG_NO_PATH)
	check(game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "chemin_bloque"),
		"le narrateur explique qu'il faut ouvrir un passage")

## Vide une zone de tuiles de ses ressources et de ses arbres.
func _clear_area(lo: Vector2i, hi: Vector2i) -> void:
	for n: ResourceNode in game._resource_nodes.duplicate():
		var t: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position))
		if t.x >= lo.x and t.x <= hi.x and t.y >= lo.y and t.y <= hi.y:
			game._resource_nodes.erase(n)
			game._occupied_tiles.erase(t)
			n.queue_free()
