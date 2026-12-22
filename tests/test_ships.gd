extends "res://tests/marine_test.gd"

## Le chantier naval (#226), le navire de transport et le navire de guerre
## (#227).

func wants_ambience() -> bool:
	return false

var yard: Port

func run() -> void:
	game._narrator_box.close()
	marine = game.marine
	_check_technique()
	await _check_transport()
	await _check_repair()
	await _check_war_ship()
	await _check_boat_fight()

func _check_technique() -> void:
	check(not BuildingCatalog.is_unlocked("chantier_naval"), "le chantier naval est verrouillé")
	game._wood = 5000
	game._gold = 5000
	game.start_placement("chantier_naval")
	check(game._placing == "", "sans la technique, on ne le pose pas")
	Techniques.known.append("construction_navale")
	game.start_placement("chantier_naval")
	check(game._placing == "chantier_naval", "« Construction navale » le débloque")
	game.cancel_placement()
	yard = build_port("chantier_naval", shore_site("chantier_naval", true))
	check(yard.quay != Vector2.INF and yard.berths.size() >= 3, "il a son quai et ses places (%d)" % yard.berths.size())
	check(yard.get_products() == (["transport", "guerre"] as Array[String]), "il construit deux navires")

func _check_transport() -> void:
	var boat: Boat = marine.launch("transport", yard)
	boat.speed_factor = 8.0
	var people: Array[Human] = []
	for i in 9:
		var h: Human = human_at(yard.gate() + Vector2(i * 6 - 24, 0))
		h.speed_factor = 4.0
		people.append(h)
	var going: Array[Human] = marine.order_board(boat, people)
	check(going.size() == 8, "huit montent, la neuvième personne reste à terre (%d)" % going.size())
	var ok: bool = await wait_until(func() -> bool: return boat.passengers.size() == 8, 30.0)
	check(ok, "les huit sont à bord (%d)" % boat.passengers.size())
	check(marine.order_board(boat, [people[8]] as Array[Human]).is_empty() and not people[8].enter_boat(boat), "la neuvième est refusée")
	# débarquer sur une plage choisie, loin d'ici
	var far: Vector2 = yard.gate()
	for s: Shoal in marine.shoals:
		if not s.offshore and game.plan.is_sea(SaveGame.tile_of(s)):
			var beach: Vector2 = s.casting_spots()[0]
			if Echelle.ground_distance(beach, yard.gate()) > Echelle.ground_distance(far, yard.gate()):
				far = beach
	marine.select([boat] as Array[Boat])
	marine.order(far)
	ok = await wait_until(func() -> bool: return boat.passengers.is_empty(), 60.0)
	var near: int = 0
	for h: Human in going:
		if h.visible and not game.is_water_at(h.position) and Echelle.ground_distance(h.position, far) < 25.0:
			near += 1
	check(ok and near == 8, "tous débarquent sur la rive demandée, à %d m du chantier (%d)" % [roundi(Echelle.ground_distance(far, yard.gate())), near])
	for h: Human in people:
		gone(h)
	gone(boat)
	await frames(2)

func _check_repair() -> void:
	var boat: Boat = marine.launch("transport", yard)
	boat.health.hp = 100.0
	var wood: int = game._wood
	await wait_until(func() -> bool: return boat.repairing, 5.0)
	check(boat.repairing and boat.state_text() == "en réparation", "abîmé et à quai : on le répare")
	var ok: bool = await wait_until(func() -> bool: return boat.health.hp >= boat.health.max_hp, 40.0)
	check(ok, "il retrouve ses %d PV" % roundi(boat.health.max_hp))
	check(absi((wood - game._wood) - 38) <= 2, "la moitié des PV coûte un quart de son prix : %d bois" % (wood - game._wood))
	gone(boat)
	await frames(2)

func _beach_spot() -> Vector2:
	for s: Shoal in marine.shoals:
		if not s.offshore and game.plan.is_sea(SaveGame.tile_of(s)):
			return s.casting_spots()[0]
	return Vector2.INF

func _check_war_ship() -> void:
	var ship := marine.launch("guerre", yard) as WarShip
	check(not ship.can_attack(), "sans équipage, il ne se bat pas")
	check(not human_at(yard.gate()).enter_boat(ship), "un villageois n'y monte pas")
	var beach: Vector2 = _beach_spot()
	ship.position = Marine.water_point(beach, ship.position)
	var foe: Human = game.spawn_foe("pillard", beach)
	var hp: float = foe.health.hp
	await wait_until(func() -> bool: return ship.is_shooting(), 3.0)
	check(foe.health.hp == hp and not ship.is_shooting(), "pas un tir sans équipage")
	crew(ship, 2, "soldat")
	check(ship.can_attack() and is_equal_approx(ship.get_attack(), 12.0), "deux soldats : attaque %d" % roundi(ship.get_attack()))
	var ok: bool = await wait_until(func() -> bool: return ship.is_shooting(), 5.0)
	check(ok, "vigilant, il tire de lui-même sur un pillard de la plage")
	ok = await wait_until(func() -> bool: return not is_instance_valid(foe) or foe.is_dead(), 40.0)
	check(ok, "deux soldats à bord viennent à bout d'un pillard")
	check(game.is_water_at(ship.position), "le navire n'a pas quitté l'eau")
	check(ship.passengers.size() == 2, "ses soldats, vigilants, sont restés à bord")
	# trop loin dans les terres : il refuse
	var inland: Human = game.spawn_foe("pillard", game._town_center.get_deposit_position())
	marine.select([ship] as Array[Boat])
	check(not ship.attack(inland), "un ennemi loin dans les terres est hors d'atteinte")
	inland.health.kill()
	gone(ship)
	await frames(3)

func _check_boat_fight() -> void:
	# deux navires, l'un pris par l'ennemi : les tirs comptent double
	var ship := marine.launch("guerre", yard) as WarShip
	crew(ship, 4, "soldat")
	var other: Boat = marine.launch("transport", yard)
	other.faction = Unit.Faction.ENEMY
	var hp: float = other.health.hp
	check(ship.attack(other), "un navire ennemi se vise")
	await wait_until(func() -> bool: return other.health.hp < hp, 6.0)
	check(is_equal_approx(hp - other.health.hp, 48.0), "quatre soldats, le double contre un bateau : −%d PV" % roundi(hp - other.health.hp))
	other.health.kill()
	await frames(2)
	check(not marine.boats.has(other), "coulé")
