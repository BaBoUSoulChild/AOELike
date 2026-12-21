extends "res://tests/base_test.gd"

## L'eau sur la carte (#73, décision 90) : la mer sur le bord le plus proche
## de la Maison commune et quelques lacs ; personne n'y passe, on n'y bâtit
## pas, rien n'y pousse ; les personnages contournent un lac ; ceux qui
## arrivent par le bord n'arrivent pas par la mer ; une météorite tombée dans
## l'eau ne laisse pas de cratère ; la faille qui touche l'eau entame la
## rive et se remplit : une gorge (demande du PO du 21/12).

func wants_landscape() -> bool:
	return true

func wants_wildlife() -> bool:
	return true

func test_map_size() -> Vector2i:
	return Vector2i(128, 128)

func test_seed() -> int:
	return 777

var plan: MapGen

func run() -> void:
	game._narrator_box.close()
	plan = game.plan
	_check_plan()
	_check_conquest_side()
	_check_game()
	await _check_walk_around_lake()
	_check_edges()
	await _check_meteor_in_water()
	await _check_fault()
	await _check_story()

func _check_plan() -> void:
	check(plan.sea_side >= 0, "une mer sur un bord de la carte (côté %d)" % plan.sea_side)
	var nearest: int = plan.sea_side
	for side in 4:
		if plan.edge_distance(plan.tc_tile, side) < plan.edge_distance(plan.tc_tile, nearest):
			nearest = side
	check(nearest == plan.sea_side, "la mer est sur le bord le plus proche de la Maison commune")
	var water: Array[Vector2i] = plan.water_tiles()
	var share: float = float(water.size()) / float(plan.width * plan.height)
	check(share > 0.05 and share < 0.15, "de l'eau sur %d %% de la carte" % roundi(share * 100.0))
	check(not plan.lakes.is_empty(), "%d lac(s)" % plan.lakes.size())
	var lake_ok: bool = true
	for l: Vector2i in plan.lakes:
		if not plan.is_water(l) or plan.is_sea(l) or Vector2(l - plan.tc_tile).length() < Carte.num("eau", "lac_distance_min", 26.0):
			lake_ok = false
	check(lake_ok, "les lacs sont de l'eau, loin de la Maison commune et de la mer")
	var nearest_water: float = INF
	var dry: bool = true
	for t: Vector2i in water:
		nearest_water = minf(nearest_water, Vector2(t - plan.tc_tile).length())
		if plan.ground_at(t) != MapGen.Ground.WATER or plan.tree_size.has(t):
			dry = false
	check(dry, "rien ne pousse dans l'eau : ni arbre, ni rocher")
	check(nearest_water > 20.0, "l'eau est à %d tuiles au moins de la Maison commune" % roundi(nearest_water))
	# toute la terre libre est reliée au village, malgré l'eau
	var reached: PackedByteArray = plan.reach_from_tc()
	var cut: int = 0
	for y in plan.height:
		for x in plan.width:
			var t := Vector2i(x, y)
			if plan.walkable(t) and reached[plan.index(t)] == 0:
				cut += 1
	check(cut == 0, "toute la terre libre est reliée au village (%d tuiles isolées)" % cut)
	var img: Image = plan.ground_image()
	var w: Vector2i = water[0]
	check(img.get_pixel(w.x, w.y).b > 0.99, "l'image du sol : l'eau en bleu, pour le dessin")
	var beach: int = 0
	for y in plan.height:
		for x in plan.width:
			var b: float = img.get_pixel(x, y).b
			if b > 0.4 and b < 0.6:
				beach += 1
	check(beach > 50, "une plage le long de l'eau (%d tuiles)" % beach)
	# la même graine, la même eau
	var again := MapGen.new()
	again.generate(plan.width, plan.height, plan.seed_value, plan.tc_size)
	check(again.water_tiles() == water and again.lakes == plan.lakes, "la même graine donne la même eau")

## En Conquête, la mer ne touche jamais le coin du camp ennemi.
func _check_conquest_side() -> void:
	var ok: bool = true
	for sd: int in [777, 4242, 31337, 12, 99]:
		var g := MapGen.new()
		g.generate(192, 192, sd, 6, EnemyCamp.SIZE)
		for dy in EnemyCamp.SIZE.y:
			for dx in EnemyCamp.SIZE.x:
				if g.is_water(g.camp_top + Vector2i(dx, dy)):
					ok = false
		var far: Vector2 = Vector2(g.camp_top) + Vector2(g.camp_size) / 2.0
		var near_side: int = (0 if far.x < 96.0 else 2) if g.edge_distance(Vector2i(far), 0 if far.x < 96.0 else 2) \
			< g.edge_distance(Vector2i(far), 1 if far.y < 96.0 else 3) else (1 if far.y < 96.0 else 3)
		if g.sea_side == near_side:
			ok = false
	check(ok, "en Conquête, ni la mer ni un lac sur le camp ennemi, et la mer loin de son coin")

func _check_game() -> void:
	var w: Vector2i = plan.water_tiles()[0]
	check(game.water_count() == plan.water_tiles().size() and game.is_water_tile(w),
		"la partie connaît l'eau (%d tuiles)" % game.water_count())
	check(PathGrid.tile_cells(w).all(func(k: Vector2i) -> bool: return game.path_grid.is_solid(k)),
		"l'eau bouche ses cases : personne n'y passe")
	var lake: Vector2i = plan.lakes[0]
	check(not game.can_place("maison", lake), "on ne bâtit pas dans l'eau")
	var wet: int = 0
	for n: ResourceNode in game._resource_nodes:
		if is_instance_valid(n) and game.is_water_at(n.position):
			wet += 1
	check(wet == 0, "aucune ressource dans l'eau")
	check(game._mini_map.ground_color(w) == MiniMap.COLOR_WATER, "la minicarte montre l'eau en bleu")

## Un villageois envoyé de l'autre côté d'un lac le contourne.
func _check_walk_around_lake() -> void:
	var lake: Vector2i = plan.lakes[0]
	var r: int = 0
	while plan.is_water(lake + Vector2i(r + 1, 0)) or plan.is_water(lake - Vector2i(r + 1, 0)):
		r += 1
	var a: Vector2i = lake - Vector2i(r + 3, 0)
	var b: Vector2i = lake + Vector2i(r + 3, 0)
	for t: Vector2i in [a, b]:
		clear_resources_at(game._tile_to_screen(t.x, t.y))
	var v: Human = game._villagers[0]
	v.position = game._tile_to_screen(a.x, a.y)
	v.order_move(game._tile_to_screen(b.x, b.y))
	var wet: Array[bool] = [false]
	var done: bool = await wait_until(func() -> bool:
		if game.is_water_at(v.position):
			wet[0] = true
		return not v._moving, 60.0)
	check(done and not wet[0] and Echelle.ground_distance(v.position, game._tile_to_screen(b.x, b.y)) < 6.0,
		"un villageois contourne le lac sans se mouiller les pieds")
	# un ordre au milieu du lac : il s'arrête au bord
	v.order_move(game._tile_to_screen(lake.x, lake.y))
	await wait_until(func() -> bool:
		if game.is_water_at(v.position):
			wet[0] = true
		return not v._moving, 30.0)
	check(not wet[0], "envoyé au milieu du lac, il s'arrête sur la rive")

## Ceux qui arrivent par le bord n'arrivent pas par la mer.
func _check_edges() -> void:
	var ok: bool = true
	var raids := Raids.new()
	raids.game = game
	for side: String in ["nord", "est", "sud", "ouest"]:
		if game.is_water_tile(raids.spawn_tile(side)):
			ok = false
	raids.free()
	check(ok, "les assaillants arrivent sur la terre ferme, même du côté de la mer")
	var wild_ok: bool = true
	for i in 40:
		if game.is_water_at(game.wildlife_renewal._edge_point()):
			wild_ok = false
	check(wild_ok, "les bêtes qui arrivent ne sortent pas de la mer")
	var exit_ok: bool = true
	for t: Vector2i in plan.water_tiles().slice(0, 200):
		var near: Vector2i = t
		if game.is_water_at(game.nearest_exit(game._tile_to_screen(near.x, near.y))):
			exit_ok = false
	check(exit_ok, "un retraité ne part pas par la mer")
	var deep: Vector2i = plan.water_tiles()[0]
	var p: Vector2 = game.land_point(game._tile_to_screen(deep.x, deep.y), game._town_center.position)
	check(not game.is_water_at(p), "un point dans l'eau se ramène sur la terre ferme, vers le village")

func _check_meteor_in_water() -> void:
	var lake: Vector2i = plan.lakes[0]
	var m := MeteorShower.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	m.setup(game, game._tile_to_screen(lake.x, lake.y), 2, rng, false)
	game._map_container.add_child(m)
	var before: int = game.get_craters().size()
	game.meteor_impact(m, game._tile_to_screen(lake.x, lake.y))
	var splash: bool = false
	for c: Node in game._map_container.get_children():
		if c is Crater and (c as Crater).splash:
			splash = true
	check(game.get_craters().size() == before and splash, "une météorite tombée dans l'eau : une gerbe d'écume, pas de cratère")
	m.queue_free()
	await frames(2)

## La faille qui touche l'eau (demande du PO du 21/12 : « si ça touche
## l'eau, il faut pouvoir la remplir, ça fera une gorge, telle une
## rivière »).
func _check_fault() -> void:
	# des épicentres à deux tuiles de la rive
	var shore: Array[Vector2i] = []
	var dist: PackedByteArray = plan.shore_distances(3)
	for y in plan.height:
		for x in plan.width:
			var t := Vector2i(x, y)
			if not plan.is_water(t) and dist[plan.index(t)] == 2:
				shore.append(t)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var faults: int = 0
	var wet: int = 0
	var cut: bool = true
	var mouths: int = 0
	for k in 30:
		var t: Vector2i = shore[rng.randi_range(0, shore.size() - 1)]
		var f := Cracks.new()
		f.setup_fault(game.fault_origin(game._tile_to_screen(t.x, t.y)), Echelle.tiles(16.0) * 5.0, 5,
			game.fault_width(5), rng, Vector2i(game.MAP_W, game.MAP_H), game._fault_forbidden, game.is_water_tile)
		faults += 1
		if f.wet:
			wet += 1
		for li in f.tile_lines.size():
			var pts: PackedVector2Array = f.tile_lines[li]
			# le chemin s'arrête au premier pas dans l'eau : il ne longe pas la rive
			for i in pts.size() - 1:
				if game.is_water_tile(IsoUtils.round_tile(pts[i])) and i > 0:
					cut = false
			if game.is_water_tile(IsoUtils.round_tile(pts[pts.size() - 1])):
				mouths += 1
				if not f._wet_end[li]:
					cut = false
		f.free()
	check(cut, "la faille entame la rive et s'arrête là, sans la longer, à pleine largeur")
	check(mouths >= 10, "elle débouche dans l'eau (%d embouchures sur %d failles)" % [mouths, faults])
	check(wet >= 20, "près de la rive, la plupart touchent l'eau (%d sur %d)" % [wet, faults])
	# un épicentre dans le lac : la faille part de la rive
	var lake: Vector2i = plan.lakes[0]
	var origin: Vector2 = game.fault_origin(game._tile_to_screen(lake.x, lake.y))
	check(not game.is_water_at(origin), "un épicentre dans l'eau : la faille part de la rive")
	# un vrai séisme au bord de l'eau : l'eau entre, la faille se remplit
	game.build_apocalypses("normale")
	var e := Apocalypses.Event.new()
	e.kind = "seisme"
	e.magnitude = 5
	e.radius = 120.0
	var spot: Vector2i = shore[0]
	for t: Vector2i in shore:
		if Vector2(t - lake).length() < Vector2(spot - lake).length():
			spot = t
	e.center = game._tile_to_screen(spot.x, spot.y)
	var piles_wet: bool = false
	var out: Dictionary = game._earthquake(e)
	var fault: Cracks = game.get_faults()[-1]
	check(fault.wet and bool(out.get("gorge", false)), "la faille touche le lac : l'eau y entre")
	check(not fault.is_full() and fault.fill_duration() > 0.5,
		"elle se remplit peu à peu (%.1f s)" % fault.fill_duration())
	for n: ResourceNode in game._resource_nodes:
		if is_instance_valid(n) and game.is_water_at(n.position):
			piles_wet = true
	check(not piles_wet, "ses débris ne tombent pas dans l'eau")
	var told: Array = game._narrator.chronicle.filter(func(x: Narrator.Entry) -> bool: return x.event == "faille_eau")
	check(told.size() == 1, "le narrateur raconte la gorge qui se remplit")
	var full: bool = await wait_until(func() -> bool: return fault.is_full(), fault.fill_duration() + 3.0)
	check(full, "puis elle est pleine d'eau")
	var inland: Vector2 = Vector2.INF
	for li in fault.tile_lines.size():
		for i in fault.tile_lines[li].size():
			var p: Vector2 = fault.tile_lines[li][i]
			if inland == Vector2.INF and fault._flow[li][i] > 2.0 and not game.is_water_tile(IsoUtils.round_tile(p)):
				inland = IsoUtils.tile_to_screen(p.x, p.y)
	check(inland != Vector2.INF and game.path_grid.is_blocked_at(inland), "pleine d'eau, la gorge reste infranchissable")
	# la sauvegarde : une faille qui touche l'eau revient pleine
	var again: Cracks = game.restore_fault(fault.to_dict())
	check(again.wet and again.is_full(), "reprise d'une sauvegarde, la gorge est déjà pleine")
	await frames(2)

## Le narrateur présente l'eau la première fois que la caméra s'en approche.
func _check_story() -> void:
	var lake: Vector2i = plan.lakes[0]
	cam.position = game._tile_to_screen(lake.x, lake.y)
	await wait_until(func() -> bool: return game._water_seen, 3.0)
	var told: Array = game._narrator.chronicle.filter(func(e: Narrator.Entry) -> bool: return e.event == "eau")
	check(told.size() == 1 and String(told[0].text).contains("un lac"),
		"le narrateur présente l'eau quand la caméra s'en approche (« un lac »)")
