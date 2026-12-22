extends "res://tests/base_test.gd"

## Ce que partagent les tests de la pêche et de la marine (sprint 23) : une
## carte avec la mer et des lacs, un port sur chacun, des bateaux.

func wants_landscape() -> bool:
	return true

func test_map_size() -> Vector2i:
	return Vector2i(128, 128)

func test_seed() -> int:
	return 777

var marine: Marine

## Les places valables de ce bâtiment, sur la mer ou sur un lac.
func shore_sites(type_id: String, sea: bool) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var n: int = BuildingCatalog.footprint_tiles(type_id)
	for y in range(2, game.MAP_H - 6):
		for x in range(2, game.MAP_W - 6):
			var t := Vector2i(x, y)
			var side: Vector2i = marine.site_side(type_id, t)
			if side == Vector2i.ZERO:
				continue
			var wet: Vector2i = t + side * (n - 1) if side.x + side.y > 0 else t
			if game.plan.is_sea(wet) == sea:
				out.append(t)
	return out

## La première, ou plus loin le long de la rive (part, de 0 à 1) ; (-1, -1)
## s'il n'y en a pas.
func shore_site(type_id: String, sea: bool, part: float = 0.0) -> Vector2i:
	var sites: Array[Vector2i] = shore_sites(type_id, sea)
	return Vector2i(-1, -1) if sites.is_empty() else sites[mini(sites.size() - 1, floori(sites.size() * part))]

func build_port(type_id: String, tile: Vector2i) -> Port:
	var p := game.place_building(type_id, tile) as Port
	p.add_work(null, p.work_needed, 0.8)
	game._on_building_completed(p, null)
	return p

func human_at(at: Vector2, class_id: String = "villageois") -> Human:
	return game._adopt_human(game._make_human(class_id), at)

func crew(boat: Boat, count: int = 1, class_id: String = "villageois") -> Array[Human]:
	var out: Array[Human] = []
	for i in count:
		var h: Human = human_at(game._town_center.get_deposit_position(), class_id)
		h.enter_boat(boat)
		out.append(h)
	return out

## Le personnage ou le bateau quitte la partie sans laisser de trace.
func gone(u: Variant) -> void:
	if not is_instance_valid(u):
		return
	if u is Boat:
		for h: Human in (u as Boat).passengers.duplicate():
			gone(h)
		marine.boats.erase(u)
		marine.selected.erase(u)
	else:
		game._villagers.erase(u)
		game._selected_units.erase(u)
	(u as Node).queue_free()

## Le point d'eau de ce bassin le plus loin de la terre.
func offshore_point(near: Vector2) -> Vector2:
	var best: Vector2 = Vector2.INF
	var best_d: float = 0.0
	for p: Vector2 in marine._basin_cells[marine.basin_at(near)]:
		if int(p.x) % 4 != 0 or int(p.y) % 4 != 0:
			continue
		var at: Vector2 = PathGrid.from_cell_space(p)
		var c: Vector2i = PathGrid.current.nearest_free(PathGrid.cell_of(at), 96)
		var d: float = Echelle.ground_distance(at, PathGrid.cell_center(c))
		if d > best_d:
			best_d = d
			best = at
	return best
