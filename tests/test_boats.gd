extends "res://tests/marine_test.gd"

## Les bateaux et la rive (#223) : un port ne se pose qu'au bord de l'eau, à
## cheval sur la plage ; un bateau ne quitte jamais l'eau et contourne les
## langues de terre ; on monte à bord et on débarque depuis la rive ; une
## partie reprise les remet en mer, leurs occupants à bord.

var sea_port: Port
var lake_port: Port

func run() -> void:
	_check_drawings()
	game._narrator_box.close()
	marine = game.marine
	_check_grid()
	_check_sites()
	await _check_sail()
	await _check_boarding()
	await _check_empty_boat()
	await _check_orders()
	await _check_sinking()
	await _check_save()

func _check_grid() -> void:
	var sea: PathGrid = PathGrid.sea
	check(sea != null, "la carte a une grille de l'eau")
	var wrong: int = 0
	var free: int = 0
	for y in sea.size.y:
		for x in sea.size.x:
			var c := Vector2i(x, y)
			if sea.is_solid(c):
				continue
			free += 1
			if not game.is_water_tile(c / PathGrid.CELLS_PER_TILE):
				wrong += 1
	check(free > 500 and wrong == 0, "les bateaux n'ont que de l'eau : %d cases, %d à terre" % [free, wrong])
	var big: int = 0
	for id in range(1, marine._basin_cells.size()):
		if marine.basin_size(id) >= Marine.MIN_BASIN:
			big += 1
	check(big >= 1 + game.plan.lakes.size(), "la mer et chaque lac sont des plans d'eau séparés (%d)" % big)

func _check_sites() -> void:
	var tc: Vector2i = game._tc_origin() if game.has_method("_tc_origin") else game.TC_TILE
	check(not game.can_place("port_peche", tc + Vector2i(12, 0)), "pas de port loin de l'eau")
	var deep := Vector2i(-1, -1)
	for t: Vector2i in game.plan.water_tiles():
		var all_wet: bool = true
		for k: Vector2i in game.footprint_tiles(t, 3):
			all_wet = all_wet and game.plan.is_water(k)
		if all_wet:
			deep = t
			break
	check(deep.x >= 0 and not game.can_place("port_peche", deep), "pas de port tout entier dans l'eau")
	var sea_tile: Vector2i = shore_site("port_peche", true)
	var lake_tile: Vector2i = shore_site("port_peche", false)
	check(sea_tile.x >= 0, "une place pour un port sur la côte (%s)" % sea_tile)
	check(lake_tile.x >= 0, "une place pour un port au bord d'un lac (%s)" % lake_tile)
	check(not game.can_place("maison", sea_tile), "une maison ne se bâtit pas à cheval sur l'eau")
	log_line("places pour un port : %d sur la côte, %d sur les lacs ; pour un chantier : %d et %d" % [
		shore_sites("port_peche", true).size(), shore_sites("port_peche", false).size(),
		shore_sites("chantier_naval", true).size(), shore_sites("chantier_naval", false).size()])
	sea_port = build_port("port_peche", sea_tile)
	lake_port = build_port("port_peche", lake_tile)
	check(not game.can_place("port_peche", sea_tile), "pas deux ports à la même place")
	for p: Port in [sea_port, lake_port]:
		check(p.quay != Vector2.INF and not PathGrid.sea.is_blocked_at(p.quay), "son quai est dans l'eau")
		check(p.berths.size() >= 3, "des places à quai (%d)" % p.berths.size())
		check(not PathGrid.current.is_blocked_at(p.gate()), "son pied est à terre")
	# le fantôme se cale sur la rive, et refuse ailleurs
	game._wood = 5000
	game.start_placement("port_peche")
	game.move_ghost(IsoUtils.tile_to_screen(tc.x + 12, tc.y))
	game.confirm_placement()
	check(game._placing == "port_peche", "hors de la rive, rien n'est posé")
	game.cancel_placement()

## Un tour en mer : jamais sur la plage.
func _sail(boat: Boat, goal: Vector2, seconds: float) -> int:
	var ashore: int = 0
	boat.order_move(goal)
	var t: float = 0.0
	while boat._moving and t < seconds:
		await frames(1)
		t += get_process_delta_time()
		if not game.is_water_at(boat.position):
			ashore += 1
	return ashore

func _check_sail() -> void:
	var boat: Boat = marine.launch("barque", sea_port)
	boat.speed_factor = 12.0
	check(game.is_water_at(boat.position), "la barque sort à quai, dans l'eau")
	var h: Human = human_at(sea_port.gate())
	check(h.enter_boat(boat), "un villageois monte à bord")
	var id: int = marine.basin_at(boat.position)
	var far: Vector2 = boat.position
	for p: Vector2 in marine._basin_cells[id]:
		var at: Vector2 = PathGrid.from_cell_space(p)
		if Echelle.ground_distance(at, boat.position) > Echelle.ground_distance(far, boat.position):
			far = at
	var metres: float = Echelle.ground_distance(boat.position, far)
	var ashore: int = await _sail(boat, far, 60.0)
	check(boat.position.distance_to(far) < 6.0, "il traverse la mer (%d m)" % roundi(metres))
	check(ashore == 0, "il contourne la côte sans jamais toucher la plage")
	# un ordre sur la terre s'arrête au bord de l'eau
	boat.order_move(game._town_center.position)
	await wait_until(func() -> bool: return not boat._moving, 60.0)
	check(game.is_water_at(boat.position) and boat.shore_metres() <= Boat.BOARD_METRES,
		"un ordre à terre l'arrête au bord de l'eau (%.1f m)" % boat.shore_metres())
	h.leave_boat(boat.shore_point())
	check(h.visible and not h.is_aboard() and not game.is_water_at(h.position), "il redescend sur la plage")
	gone(h)
	boat.health.kill()
	await frames(2)

func _check_boarding() -> void:
	# traverser un lac : à bord d'un côté, débarqué de l'autre
	var boat: Boat = marine.add_boat("barque", marine.berth_for(lake_port, null))
	boat.speed_factor = 5.0
	await frames(2)
	var h: Human = human_at(lake_port.gate() + Vector2(0, 0))
	h.speed_factor = 4.0
	var going: Array[Human] = marine.order_board(boat, [h])
	check(going.size() == 1, "l'ordre de monter à bord est pris")
	await wait_until(func() -> bool: return h.is_aboard(), 20.0)
	check(h.is_aboard() and not h.visible, "il monte à bord depuis la rive et quitte la carte")
	check(boat.passengers == [h], "la fiche du bateau le compte à bord")
	var other: Human = human_at(lake_port.gate())
	check(marine.order_board(boat, [other]).is_empty(), "une barque pleine refuse le deuxième")
	gone(other)
	# l'autre rive : la terre la plus éloignée du port autour du lac
	var id: int = marine.basin_at(boat.position)
	var far: Vector2 = boat.position
	for p: Vector2 in marine._basin_cells[id]:
		var at: Vector2 = PathGrid.from_cell_space(p)
		if Echelle.ground_distance(at, lake_port.quay) > Echelle.ground_distance(far, lake_port.quay):
			far = at
	var c: Vector2i = PathGrid.current.nearest_free(PathGrid.cell_of(far), 40, PathGrid.cell_space(far))
	var beach: Vector2 = PathGrid.cell_center(c)
	marine.select([boat])
	check(boat.is_selected and marine.panel != null, "un bateau se sélectionne")
	marine.order(beach)
	await wait_until(func() -> bool: return not h.is_aboard(), 40.0)
	check(not h.is_aboard() and h.visible, "un ordre à terre le fait débarquer")
	check(not game.is_water_at(h.position) and Echelle.ground_distance(h.position, beach) < 12.0,
		"il est de l'autre côté du lac (%.1f m)" % Echelle.ground_distance(h.position, beach))
	check(Echelle.ground_distance(h.position, lake_port.gate()) > 10.0, "loin de son départ")
	gone(h)
	boat.health.kill()
	await frames(2)

func _check_empty_boat() -> void:
	var boat: Boat = marine.launch("barque", sea_port)
	var from: Vector2 = boat.position
	marine.select([boat])
	marine.order(from + Vector2(200, 0))
	boat.order_move(from + Vector2(200, 0))
	await frames(60)
	check(boat.position.distance_to(from) < 1.0, "sans personne à bord, il ne bouge pas")
	check(game.help_text().contains("Personne à bord"), "les instructions le disent")
	boat.health.kill()
	await frames(2)

func _check_orders() -> void:
	# les clics : un tap sur le bateau le sélectionne, les habitants y montent
	var boat: Boat = marine.launch("barque", sea_port)
	await frames(2)
	game._deselect_all()
	game._handle_select(boat.position)
	check(marine.selected == [boat], "un clic sur un bateau le sélectionne")
	await frames(2)
	check(marine.panel.visible, "sa fiche s'ouvre")
	var h: Human = human_at(sea_port.gate())
	h.speed_factor = 4.0
	game._deselect_all()
	h.set_selected(true)
	game._selected_units = [h] as Array[Human]
	game._handle_right_action(boat.position)
	check(h.get_boat_target() == boat, "habitant choisi, clic droit sur le bateau : il va monter")
	await wait_until(func() -> bool: return h.is_aboard(), 20.0)
	check(h.is_aboard() and not game._selected_units.has(h), "à bord, il quitte la sélection")
	check(h.current_activity() == Life.REST, "à bord, il se repose")
	h.move_to(sea_port.gate())
	check(not h.is_aboard() and not game.is_water_at(h.position), "un ordre direct le fait descendre à terre")
	gone(h)
	boat.health.kill()
	await frames(2)

func _check_sinking() -> void:
	# près de la rive : on nage ; au large : on se noie
	var near: Boat = marine.launch("barque", sea_port)
	var a: Human = human_at(sea_port.gate())
	a.enter_boat(near)
	near.health.kill()
	await frames(2)
	check(not a.is_dead() and a.visible and not game.is_water_at(a.position), "coulé près de la rive : il la rejoint à la nage")
	var far: Boat = marine.add_boat("barque", offshore_point(sea_port.quay))
	var b: Human = human_at(sea_port.gate())
	b.enter_boat(far)
	check(far.shore_metres() > Boat.SWIM_METRES, "au large, à %d m de la rive" % roundi(far.shore_metres()))
	far.health.kill()
	await frames(2)
	check(not is_instance_valid(b) or b.is_dead(), "coulé au large : il se noie")
	check(not marine.boats.has(far), "l'épave n'est plus un bateau du village")
	gone(a)
	await frames(2)

func _check_save() -> void:
	var boat: Boat = marine.add_boat("barque", offshore_point(sea_port.quay))
	boat.health.hp = 51.0
	var h: Human = human_at(sea_port.gate())
	h.enter_boat(boat)
	sea_port.brought = 34
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	var at: Vector2 = boat.position
	var tile: Vector2i = sea_port.tiles[0]
	var side: Vector2i = sea_port.side
	# une autre partie démarre et reprend celle-ci
	game.queue_free()
	await frames(2)
	SaveGame.pending = d
	await start_game()
	var m: Marine = game.marine
	check(m.boats.size() == 1 and m.boats[0].position.distance_to(at) < 2.0, "le bateau est repris à sa place")
	if m.boats.size() == 1:
		check(is_equal_approx(m.boats[0].health.hp, 51.0), "avec ses points de vie")
		check(m.boats[0].passengers.size() == 1 and not m.boats[0].passengers[0].visible, "et son occupant à bord")
	var p: Port = m.port_on(tile)
	check(p != null and p.side == side and p.brought == 34 and p.quay != Vector2.INF, "le port est repris, son quai du même côté")

## Tout a son dessin : cinq vues par bateau et par état, deux vues par
## bâtiment de la rive et par état de dégâts, tournées vers l'eau.
func _check_drawings() -> void:
	var missing: Array[String] = []
	for id: String in ["barque", "transport", "guerre"]:
		for state: String in Boat.LOOKS[id]:
			if Boat.LOOKS[id][state] is Array and (Boat.LOOKS[id][state] as Array).size() != 5:
				missing.append(id + state)
	for key: String in ["port_peche:bois", "port_peche:pierre", "chantier_naval:bois", "chantier_naval:pierre"]:
		for side: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]:
			var p := Port.new(key.get_slice(":", 0))
			p.build_material = key.get_slice(":", 1)
			p.side = side
			if p._state_textures().size() != 4 or p._drawing_hit_polygon().size() < 4 or p._fire_spots().is_empty() \
					or p.is_mirrored() != (side.x == 0) or Building.snow_layer(p._state_textures()[0]) == null:
				missing.append(key + str(side))
			p.free()
	check(missing.is_empty(), "les bateaux et les bâtiments de la rive ont tous leurs dessins %s" % [missing])
