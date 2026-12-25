extends "res://tests/marine_test.gd"

## La pêche (#224, #225) : des bancs près de la côte, au large et dans les
## lacs ; un villageois pêche à la ligne depuis la plage et rapporte son
## poisson ; un banc vide se reforme ; le large demande une barque, qui pêche,
## décharge au port et repart toute seule.

var port: Port

func run() -> void:
	game._narrator_box.close()
	marine = game.marine
	_check_shoals()
	_check_art()
	_check_foam()
	await _check_line()
	_check_refill()
	await _check_seasons()
	await _check_offshore_refusal()
	await _check_boat_loop()
	await _check_port_depot()
	await _check_port_lost()

func _coastal() -> Shoal:
	for s: Shoal in marine.shoals:
		if not s.offshore and game.plan.is_sea(SaveGame.tile_of(s)):
			return s
	return null

func _offshore_shoal() -> Shoal:
	for s: Shoal in marine.shoals:
		if s.offshore:
			return s
	return null

func _check_shoals() -> void:
	var coast: int = 0
	var far: int = 0
	var lake: int = 0
	var wet: bool = true
	for s: Shoal in marine.shoals:
		wet = wet and game.is_water_tile(SaveGame.tile_of(s)) and marine.basin_of(PathGrid.cell_of(s.position)) > 0
		if s.offshore:
			far += 1
		elif game.plan.is_sea(SaveGame.tile_of(s)):
			coast += 1
		else:
			lake += 1
	check(coast >= 2 and far >= 1 and lake >= 1, "des bancs : %d le long de la côte, %d au large, %d dans les lacs" % [coast, far, lake])
	check(wet, "tous dans l'eau, à portée des bateaux")
	check(_coastal().in_reach_of_shore() and not _offshore_shoal().in_reach_of_shore(),
		"la côte se pêche à la ligne, pas le large")
	check(_offshore_shoal().full > _coastal().full, "le large est plus riche (%d contre %d)" % [_offshore_shoal().full, _coastal().full])

## Les poissons sont des dessins, un par direction, jamais des formes tournées.
func _check_art() -> void:
	for tex: Texture2D in Shoal.TEX_SWIM:
		var im: Image = tex.get_image()
		var cell := Vector2i(im.get_width() / Shoal.SWIM_FRAMES, im.get_height() / Shoal.DIRECTIONS)
		var drawn: bool = cell * Vector2i(Shoal.SWIM_FRAMES, Shoal.DIRECTIONS) == im.get_size()
		var crisp: bool = true
		for row in Shoal.DIRECTIONS:
			for col in Shoal.SWIM_FRAMES:
				drawn = drawn and not im.get_region(Rect2i(Vector2i(col, row) * cell, cell)).is_invisible()
		for y in im.get_height():
			for x in im.get_width():
				var a: float = im.get_pixel(x, y).a
				crisp = crisp and (a == 0.0 or a == 1.0)
		check(drawn and crisp, "%s : un poisson par direction et par temps de nage, aux pixels francs" % tex.resource_path.get_file())
	check(Shoal.direction_row(Vector2.RIGHT) == 0 and Shoal.direction_row(Vector2.DOWN) == 4
		and Shoal.direction_row(Vector2.LEFT) == 8 and Shoal.direction_row(Vector2.UP) == 12, "il regarde où il nage")

## Les ronds dans l'eau : des pixels francs, de moins en moins à mesure qu'ils
## s'effacent, calculés une seule fois.
func _check_foam() -> void:
	var left: Array[int] = []
	var crisp: bool = true
	for step in Foam.STEPS:
		var im: Image = Foam.ring_texture(30, step).get_image()
		var count: int = 0
		for y in im.get_height():
			for x in im.get_width():
				var a: float = im.get_pixel(x, y).a
				crisp = crisp and (a == 0.0 or a == 1.0)
				count += int(a > 0.0)
		left.append(count)
	check(crisp and left[0] > left[1] and left[1] > left[2] and left[2] > left[3] and left[3] > 0,
		"un rond dans l'eau se troue sans se fondre (%s pixels)" % str(left))
	check(Foam.ring_texture(30, 1) == Foam.ring_texture(30, 1), "et n'est calculé qu'une fois")

func _check_line() -> void:
	var shoal: Shoal = _coastal()
	var h: Human = human_at(shoal.casting_spots()[0] + Vector2(6, 0))
	h.speed_factor = 6.0
	h.set_selected(true)
	game._selected_units = [h] as Array[Human]
	game._handle_right_action(shoal.position)
	check(h._target_resource == shoal, "clic droit sur un banc : il va pêcher")
	check(h.activity() == "poisson", "son icône est un poisson")
	await wait_until(func() -> bool: return h._state == Unit.State.COLLECTING, 10.0)
	check(h._state == Unit.State.COLLECTING and not game.is_water_at(h.position)
		and Echelle.ground_distance(h.position, shoal.position) <= Shoal.CAST_METRES + 1.0, "il pêche depuis la plage, à %.1f m du banc" % Echelle.ground_distance(h.position, shoal.position))
	var before: int = shoal.quantity
	await wait_until(func() -> bool: return h._carry_amount > 0, 16.0)
	# la moitié de sa récolte, qui dépend un peu de lui (âge, tempérament)
	var catch_size: int = maxi(1, roundi(h.harvest_per_tick() * Shoal.CATCH_SHARE))
	check(h._carry_amount == catch_size and shoal.quantity == before - catch_size, "une prise : %d nourriture" % h._carry_amount)
	check(h._line != null and h._line.is_landing() and h.anims.has_clip(UnitAnimations.FISH),
		"il lève sa canne, et le poisson sort de l'eau au bout du fil")
	check(ActionIcons.icon_for(h) != null and h.carry_textures.get(Shoal.CARRY_FISH) != null, "le poisson a son icône, et son dessin dans les bras")
	h._carry_amount = h.carry_capacity - 1
	h._collect_timer = 1000.0
	await wait_until(func() -> bool: return h._state == Unit.State.GOING_TO_DEPOT, 5.0)
	check(h._state == Unit.State.GOING_TO_DEPOT and h.activity() == "poisson", "chargé, il rapporte son poisson")
	h.position = game._town_center.get_deposit_position()
	var food: int = game._food
	await wait_until(func() -> bool: return game._food > food, 10.0)
	check(game._food == food + h.carry_capacity, "déposé à la Maison commune : +%d nourriture" % (game._food - food))
	check(h._target_resource == shoal, "et il repart au même banc")
	gone(h)
	await frames(2)

func _check_refill() -> void:
	var shoal: Shoal = _coastal()
	shoal.collect(shoal.quantity)
	check(shoal.is_depleted() and marine.shoals.has(shoal), "pêché jusqu'au bout, le banc se disperse")
	check(shoal.collect(5) == 0, "plus rien à prendre")
	shoal.grow(100.0)
	check(shoal.is_depleted() and shoal.quantity == 10, "il se reforme lentement (%d après 100 s)" % shoal.quantity)
	shoal.grow(300.0)
	check(not shoal.is_depleted(), "à %d, il se laisse pêcher de nouveau" % shoal.quantity)
	shoal.grow(100000.0)
	check(shoal.quantity == shoal.full, "jamais plus que sa taille")

func _check_seasons() -> void:
	Shoal.factor = 1.0
	var summer: float = 0.0
	var winter: float = 0.0
	for i in 200:
		summer += Shoal.bite_time() / 200.0
	Shoal.factor = game.climate.fish_factor(3)
	for i in 200:
		winter += Shoal.bite_time() / 200.0
	check(summer > 8.0 and summer < 10.0 and winter > 1.8 * summer and winter < 2.2 * summer,
		"l'hiver, deux fois plus lent (%.1f s, %.1f s l'été)" % [winter, summer])
	Shoal.factor = 1.0
	# l'orage interrompt la pêche
	var shoal: Shoal = _coastal()
	var h: Human = human_at(shoal.casting_spots()[0])
	h.go_collect(shoal, game._town_center.get_deposit_position())
	await wait_until(func() -> bool: return h._state == Unit.State.COLLECTING, 10.0)
	game.weather.set_now(Weather.Kind.STORM)
	await frames(3)
	h._collect_timer = 100.0
	await frames(5)
	check(not Shoal.open and h._carry_amount == 0, "pendant l'orage, on ne pêche pas")
	game.weather.set_now(Weather.Kind.CLEAR)
	await frames(3)
	check(Shoal.open, "le beau temps revenu, si")
	gone(h)
	await frames(2)

func _check_offshore_refusal() -> void:
	var h: Human = human_at(_coastal().casting_spots()[0])
	h.set_selected(true)
	game._selected_units = [h] as Array[Human]
	game._handle_right_action(_offshore_shoal().position)
	check(h._target_resource == null, "le large est hors de portée d'une ligne")
	gone(h)
	await frames(2)

func _check_boat_loop() -> void:
	port = build_port("port_peche", shore_site("port_peche", true))
	game._wood = 500
	game._select_building(port)
	check(game.help_text().contains("une barque de pêche"), "l'aide du port : %s" % game.help_text())
	game._select_building(null)
	check(game.produce("barque", port), "le port construit une barque")
	check(game._population_total() == game.population_used(), "elle ne prend pas de place")
	port._time_left = 0.2
	await wait_until(func() -> bool: return not marine.boats.is_empty(), 40.0)
	check(marine.boats.size() == 1 and marine.boats[0] is FishingBoat, "elle sort à quai")
	var boat := marine.boats[0] as FishingBoat
	boat.speed_factor = 15.0
	var shoal: Shoal = _offshore_shoal()
	marine.select([boat] as Array[Boat])
	marine.order(shoal.position)
	check(boat.job == FishingBoat.Job.NONE, "sans pêcheur, elle ne part pas")
	var h: Human = crew(boat)[0]
	check(boat.haul_size() == 4, "un villageois relève 4 poissons à la fois")
	marine.select([boat] as Array[Boat])
	marine.order(shoal.position)
	check(boat.job == FishingBoat.Job.TO_SHOAL and boat.shoal == shoal, "avec un pêcheur, elle va au banc du large")
	var ok: bool = await wait_until(func() -> bool: return boat.hold > 0, 40.0)
	check(ok and boat.is_fishing(), "elle pêche au filet (cale %d)" % boat.hold)
	check(h.current_activity() == Life.HARVEST, "son pêcheur gagne de l'expérience de récolte")
	var food: int = game._food
	boat.hold = boat.hold_size() - 2
	ok = await wait_until(func() -> bool: return game._food > food, 40.0)
	check(ok and game._food == food + 40 and boat.hold == 0, "la cale pleine, elle décharge au port : +%d" % (game._food - food))
	check(port.brought == 40, "la fiche du port le compte")
	await frames(3)
	check(boat.job == FishingBoat.Job.TO_SHOAL or boat.job == FishingBoat.Job.FISHING, "et elle repart toute seule")
	check(not game.is_water_at(h.outside_position()) or h.is_aboard(), "son pêcheur reste à bord")
	gone(boat)
	await frames(2)

func _check_port_depot() -> void:
	var h: Human = human_at(port.gate())
	h.go_collect(_coastal(), game._town_center.get_deposit_position())
	h._carry_type = ResourceNode.Type.FOOD
	h._carry_amount = 20
	h._head_to_depot()
	check(h.get_depot_position() == port.position, "un pêcheur à la ligne dépose au port le plus proche")
	h.speed_factor = 5.0
	var before: int = port.brought
	await wait_until(func() -> bool: return port.brought > before, 10.0)
	check(port.brought == before + 20, "la nourriture apportée au port : %d" % port.brought)
	gone(h)
	await frames(2)

func _check_port_lost() -> void:
	var second: Port = build_port("port_peche", shore_site("port_peche", true, 0.7))
	var boat := marine.launch("barque", port) as FishingBoat
	boat.speed_factor = 15.0
	crew(boat)
	boat.go_fish(_offshore_shoal())
	boat.hold = boat.hold_size()
	port.health.kill()
	await frames(3)
	var ok: bool = await wait_until(func() -> bool: return second.brought > 0, 60.0)
	check(ok and boat.home == second, "son port détruit, la barque décharge au plus proche")
	second.health.kill()
	boat.hold = boat.hold_size()
	boat.job = FishingBoat.Job.TO_PORT
	await wait_until(func() -> bool: return boat.job == FishingBoat.Job.NONE, 10.0)
	check(boat.job == FishingBoat.Job.NONE and boat.hold == boat.hold_size(), "plus de port : elle s'arrête, sa cale pleine")
