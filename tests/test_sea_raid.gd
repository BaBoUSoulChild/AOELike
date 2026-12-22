extends "res://tests/marine_test.gd"

## Le raid ennemi par la mer (#230), en Survie : les vagues écrites dans
## vagues.cfg viennent en barque, sur une plage d'où l'on marche jusqu'au
## village, près du port du joueur s'il en a un. Elles débarquent, la barque
## repart. Coulée au large, une barque emporte ses hommes ; près de la rive,
## ils finissent à la nage. Le navire de guerre et les archers l'arrêtent, et
## la partie reprise retrouve le raid en mer.

func wants_mode() -> String:
	return "survie"

func wants_ambience() -> bool:
	return false

var raids: Raids
var tc: TownCenter

func run() -> void:
	SaveGame.delete()
	game._narrator_box.close()
	marine = game.marine
	raids = game.raids
	tc = game._town_center
	park_others([])
	_check_calendar()
	_check_landing()
	await _check_wave()
	await _check_drowned()
	await _check_swimmers()
	await _check_ship()
	await _check_archer()
	await _check_save()
	await _check_strand()
	_check_texts()

func _told(event: String) -> bool:
	return game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == event)

func _is_beach(p: Vector2) -> bool:
	var t: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(p))
	return not game.is_water_tile(t) and game.plan.shore_distances(1)[game.plan.index(t)] == 1

func _clear() -> void:
	for u: Human in game.foes():
		u.health.kill()
	for b: RaidBoat in marine.raid_boats.duplicate():
		b.queue_free()
	await frames(3)

## Un raid de trois pillards, à cette distance de la plage.
func _raid(comp: Dictionary = {"pillard": 3}) -> RaidBoat:
	var rng: RandomNumberGenerator = game.map_rng("test")
	var beach: Vector2 = SeaRaid.find_landing(game, rng)
	SeaRaid.launch(game, comp, SeaRaid.find_offing(game, beach, rng), beach)
	return marine.raid_boats[-1]

func _check_calendar() -> void:
	check(Waves.make("facile").by_sea == ([2, 4] as Array[int]), "Facile : les vagues 3 et 5 viennent par la mer")
	check(Waves.make("facile").composition(2) == {"pillard": 3}, "leur composition ne change pas")
	check(not Waves.make("normale").by_sea.is_empty() and not Waves.make("difficile").by_sea.is_empty(),
		"Normale et Difficile ont aussi leurs raids")

func _check_landing() -> void:
	var rng: RandomNumberGenerator = game.map_rng("test")
	var ok: bool = true
	for i in 6:
		var p: Vector2 = SeaRaid.find_landing(game, rng)
		game.path_grid.find_path(p, tc.position)
		ok = ok and p != Vector2.INF and _is_beach(p) and not game.path_grid.last_failed \
			and Echelle.ground_distance(p, tc.position) >= SeaRaid.num("village_min", 40.0)
	check(ok, "sans port : une plage de la mer, d'où l'on marche jusqu'au village")
	var port: Port = build_port("port_peche", shore_site("port_peche", true, 0.5))
	ok = true
	for i in 6:
		var d: float = Echelle.ground_distance(SeaRaid.find_landing(game, rng), port.position)
		ok = ok and d >= SeaRaid.num("port_min", 18.0) and d <= SeaRaid.num("port_max", 45.0)
	check(ok, "avec un port sur la mer : une plage près de lui")
	var out: Vector2 = SeaRaid.find_offing(game, SeaRaid.find_landing(game, rng), rng)
	check(game.is_water_at(out) and marine.is_at_sea(out), "les barques viennent du large")

func _check_wave() -> void:
	raids.next = 2
	raids._warned = 1
	raids.repelled_count = 2
	raids.skip_to_next()
	var beach: Vector2 = raids.landing_of(2)
	check(beach != Vector2.INF and game._toasts.find_toast("Une vague ennemie approche par la mer, %s : dans 1 min"
		% game.direction_text(beach - tc.position)) != null, "l'annonce dit « par la mer » et de quel côté est la plage")
	check(_told("raid_mer_annonce"), "le narrateur explique le raid")
	raids.skip_to_next()
	await frames(2)
	check(marine.raid_boats.size() == 1 and game.foes().size() == 3, "une barque, trois pillards à bord")
	var boat: RaidBoat = marine.raid_boats[0]
	check(boat.passengers.size() == 3 and not game.foes()[0].visible and not game.foes()[0].is_targetable(),
		"à bord, on ne les voit pas marcher et on ne peut pas les viser")
	check(raids.foes_left() == 3 and marine.boats.is_empty(), "l'objectif les compte ; la barque n'est pas au joueur")
	check(marine.boat_at(boat.position) == null and game._hostile_unit_at(boat.position) == boat, "on la vise comme un ennemi")
	await shot("barque_en_mer", boat.position, 1.0)
	boat.speed_factor = 6.0
	var ok: bool = await wait_until(func() -> bool: return boat.passengers.is_empty(), 40.0)
	var foes: Array[Human] = game.foes()
	check(ok and foes.all(func(u: Human) -> bool: return u.visible and Echelle.ground_distance(u.position, beach) < 14.0),
		"ils débarquent sur la plage annoncée")
	check(foes.all(func(u: Human) -> bool: return u.is_raiding()), "et marchent sur le village")
	check(_told("raid_mer_debarque") and boat.leaving and not boat.is_targetable(), "la barque repart, vide")
	await shot("debarquement", beach, 1.0)
	ok = await wait_until(func() -> bool: return marine.raid_boats.is_empty(), 40.0)
	check(ok, "au large, elle disparaît")
	var from: float = Echelle.ground_distance(foes[0].position, tc.position)
	await _clear()
	check(from > 0.0 and raids.repelled_count == 3, "tous tombés, la vague est repoussée")

func _check_drowned() -> void:
	var dead: int = int(game.tally["ennemis"])
	var boat: RaidBoat = _raid({"pillard": 5, "chevalier": 1, "archer": 1})
	check(marine.raid_boats.size() == 2 and absi(marine.raid_boats[0].passengers.size() - marine.raid_boats[1].passengers.size()) <= 1,
		"sept ennemis : deux barques, également remplies")
	var there: int = boat.passengers.size()
	boat.position = offshore_point(boat.position)
	check(boat.shore_metres() > Boat.SWIM_METRES, "la barque est au large")
	boat.take_damage(9999.0)
	await frames(2)
	check(int(game.tally["ennemis"]) == dead + there and int(game.tally["barques"]) == 1, "coulée au large : tous noyés, et comptés")
	check(_told("raid_mer_coule"), "le narrateur le dit")
	await _clear()

func _check_swimmers() -> void:
	var boat: RaidBoat = _raid()
	boat.position = Marine.water_point_near(boat.beach)
	boat.take_damage(9999.0)
	await frames(2)
	var foes: Array[Human] = game.foes()
	check(foes.size() == 3 and foes.all(func(u: Human) -> bool: return u.visible and not game.is_water_at(u.position)),
		"coulée près de la rive : ils nagent jusqu'à la plage")
	var spot: Vector2 = foes[0].position
	await wait_until(func() -> bool: return foes[0].position.distance_to(spot) > 40.0, 8.0)
	check(foes[0].is_raiding() and foes[0].position.distance_to(spot) > 40.0, "et marchent sur le village")
	await _clear()

func _check_ship() -> void:
	var boat: RaidBoat = _raid()
	var ship := marine.add_boat("guerre", boat.position.lerp(Marine.water_point_near(boat.beach), 0.4)) as WarShip
	ship.position = Marine.water_point_near(ship.position)
	crew(ship, 4, "soldat")
	var ok: bool = await wait_until(func() -> bool: return marine.raid_boats.is_empty(), 30.0)
	check(ok, "un navire de guerre plein, arrêté sur leur route, coule la barque de lui-même")
	gone(ship)
	await _clear()

func _check_archer() -> void:
	var boat: RaidBoat = _raid()
	var a: Human = human_at(boat.beach, "archer")
	var hp: float = boat.health.hp
	var ok: bool = await wait_until(func() -> bool: return marine.raid_boats[0].health.hp < hp, 40.0)
	check(ok and not boat.passengers.is_empty(), "un archer sur la plage la touche avant qu'elle accoste")
	gone(a)
	await _clear()

func _check_save() -> void:
	raids.next = 4
	raids._warned = 3
	raids.finished = false
	raids.skip_to_next()
	raids.skip_to_next()
	await frames(5)
	var boats: int = marine.raid_boats.size()
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	var beach: Vector2 = marine.raid_boats[0].beach
	for u: Human in game.foes():
		for i: int in raids._alive:
			(raids._alive[i] as Array).erase(u)
	raids._alive.clear()
	for b: RaidBoat in marine.raid_boats.duplicate():
		for h: Human in b.passengers.duplicate():
			game._foes.erase(h)
			h.queue_free()
		b.queue_free()
	await frames(3)
	marine.load_dict(d["marine"])
	SaveGame._apply_raids(game, d["vagues"])
	await frames(2)
	check(marine.raid_boats.size() == boats and marine.raid_boats[0].passengers.size() == 6,
		"partie reprise : la barque et ses six hommes sont en mer")
	check(raids.landing_of(4) != Vector2.INF and marine.raid_boats[0].beach.distance_to(beach) < 1.0, "sa plage aussi")
	marine.raid_boats[0].speed_factor = 6.0
	var ok: bool = await wait_until(func() -> bool:
		return game.foes().size() == 6 and game.foes().all(func(u: Human) -> bool: return u.visible and u.is_raiding()), 40.0)
	check(ok, "ils débarquent comme prévu")
	raids.finished = true
	raids._alive.clear()
	await _clear()

func _check_strand() -> void:
	var boat: RaidBoat = _raid()
	boat.strand(boat.beach, boat.position)
	var ok: bool = await wait_until(func() -> bool: return marine.raid_boats.is_empty(), 60.0)
	check(ok and game.foes().size() == 3 and game.foes()[0].is_raiding(),
		"jetée à terre par un tsunami : ils descendent là, et la barque est perdue")
	await _clear()

func _check_texts() -> void:
	check(Encyclopedia.has_article("raid-par-la-mer") and Encyclopedia.unknown_values("raid-par-la-mer").is_empty(),
		"l'article « Le raid par la mer » existe et tous ses chiffres sont connus")
