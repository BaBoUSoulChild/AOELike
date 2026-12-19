extends "res://tests/base_test.gd"

## Défense du village (demande du PO du 19/12) : un ennemi frappe un de vos
## bâtiments, ou un de vos villageois ; les soldats et les chevaliers à
## 100 m ou moins (resources/distances.cfg, [village] defense) lâchent ce
## qu'ils font et accourent, puis reprennent leur tâche. Pas ceux qui sont
## plus loin, ni ceux qui se battent déjà (un ennemi tout proche passe
## avant), ni ceux qu'on envoie ailleurs (décision 20). Les villageois,
## eux, gardent l'entraide à 10 m.

func test_map_size() -> Vector2i:
	return Vector2i(96, 96)

func run() -> void:
	await _check_building_defended()
	await _check_villager_defended()

func _soldier(at: Vector2, class_id: String = "soldat") -> Human:
	var s: Human = game._spawn_villager_at(0, 0, class_id)
	s.position = at
	s.stop()
	return s

func _villager(at: Vector2) -> Human:
	var v: Human = game._spawn_villager_at(0, 0)
	v.position = at
	v.stats.brave = true
	v.stop()
	return v

func _check_building_defended() -> void:
	var tc: TownCenter = game._town_center
	check(is_equal_approx(game.DEFENSE_DISTANCE, 100.0), "les soldats viennent de 100 m (resources/distances.cfg)")
	park_others([])
	var wall: Vector2 = tc.position + Vector2(0.0, _dy(12.0))
	var far_away: Vector2 = tc.position + Vector2(_dx(40.0), _dy(60.0))
	var gatherer: Human = _soldier(wall + Vector2(_dx(45.0), 0.0))
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, gatherer.position)
	gatherer.go_collect(tree, tc.get_deposit_position())
	var knight: Human = _soldier(wall + Vector2(-_dx(70.0), 0.0), "chevalier")
	var too_far: Human = _soldier(wall + Vector2(-_dx(125.0), 0.0))
	var sent: Human = _soldier(wall + Vector2(_dx(30.0), _dy(10.0)))
	sent.order_move(far_away)
	var busy: Human = _soldier(wall + Vector2(-_dx(30.0), _dy(20.0)))
	# il chasse un sanglier : contre la faune, personne ne vient l'aider
	var other_foe := Boar.new()
	other_foe.position = busy.position + Vector2(_dx(1.5), 0.0)
	game._units_container.add_child(other_foe)
	await frames(1)
	busy.attack(other_foe, true)
	var farmer: Human = _villager(wall + Vector2(_dx(20.0), 0.0))
	await frames(2)
	var foe: Human = game.spawn_foe("pillard", wall)
	foe.attack_building(tc, true)
	var hit: bool = await wait_until(func() -> bool: return tc.health.hp < tc.health.max_hp, 8.0)
	await frames(2)
	check(hit, "le pillard frappe la Maison commune")
	check(gatherer.get_attack_target() == foe, "un soldat à 45 m, hors de vue, lâche son bois et accourt")
	check(knight.get_attack_target() == foe, "un chevalier à 70 m accourt aussi")
	check(too_far.get_attack_target() != foe and too_far.is_idle(), "un soldat à 125 m ne vient pas")
	check(sent.get_attack_target() != foe and sent.is_move_ordered(), "celui qu'on envoie ailleurs continue sa route")
	check(busy.get_attack_target() == other_foe, "celui qui se bat déjà (ici contre un sanglier) continue")
	check(farmer.get_attack_target() != foe, "un villageois à 20 m garde son travail : l'entraide reste à 10 m")
	var told: bool = game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "defense")
	check(told, "le narrateur explique la défense, la première fois")
	Engine.time_scale = 4.0
	await wait_until(func() -> bool: return Echelle.ground_distance(gatherer.position, foe.position) < 20.0, 12.0)
	Engine.time_scale = 1.0
	await shot("accourent", wall + Vector2(-_dx(10.0), 0.0), 0.35)
	# ils arrivent avant que la Maison commune ne tombe
	Engine.time_scale = 4.0
	var saved: bool = await wait_until(func() -> bool: return foe.is_dead(), 90.0)
	Engine.time_scale = 1.0
	check(saved and not tc.is_ruined(), "le pillard tombe avant la Maison commune (%d PV sur %d)" % [
		roundi(tc.health.hp), roundi(tc.health.max_hp)])
	await shot("maison_commune", wall, 0.6)
	var back: bool = await wait_until(func() -> bool:
		return gatherer._state in [Unit.State.GOING_TO_RES, Unit.State.COLLECTING, Unit.State.GOING_TO_DEPOT], 3.0)
	check(back, "le pillard tombé, le soldat reprend sa récolte")
	if is_instance_valid(other_foe):
		other_foe.queue_free()
	for v: Human in [gatherer, knight, too_far, sent, busy, farmer]:
		if is_instance_valid(v):
			game._villagers.erase(v)
			v.queue_free()
	await frames(2)

## Un pillard frappe un villageois : le soldat à 60 m accourt, sans attendre
## que le pillard s'en prenne à un bâtiment.
func _check_villager_defended() -> void:
	var tc: TownCenter = game._town_center
	var base: Vector2 = tc.position + Vector2(0.0, _dy(30.0))
	var victim: Human = _villager(base)
	var guard: Human = _soldier(base + Vector2(_dx(60.0), 0.0))
	await frames(2)
	var foe: Human = game.spawn_foe("pillard", base + Vector2(0.0, -_dy(1.0)))
	foe.attack(victim, true)
	var hit: bool = await wait_until(func() -> bool: return victim.health.hp < victim.health.max_hp, 6.0)
	await frames(2)
	check(hit, "le pillard frappe un villageois")
	check(guard.get_attack_target() == foe, "un soldat à 60 m vient défendre le villageois")
	foe.queue_free()
	for v: Human in [victim, guard]:
		game._villagers.erase(v)
		v.queue_free()
	await frames(2)

func _dx(m: float) -> float:
	return m * Echelle.pixels_per_ground_metre(Vector2.RIGHT)

func _dy(m: float) -> float:
	return m * Echelle.pixels_per_ground_metre(Vector2.DOWN)
