extends "res://tests/marine_test.gd"

## Le port et les bateaux face à la mer (#229) : le tsunami frappe le port
## avant les maisons, brise les bateaux de la côte, épargne ceux du large et
## chasse les bancs ; l'orage use les bateaux restés en mer.

var port: Port
var coast: Vector2i

func run() -> void:
	game._narrator_box.close()
	marine = game.marine
	port = build_port("port_peche", shore_site("port_peche", true, 0.5))
	coast = game.coast_tile_for(port.position)
	_check_shares()
	await _check_signs()
	await _check_wave()
	await _check_stranded()
	await _check_shoals()
	await _check_storm()

func _tsunami(force: int) -> Tsunami:
	var ts := Tsunami.new()
	ts.setup(game, coast, game.plan.sea_side, force)
	game._add_tsunami(ts)
	ts.set_process(false)
	return ts

func _check_shares() -> void:
	check(is_equal_approx(Marine.tsunami_share(5.0), 0.4) and is_equal_approx(Marine.tsunami_share(40.0), 0.05)
		and Marine.tsunami_share(22.0) < 0.4 and Marine.tsunami_share(22.0) > 0.05,
		"plus un bateau est au large, moins la vague lui fait mal")

## Un point du large, dans la largeur de la côte frappée.
func _deep(ts: Tsunami) -> Vector2:
	var best: Vector2 = Vector2.INF
	var best_d: float = 0.0
	for p: Vector2 in marine._basin_cells[marine.basin_at(port.quay)]:
		if int(p.x) % 2 != 0 or int(p.y) % 2 != 0:
			continue
		var at: Vector2 = PathGrid.from_cell_space(p)
		if not marine._in_path(ts, at):
			continue
		var c: Vector2i = PathGrid.current.nearest_free(PathGrid.cell_of(at), 96)
		var d: float = Echelle.ground_distance(at, PathGrid.cell_center(c))
		if d > best_d:
			best_d = d
			best = at
	return best

func _check_signs() -> void:
	var boat: Boat = marine.launch("barque", port)
	crew(boat)
	var ts: Tsunami = _tsunami(4)
	await frames(2)
	check(boat.aground and not boat.can_sail(), "aux signes, la barque à quai est posée sur le sable")
	check(boat.state_text() == "posé sur le sable", "sa fiche le dit")
	(boat as FishingBoat).job = FishingBoat.Job.FISHING
	check(not (boat as FishingBoat).is_fishing(), "sur le sable, pas de filet à l'eau")
	(boat as FishingBoat).job = FishingBoat.Job.NONE
	ts.queue_free()
	await frames(3)
	check(not boat.aground and boat.can_sail(), "l'eau revenue, elle flotte")
	gone(boat)
	await frames(2)

func _check_wave() -> void:
	var ts: Tsunami = _tsunami(3)
	var near: Boat = marine.launch("barque", port)
	var sailor: Human = crew(near)[0]
	var far: Boat = marine.add_boat("barque", _deep(ts))
	crew(far)
	await frames(2)
	var hp: float = far.health.hp
	var port_hp: float = port.health.hp
	var home: Vector2i = free_site("maison", port.tiles[0])
	var house: Building = game.place_building("maison", home)
	house.add_work(null, house.work_needed, 0.8)
	var house_hp: float = house.health.hp
	check(far.shore_metres() > 30.0, "une barque au large, à %d m de la rive" % roundi(far.shore_metres()))
	marine.tsunami_struck(ts)
	check(port.health.hp < port_hp or port.is_ruined(), "le port est frappé le premier")
	check(is_equal_approx(house.health.hp, house_hp), "la maison derrière, pas encore")
	check(near.is_dead() and int(ts.tally["bateaux_perdus"]) == 1, "force 3 : la barque restée à quai est brisée")
	check(not sailor.is_dead() and sailor.visible, "son pêcheur est rejeté sur la plage")
	check(not far.is_dead() and hp - far.health.hp <= hp * 0.16, "au large, elle est presque intacte (%d / %d PV)" % [roundi(far.health.hp), roundi(hp)])
	check(int(ts.tally["bateaux"]) == 2 and int(ts.tally["ports"]) == 1, "le bilan compte les bateaux et le port")
	var dmg: float = port_hp - port.health.hp
	game._on_tsunami_finished(ts)
	check(dmg > 0.0, "le port a perdu %d PV" % roundi(dmg))
	ts.queue_free()
	gone(far)
	gone(sailor)
	await frames(2)

func _check_stranded() -> void:
	var yard: Port = build_port("chantier_naval", shore_site("chantier_naval", true, 0.5))
	var ship: Boat = marine.launch("guerre", yard)
	check(ship.shore_metres() == 0.0, "à quai, un navire est à la rive, même au grand chantier naval")
	gone(ship)
	var ts: Tsunami = _tsunami(2)
	ts.phase = Tsunami.Phase.WAVE
	var boat: Boat = marine.add_boat("transport", marine.nearest_in_basin(marine.basin_at(port.quay), port.quay, port.quay))
	var sea: Vector2 = boat.position
	await frames(2)
	marine.tsunami_struck(ts)
	check(boat.is_stranded() and int(ts.tally["bateaux_echoues"]) == 1, "force 2 : le bateau de la côte est jeté à terre")
	await wait_until(func() -> bool: return not game.is_water_at(boat.position), 4.0)
	check(not game.is_water_at(boat.position) and not PathGrid.current.is_blocked_at(boat.beach_point()), "la vague l'a porté sur la terre ferme")
	check(boat.state_text() == "échoué sur la plage", "sa fiche le dit")
	var second: Boat = marine.add_boat("barque", sea)
	marine.tsunami_struck(ts)
	check(second.is_stranded() and second.beach_point().distance_to(boat.beach_point()) > 120.0, "un deuxième bateau échoue à côté, pas dessus")
	gone(second)
	var hands: Array[Human] = [human_at(boat.shore_point()), human_at(boat.shore_point())]
	check(marine.order_board(boat, hands).size() == 2, "on y envoie deux habitants")
	await wait_until(func() -> bool: return boat.passengers.size() == 2, 8.0)
	check(boat.passengers.size() == 2, "ils le rejoignent à pied")
	marine._refloat(100.0)
	check(boat.is_stranded() and boat._pushed == 0.0, "tant que l'eau est là, on ne pousse pas")
	game._on_tsunami_finished(ts)
	ts.phase = Tsunami.Phase.DONE
	marine.select([boat] as Array[Boat])
	marine.order(sea)
	check(not boat._moving, "échoué, il n'obéit pas")
	marine._refloat(15.0)
	check(absf(boat._pushed - 0.5) < 0.1, "à deux, la moitié du chemin en 15 s")
	var copy := Boat.make("transport")
	game._units_container.add_child(copy)
	copy.load_dict(boat.to_dict())
	check(copy.is_stranded() and is_equal_approx(copy._pushed, boat._pushed), "une sauvegarde le garde échoué, à mi-chemin")
	copy.queue_free()
	marine._refloat(20.0)
	check(not boat.is_stranded() and boat.position == sea and boat.can_sail(), "poussé jusqu'au bout, il flotte et repart")
	ts.queue_free()
	gone(boat)
	await frames(2)

func _check_shoals() -> void:
	var ts: Tsunami = _tsunami(5)
	var struck: Shoal = null
	var safe: Shoal = null
	for s: Shoal in marine.shoals:
		if not s.offshore and marine._in_path(ts, s.position):
			struck = s
		elif not s.offshore:
			safe = s
	if struck == null:
		# pas de banc devant ce port : on en pose un
		var t: Vector2i = SaveGame.tile_of(port)
		struck = marine.add_shoal(IsoUtils.round_tile(IsoUtils.screen_to_tile(port.quay)), "cote")
		check(t != Vector2i.ZERO, "un banc devant le port")
	struck.scattered = 0.0
	struck.bonus = 1.0
	struck.quantity = struck.full
	struck._is_depleted = false
	marine.tsunami_struck(ts)
	check(struck.is_depleted(), "la vague chasse le poisson de la côte")
	check(safe == null or not safe.is_depleted(), "pas ailleurs")
	struck.grow(119.0)
	check(struck.is_depleted(), "le banc reste vide deux minutes")
	struck.grow(2.0)
	check(not struck.is_depleted() and struck.quantity == roundi(struck.full * 1.5), "puis revient plus fourni (%d)" % struck.quantity)
	struck.grow(GameClock.MONTH_SECONDS + 1.0)
	struck.collect(60)
	struck.grow(100000.0)
	check(struck.quantity <= roundi(struck.full * 1.5) and struck.bonus == 1.0, "un mois, pas plus")
	ts.queue_free()
	await frames(2)

func _check_storm() -> void:
	var quay: Port = build_port("port_peche", shore_site("port_peche", true))
	var inside: Boat = marine.launch("transport", quay)
	var outside: Boat = marine.add_boat("transport", offshore_point(quay.quay))
	game.weather.set_now(Weather.Kind.STORM)
	await frames(2)
	marine._storm(20.0)
	check(roundi(200.0 - outside.health.hp) >= 4 and inside.health.hp == 200.0,
		"l'orage use un bateau en mer (−%d PV en 20 s), pas à quai" % roundi(200.0 - outside.health.hp))
	game.weather.set_now(Weather.Kind.CLEAR)
	await frames(2)
	var hp: float = outside.health.hp
	marine._storm(60.0)
	check(outside.health.hp == hp, "l'orage passé, plus rien")
