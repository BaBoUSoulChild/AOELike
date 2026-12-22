extends "res://tests/marine_test.gd"

## Le port des pillards (#230), en Conquête : un avant-poste sur la côte, loin
## du village. Une partie des attaques du camp en part en barque ; détruit,
## elles viennent toutes à pied.

func wants_mode() -> String:
	return "conquete"

func wants_ambience() -> bool:
	return false

var camp: EnemyCamp

func run() -> void:
	game._narrator_box.close()
	marine = game.marine
	camp = game.enemy_camp
	park_others([])
	var port: Port = camp.port
	check(port != null, "le camp a un port")
	if port == null:
		return
	var far: float = Echelle.ground_distance(port.position, game._town_center.position)
	check(far >= EnemyCamp.num("port_distance", 110.0) and marine.is_at_sea(port.quay), "sur la mer, à %d m du village" % roundi(far))
	check(not port.is_own() and not marine.ports().has(port) and marine.all_ports().has(port), "il n'est pas au joueur")
	check(port.get_texture() in Port.TEX_ENEMY_FRONT + Port.TEX_ENEMY_BACK and port.display_name() == "Chantier naval ennemi",
		"dessiné aux couleurs des pillards")
	check(camp.producers_left() == 2, "il ne compte pas parmi les bâtiments à abattre")
	check(not camp.goes_by_sea(1) and camp.goes_by_sea(2) and camp.goes_by_sea(4) and not camp.goes_by_sea(5) and camp.goes_by_sea(6),
		"les attaques 3 et 5 partent du port, puis une sur deux")
	await shot("port", port.position, 0.8)
	_attack(2)
	await frames(2)
	check(marine.raid_boats.size() == 1 and camp.attackers_left() == 3, "l'attaque 3 prend la mer")
	var boat: RaidBoat = marine.raid_boats[0]
	check(Echelle.ground_distance(boat.position, port.quay) < 15.0 and game._toasts.find_toast("Des barques quittent le port ennemi : 3 pillards") != null,
		"du quai de son port, et on le dit")
	# en mer, partie enregistrée et reprise
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	check(float(d["camp"]["port"]) > 0.0 and d["marine"]["raids"].size() == 1 and int(d["camp"]["attaquants"][0]["barque"]) == 0,
		"la sauvegarde garde le port, la barque et qui est à bord")
	boat.speed_factor = 8.0
	var ok: bool = await wait_until(func() -> bool: return boat.passengers.is_empty(), 60.0)
	check(ok and game.foes().filter(func(u: Human) -> bool: return u.is_raiding()).size() == 3, "ils débarquent et marchent sur le village")
	port.take_damage(99999.0)
	await frames(2)
	check(not camp.has_port() and not camp.goes_by_sea(4) and not camp.finished, "port détruit : plus d'attaque par la mer, le camp tient toujours")
	var before: int = marine.raid_boats.filter(func(b: RaidBoat) -> bool: return not b.leaving).size()
	_attack(4)
	await frames(2)
	check(marine.raid_boats.filter(func(b: RaidBoat) -> bool: return not b.leaving).size() == before and camp.is_attack_alive(4),
		"l'attaque suivante vient à pied")
	# une partie d'avant le port
	camp.remove_port()
	await frames(2)
	check(camp.port == null and marine.all_ports().is_empty(), "une partie enregistrée avant lui n'en a pas")

func _attack(i: int) -> void:
	camp.next = i
	camp._warned = i
	camp.elapsed = camp.time_of(i)
	camp.tick()
