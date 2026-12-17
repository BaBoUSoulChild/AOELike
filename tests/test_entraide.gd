extends "res://tests/base_test.gd"

## Entraide (décision du PO du 17/12) : un pillard frappe un villageois ; les
## courageux à 10 m ou moins viennent l'aider, puis reprennent leur travail.
## Pas les peureux, pas ceux qu'on envoie ailleurs, pas ceux qui sont plus
## loin ; contre la faune, rien ne change. Sans aucun ordre, trois villageois
## battent un pillard.

func run() -> void:
	await _check_help()
	await _check_wild_unchanged()
	await _check_three_win_alone()

func _villager(at: Vector2, brave: bool) -> Human:
	var v: Human = game._spawn_villager_at(0, 0)
	v.position = at
	v.stats.brave = brave
	return v

func _check_help() -> void:
	var tc: TownCenter = game._town_center
	check(is_equal_approx(game.HELP_DISTANCE, 10.0), "l'entraide vient de 10 m (resources/distances.cfg)")
	var base: Vector2 = tc.position + Vector2(0.0, 420.0)
	park_others([])
	var victim: Human = _villager(base, true)
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, base)
	var near_brave: Human = _villager(base + Vector2(_dx(4.0), 0.0), true)
	near_brave.go_collect(tree, tc.get_deposit_position())
	var near_coward: Human = _villager(base + Vector2(0.0, _dy(3.0)), false)
	var far_brave: Human = _villager(base + Vector2(_dx(25.0), 0.0), true)
	var sent: Human = _villager(base + Vector2(-_dx(4.0), 0.0), true)
	sent.order_move(base + Vector2(-_dx(40.0), 0.0))
	await frames(2)
	var foe: Human = game.spawn_foe("pillard", base + Vector2(0.0, -_dy(1.0)))
	foe.attack(victim, true)
	var hit: bool = await wait_until(func() -> bool: return victim.health.hp < victim.health.max_hp, 6.0)
	await frames(2)
	check(hit, "le pillard frappe un villageois")
	check(near_brave.get_attack_target() == foe, "un courageux à 4 m lâche son bois et vient frapper le pillard")
	check(near_coward.get_attack_target() != foe, "un peureux tout proche ne vient pas")
	check(far_brave.get_attack_target() != foe, "un courageux à 25 m ne vient pas")
	check(sent.get_attack_target() != foe and sent.is_move_ordered(), "celui qu'on envoie ailleurs continue sa route")
	var told: bool = game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "entraide")
	check(told, "le narrateur explique l'entraide, la première fois")
	await shot("entraide", base, 1.0)
	# le pillard tombe : l'aide reprend son travail
	foe.health.kill()
	var back: bool = await wait_until(func() -> bool:
		return near_brave._state in [Unit.State.GOING_TO_RES, Unit.State.COLLECTING, Unit.State.GOING_TO_DEPOT], 3.0)
	check(back, "le pillard tombé, il reprend sa récolte")
	for v: Human in [victim, near_brave, near_coward, far_brave, sent]:
		v.queue_free()
		game._villagers.erase(v)
	await frames(2)

func _check_wild_unchanged() -> void:
	var a: Human = _villager(game._town_center.position + Vector2(0.0, 420.0), true)
	var b: Human = _villager(a.position + Vector2(_dx(3.0), 0.0), true)
	var boar := Boar.new()
	boar.position = a.position + Vector2(0.0, -_dy(1.0))
	game._units_container.add_child(boar)
	await frames(1)
	var helpers: Array[Human] = game.call_for_help(a, boar)
	check(helpers.is_empty() and b.get_attack_target() == null, "contre un sanglier, rien ne change : chacun se défend seul")
	boar.queue_free()
	for v: Human in [a, b]:
		v.queue_free()
		game._villagers.erase(v)
	await frames(2)

## Sans aucun ordre : un pillard s'en prend à l'un, les deux autres viennent.
func _check_three_win_alone() -> void:
	var wins: int = 0
	var rounds: int = 4
	Engine.time_scale = 4.0
	for r in rounds:
		var base: Vector2 = game._town_center.position + Vector2(-300.0 + 150.0 * r, 480.0)
		var team: Array[Human] = []
		for i in 3:
			var v: Human = _villager(base + Vector2(_dx(2.0) * i, 0.0), true)
			team.append(v)
		await frames(1)
		var foe: Human = game.spawn_foe("pillard", base + Vector2(0.0, -_dy(2.0)))
		foe.attack(team[0], true)
		await wait_until(func() -> bool:
			return foe.is_dead() or team.all(func(v: Human) -> bool: return v.is_dead()), 60.0)
		if foe.is_dead():
			wins += 1
		for v: Human in team:
			if is_instance_valid(v):
				game._villagers.erase(v)
				v.queue_free()
		if is_instance_valid(foe) and not foe.is_dead():
			foe.queue_free()
		await frames(2)
	Engine.time_scale = 1.0
	check(wins == rounds, "sans aucun ordre, trois villageois courageux battent un pillard (%d fois sur %d)" % [wins, rounds])

## Un écart à l'écran de tant de mètres au sol, vers la droite ou vers le bas.
func _dx(m: float) -> float:
	return m * Echelle.pixels_per_ground_metre(Vector2.RIGHT)

func _dy(m: float) -> float:
	return m * Echelle.pixels_per_ground_metre(Vector2.DOWN)
