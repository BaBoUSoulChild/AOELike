extends "res://tests/marine_test.gd"

## Les archers et l'eau (#248) : l'eau n'arrête pas une flèche. De la plage,
## l'archer tire sur un bateau à portée ; au large, il le laisse. À bord du
## navire de guerre, il tire mieux qu'un soldat.

func run() -> void:
	game._narrator_box.close()
	marine = game.marine
	var yard: Port = build_port("chantier_naval", shore_site("chantier_naval", true))
	await _check_aboard(yard)
	await _check_beach(yard)

func _check_aboard(yard: Port) -> void:
	var ship := marine.launch("guerre", yard) as WarShip
	crew(ship, 1, "soldat")
	check(ship._look_state() == "monte", "un soldat sur le pont")
	gone(ship.passengers[0])
	ship.passengers.clear()
	crew(ship, 2, "archer")
	check(ship._look_state() == "archers", "deux archers sur le pont")
	check(ship.passengers.size() == 2, "l'archer monte à bord du navire de guerre")
	check(is_equal_approx(ship.get_attack(), 18.0), "deux archers : attaque %d, contre 12 pour deux soldats" % roundi(ship.get_attack()))
	crew(ship, 1, "soldat")
	check(ship._look_state() == "melange" and is_equal_approx(ship.get_attack(), 24.0), "un soldat de plus : on voit les deux")
	gone(ship)
	await frames(2)

func _check_beach(yard: Port) -> void:
	var beach: Vector2 = Vector2.INF
	for s: Shoal in marine.shoals:
		if not s.offshore and game.plan.is_sea(SaveGame.tile_of(s)):
			beach = s.casting_spots()[0]
			break
	var boat: Boat = marine.launch("transport", yard)
	boat.faction = Unit.Faction.ENEMY
	var off: Vector2 = offshore_point(boat.position)
	# en mer, à 10 à 16 m de cette plage, mais loin de toute rive
	for ring in [11.0, 13.0, 15.0]:
		for k in 32:
			var at: Vector2 = beach + Vector2.from_angle(TAU * k / 32.0) * Vector2(1.0, 0.5) * Unit.TILE_DIAMOND.x * Echelle.tiles(ring)
			boat.position = at
			if game.is_water_at(at) and not boat.is_ashore():
				break
		if game.is_water_at(boat.position) and not boat.is_ashore():
			break
	boat.set_process(false)
	var soldier: Human = human_at(beach, "soldat")
	check(not boat.is_ashore() and not soldier.attack(boat), "un soldat n'atteint pas un bateau à %d m de la plage" % roundi(Echelle.ground_distance(boat.position, beach)))
	gone(soldier)
	var a: Human = human_at(beach, "archer")
	var hp: float = boat.health.hp
	check(a.attack(boat), "un archer sur la plage le vise")
	await wait_until(func() -> bool: return boat.health.hp < hp, 6.0)
	check(boat.health.hp < hp, "sa flèche passe au-dessus de l'eau : −%.1f PV" % (hp - boat.health.hp))
	check(not game.is_water_at(a.position), "il est resté au sec")
	a.stop()
	boat.position = off
	check(not a.attack(boat), "au large, hors de portée de la rive, il ne le vise pas")
	gone(a)
	gone(boat)
	await frames(2)
