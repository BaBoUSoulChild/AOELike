extends "res://tests/marine_test.gd"

## Les îlots au large (#228) : entourés d'eau, loin de la côte, avec leurs
## richesses ; on n'y va pas à pied, un navire de transport y mène ; le
## tsunami les frappe ; une partie d'avant eux garde sa carte.

func test_map_size() -> Vector2i:
	return Vector2i(192, 192)

func wants_wildlife() -> bool:
	return true

var plan: MapGen

func run() -> void:
	game._narrator_box.close()
	marine = game.marine
	plan = game.plan
	_check_many_maps()
	_check_plan()
	_check_old_game()
	await _check_on_foot()
	await _check_trip()
	_check_tsunami()
	await _check_story()

## Sur plusieurs cartes : deux îlots, loin de la côte, et un départ équitable.
func _check_many_maps() -> void:
	var gap: float = Carte.num("ilots", "cote_min", 14.0)
	var worst: float = INF
	var closest_water: float = INF
	var two: int = 0
	var fair: bool = true
	var seeds: Array[int] = [777, 4242, 31337, 12, 99, 411760]
	for sd: int in seeds:
		var g := MapGen.new()
		g.generate(192, 192, sd, 6, EnemyCamp.SIZE if sd % 2 == 0 else Vector2i.ZERO)
		two += 1 if g.islands.size() == 2 else 0
		for t: Vector2i in g.island_tiles:
			for dy in range(-16, 17):
				for dx in range(-16, 17):
					var k: Vector2i = t + Vector2i(dx, dy)
					if g.in_bounds(k) and not g.is_water(k) and g.island_tiles.get(k, -1) != g.island_tiles[t]:
						worst = minf(worst, Vector2(dx, dy).length())
		for t: Vector2i in g.water_tiles():
			if g.is_sea(t):
				closest_water = minf(closest_water, g.tc_distance(t))
		var lo: float = Carte.num("depart", "gisement_min", 12.0)
		var hi: float = Carte.num("depart", "gisement_max", 20.0)
		# le petit groupe du départ : 3 rochers de chaque (décision 100)
		var want: int = Carte.whole("depart", "gisement_rochers", 3)
		fair = fair and g.count_near(MapGen.Thing.GOLD, lo, hi) >= want and g.count_near(MapGen.Thing.STONE, lo, hi) >= want
	check(two == seeds.size(), "deux îlots sur les %d cartes essayées (%d)" % [seeds.size(), two])
	check(worst >= gap, "à %d m au moins de toute autre terre" % roundi(Echelle.metres(minf(worst, 17.0))))
	check(closest_water > 22.0, "la mer élargie reste à %d m du village" % roundi(Echelle.metres(closest_water)))
	check(fair, "le départ reste équitable")

func _tiles_of(i: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for t: Vector2i in plan.island_tiles:
		if plan.island_tiles[t] == i:
			out.append(t)
	return out

func _nodes_on(i: int, type: int) -> Array[ResourceNode]:
	var out: Array[ResourceNode] = []
	for n: ResourceNode in game._resource_nodes:
		if n.resource_type == type and plan.island_tiles.get(SaveGame.tile_of(n), -1) == i:
			out.append(n)
	return out

## Un point du large, à une dizaine de tuiles de cet îlot, le long de la côte.
func _off_island(i: int) -> Vector2:
	var c: Vector2i = plan.islands[i]
	var t: Vector2i = c + (Vector2i(0, 12) if plan.sea_side % 2 == 0 else Vector2i(12, 0))
	return game._tile_to_screen(t.x, t.y)

func _check_plan() -> void:
	check(plan.islands.size() == 2, "deux îlots dans la partie")
	var img: Image = plan.ground_image()
	for i in 2:
		var tiles: Array[Vector2i] = _tiles_of(i)
		check(tiles.size() >= 15 and tiles.all(func(t: Vector2i) -> bool: return not game.is_water_tile(t)), "îlot %d : %d tuiles de terre" % [i + 1, tiles.size()])
		check(img.get_pixel(tiles[0].x, tiles[0].y).b < 0.99, "il se voit sur la mini-carte et au sol")
	for i in 2:
		var total: int = 0
		for n: ResourceNode in _nodes_on(i, ResourceNode.Type.GOLD):
			total += n.quantity
		check(total == 500, "îlot %d : %d d'or" % [i + 1, total])
	var metal: Array[ResourceNode] = _nodes_on(1, ResourceNode.Type.METAL)
	check(metal.size() == 3 and metal[0].quantity == 60 and _nodes_on(0, ResourceNode.Type.STONE).size() == 5, "de la pierre sur le premier, du métal céleste sur le deuxième")
	check(marine.basin_at(_off_island(0)) > 0 and marine.basin_at(_off_island(0)) == marine.basin_at(_off_island(1)), "la même mer autour des deux")
	var again := MapGen.new()
	again.generate(plan.width, plan.height, plan.seed_value, plan.tc_size)
	check(again.things == plan.things and again.islands == plan.islands, "la même graine donne les mêmes îlots")

## Une partie enregistrée avant les îlots : la même carte, sans eux.
func _check_old_game() -> void:
	var d: Dictionary = SaveGame.capture(game)
	check(int(d["ilots"]) == 2, "la sauvegarde compte les îlots")
	d.erase("ilots")
	var keep: int = game.map_islands
	SaveGame.prepare(game, d)
	check(game.map_islands == 0, "une partie d'avant n'en a pas")
	game.map_islands = keep
	var old := MapGen.new()
	old.islands_wanted = 0
	old.generate(plan.width, plan.height, plan.seed_value, plan.tc_size)
	var sea: int = old.water_tiles().size()
	check(old.islands.is_empty() and sea < plan.water_tiles().size(), "sa mer garde sa place (%d tuiles)" % sea)

func _check_on_foot() -> void:
	var gold: ResourceNode = _nodes_on(0, ResourceNode.Type.GOLD)[0]
	var coast: Vector2 = PathGrid.current.dry_point(game._tile_to_screen(game.coast_tile_for(gold.position).x, game.coast_tile_for(gold.position).y), gold.position)
	check(not game.on_island(game.coast_tile_for(gold.position)), "la côte est derrière l'îlot, pas dessus")
	var v: Human = human_at(coast)
	check(v.is_cut_off(gold.position) and PathGrid.current.sundered(coast, gold.position), "la mer les sépare")
	game._selected_units = [v] as Array[Human]
	game._do_right_action(gold.position)
	check(not v._moving and v._state == Unit.State.FREE, "un ordre à pied vers l'îlot est refusé")
	# même poussé par une tâche, il ne marche pas sur l'eau
	v.go_collect(gold, game._town_center.get_deposit_position())
	await frames(20)
	check(not game.is_water_at(v.position) and v._state == Unit.State.FREE, "une tâche là-bas l'arrête sur place")
	var foe: Human = game.spawn_foe("pillard", gold.position)
	check(not v.attack(foe), "on n'attaque pas à travers la mer")
	gone(foe)
	gone(v)
	game._selected_units.clear()
	await frames(2)

func _check_trip() -> void:
	var gold: ResourceNode = _nodes_on(0, ResourceNode.Type.GOLD)[0]
	var ship: Boat = marine.add_boat("transport", _off_island(0))
	var crewed: Array[Human] = crew(ship, 3)
	marine.select([ship] as Array[Boat])
	var beach: Vector2 = game._tile_to_screen(plan.islands[0].x, plan.islands[0].y)
	marine.order(beach)
	await wait_until(func() -> bool: return not ship.has_crew(), 60.0)
	check(not ship.has_crew() and crewed.all(func(h: Human) -> bool: return game.on_island(SaveGame.tile_of(h))), "le transport les débarque sur l'îlot")
	marine.deselect()
	var v: Human = crewed[0]
	v.go_collect(gold, game._town_center.get_deposit_position())
	v._carry_amount = 10
	v._carry_type = ResourceNode.Type.GOLD
	var told: Array[bool] = [false]
	v.no_depot.connect(func(_u: Human) -> void: told[0] = true)
	v._head_to_depot()
	check(told[0] and v._carry_amount == 10, "sans dépôt sur l'îlot, il garde sa charge et le dit")
	# un camp de mineur sur place
	var spot := Vector2i(-1, -1)
	for t: Vector2i in _tiles_of(0):
		if game.can_place("camp_mineur", t):
			spot = t
			break
	check(spot.x >= 0, "il y a la place d'un camp de mineur (%s)" % spot)
	var camp: Building = game.place_building("camp_mineur", spot)
	camp.add_work(null, camp.work_needed, 0.8)
	game._on_building_completed(camp, null)
	var before: int = game._gold
	v._head_to_depot()
	await wait_until(func() -> bool: return game._gold > before, 30.0)
	check(game._gold > before, "l'or déposé au camp de l'îlot rejoint les réserves : +%d" % (game._gold - before))
	check(not v.is_cut_off(camp.position) and Building.nearest_depot(get_tree(), game._town_center.position, ResourceNode.Type.GOLD) != camp, "de la terre, on n'y dépose pas")
	# le retour : ils montent à bord, le bateau les ramène
	check(marine.order_board(ship, crewed).size() == 3, "ils remontent à bord")
	await wait_until(func() -> bool: return ship.passengers.size() == 3, 40.0)
	check(ship.passengers.size() == 3, "tous à bord pour le retour")
	gone(ship)
	await frames(2)

func _check_tsunami() -> void:
	var c: Vector2i = plan.islands[0]
	var ts := Tsunami.new()
	ts.setup(game, game.coast_tile_for(game._tile_to_screen(c.x, c.y)), plan.sea_side, 3)
	var shore: Array[Vector2i] = ts._shore_tiles()
	check(shore.any(func(t: Vector2i) -> bool: return game.on_island(t)) and shore.any(func(t: Vector2i) -> bool: return not game.on_island(t)),
		"la vague frappe l'îlot et la côte derrière lui")
	ts.free()

func _check_story() -> void:
	game._island_seen = false
	cam.position = game._tile_to_screen(plan.islands[0].x, plan.islands[0].y)
	await frames(3)
	check(game._island_seen, "le narrateur présente les îlots quand on s'en approche")
