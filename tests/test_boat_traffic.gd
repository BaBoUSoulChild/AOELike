extends "res://tests/marine_test.gd"

## Les bateaux ne se traversent pas (Helm) : ils s'évitent, attendent ou se
## rangent, et arrivent quand même.

var fleet: Array[Boat] = []
var least: float = INF

func _process(_delta: float) -> void:
	for i in fleet.size():
		for j in range(i + 1, fleet.size()):
			if is_instance_valid(fleet[i]) and is_instance_valid(fleet[j]) and fleet[i].takes_room() and fleet[j].takes_room():
				least = minf(least, Helm.gap_between(fleet[i], fleet[j]))

func at(metres: Vector2) -> Vector2:
	return centre + Helm.screen(metres)

var centre: Vector2

func boat_at(id: String, metres: Vector2) -> Boat:
	var b: Boat = marine.add_boat(id, at(metres))
	crew(b, 1, "soldat" if id == "guerre" else "villageois")
	fleet.append(b)
	return b

func sail(b: Boat, metres: Vector2) -> void:
	b.order_move(at(metres))

func stopped() -> bool:
	return fleet.all(func(b: Boat) -> bool: return not b._moving)

func scene(title: String, seconds: float, near: float = 1.5) -> void:
	least = INF
	var goals: Array[Vector2] = []
	for b: Boat in fleet:
		goals.append(b._target if b._moving else b.position)
	var from: float = game._clock
	var there: bool = await wait_until(stopped, seconds)
	var worst: float = 0.0
	for i in fleet.size():
		worst = maxf(worst, Echelle.ground_distance(fleet[i].position, goals[i]))
	check(there and worst <= near, "%s : tous arrivés en %.1f s (le plus loin à %.1f m)" % [title, game._clock - from, worst])
	check(least > 0.0, "%s : jamais l'un dans l'autre (au plus près %.2f m)" % [title, least])
	for b: Boat in fleet:
		gone(b)
	fleet.clear()
	await frames(2)

func run() -> void:
	marine = game.marine
	var site: Vector2i = shore_site("chantier_naval", true, 0.5)
	centre = offshore_point(IsoUtils.tile_to_screen(site.x, site.y))
	# le long de la mer : la direction où il y a le plus d'eau
	var u: Vector2 = Vector2.RIGHT
	for k in 8:
		var d: Vector2 = Vector2.RIGHT.rotated(k * PI / 8.0)
		var wet: bool = true
		for m in range(-20, 21, 2):
			wet = wet and not PathGrid.sea.is_blocked_at(at(d * m))
		if wet:
			u = d
			break
	var v: Vector2 = u.orthogonal()

	sail(boat_at("transport", -u * 14.0), u * 14.0)
	sail(boat_at("guerre", u * 14.0), -u * 14.0)
	await scene("Face à face", 25.0)

	sail(boat_at("guerre", -u * 14.0), u * 14.0)
	boat_at("transport", Vector2.ZERO)
	await scene("Un bateau à l'arrêt sur la route", 25.0)

	sail(boat_at("transport", -u * 10.0), u * 10.0)
	sail(boat_at("barque", (u - v) * 6.0), (v - u) * 6.0)
	await scene("Routes qui se croisent", 25.0)

	sail(boat_at("guerre", -u * 16.0), u * 6.0)
	sail(boat_at("transport", -u * 10.0), u * 12.0)
	sail(boat_at("barque", u * 14.0), -u * 14.0)
	sail(boat_at("transport", u * 8.0), -u * 8.0)
	await scene("Quatre bateaux dans un couloir", 40.0)

	for k in 4:
		sail(boat_at("transport", u * (k * 5.0 - 14.0)), u * 10.0)
	await scene("Quatre bateaux au même endroit", 30.0, 12.0)

	for k in 3:
		boat_at("transport", Vector2(k * 0.2, 0.0))
	least = INF
	await wait_until(func() -> bool: return Helm.gap_between(fleet[0], fleet[1]) >= 0.0 \
		and Helm.gap_between(fleet[1], fleet[2]) >= 0.0 and Helm.gap_between(fleet[0], fleet[2]) >= 0.0, 12.0)
	check(Helm.gap_between(fleet[0], fleet[1]) >= 0.0 and Helm.gap_between(fleet[1], fleet[2]) >= 0.0,
		"posés l'un sur l'autre (vieille sauvegarde), ils s'écartent")
	for b: Boat in fleet:
		gone(b)
	fleet.clear()
	await frames(2)

	# le port : cinq bateaux à quai, celui du fond sort, un autre rentre
	var port: Port = build_port("chantier_naval", site)
	await frames(2)
	for k in 5:
		var b: Boat = marine.add_boat(["transport", "guerre", "barque"][k % 3], Vector2.ZERO)
		b.position = marine.berth_for(port, b)
		crew(b, 1, "soldat" if b is WarShip else "villageois")
		fleet.append(b)
	await frames(2)
	var away: Vector2 = Marine.water_point(port.quay + (centre - port.quay).limit_length(1500.0), port.quay)
	fleet[0].order_move(away)
	await scene("Sortir d'un port plein", 40.0, 4.0)
	for k in 6:
		var b: Boat = marine.add_boat("transport", Marine.water_point(away + Helm.screen(u * (k * 5.0 - 12.0)), port.quay))
		crew(b, 1)
		fleet.append(b)
	await frames(2)
	least = INF
	marine.send_to_quay(fleet)
	await wait_until(stopped, 60.0)
	var docked: int = fleet.filter(func(b: Boat) -> bool: return b._quay_port() == port).size()
	check(docked == 6, "six bateaux rentrent au port : tous à quai (%d)" % docked)
	check(least > 0.0, "six bateaux rentrent au port : jamais l'un dans l'autre (au plus près %.2f m)" % least)
	for b: Boat in fleet:
		gone(b)
	fleet.clear()
	await frames(2)

	# trois barques de pillards et un navire en travers
	var rng: RandomNumberGenerator = game.map_rng("essai")
	var landing: Vector2 = SeaRaid.find_landing(game, rng)
	var out: Vector2 = SeaRaid.find_offing(game, landing, rng)
	SeaRaid.launch(game, {"pillard": 14}, out, landing)
	var raid: Array[RaidBoat] = marine.raid_boats.duplicate()
	for b: RaidBoat in raid:
		fleet.append(b)
	var ship: Boat = marine.add_boat("transport", Marine.water_point_near(out.lerp(landing, 0.5)))
	fleet.append(ship)
	least = INF
	check(raid.size() == 3, "trois barques de pillards")
	var ashore: bool = await wait_until(func() -> bool:
		return raid.all(func(b: Variant) -> bool: return not is_instance_valid(b) or (b as RaidBoat).leaving), 70.0)
	check(ashore, "elles contournent le navire en travers et débarquent toutes")
	await wait_until(func() -> bool: return marine.raid_boats.is_empty(), 60.0)
	check(marine.raid_boats.is_empty(), "et repartent")
	check(least > 0.0, "le raid : jamais l'un dans l'autre (au plus près %.2f m)" % least)
