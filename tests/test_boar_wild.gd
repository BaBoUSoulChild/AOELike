extends "res://tests/base_test.gd"

## Comportement sauvage des meutes (#43) : zone d'alerte, charge de toute la
## meute, laisse, défense collective, courageux et peureux, carcasse.

var tc: TownCenter
var pack: BoarPack

func run() -> void:
	tc = game._town_center
	pack = await _make_pack()
	await _check_outside_zone()
	await _check_zone_entry()
	await _check_leash()
	await _check_collective_defense()
	await _check_brave_and_fearful()
	await _check_death_and_carcass()
	await _check_debug_zones()
	await _check_lone_boar()

## Une meute de 3 sangliers autour d'un arbre loin du Town Center.
func _make_pack() -> BoarPack:
	var tile := Vector2i(-1, -1)
	for t: Vector2i in [Vector2i(14, 10), Vector2i(14, 12), Vector2i(13, 7), Vector2i(15, 14), Vector2i(12, 16)]:
		if not game._occupied_tiles.has(t):
			tile = t
			break
	var den: ResourceNode = game._add_resource(ResourceNode.Type.WOOD, tile)
	var p := BoarPack.new()
	game._map_container.add_child(p)
	p.setup(den, 3, game._units_container, RandomNumberGenerator.new())
	for b: Boar in p.members:
		game._watch_boar(b)
	p.charged.connect(game._on_pack_charged)
	game._packs.append(p)
	await frames(2)
	return p

## Un villageois solide (les sangliers ne doivent pas le tuer pendant le test),
## posé à tant de tuiles de l'arbre, du côté du Town Center.
func _villager_at(i: int, tiles: float, brave: bool = true) -> Villager:
	var v: Villager = game._villagers[i]
	v.stats.brave = brave
	v.health.max_hp = 1000.0
	v.health.hp = 1000.0
	var den_tile: Vector2 = IsoUtils.screen_to_tile(pack.position)
	var dir: Vector2 = (IsoUtils.screen_to_tile(tc.position) - den_tile).normalized()
	var t: Vector2 = den_tile + dir * tiles
	v.position = IsoUtils.tile_to_screen(t.x, t.y)
	v.stop()
	return v

func _targets(who: Unit) -> int:
	return pack.alive().filter(func(b: Boar) -> bool: return b.get_attack_target() == who).size()

func _wait_game(seconds: float) -> void:
	await wait_until(func() -> bool: return false, seconds)

func _all_home() -> bool:
	return pack.alive().all(func(b: Boar) -> bool:
		return b.get_attack_target() == null and pack.tiles_from_den(b.position) <= Boar.WANDER_TILES + 0.6)

# --- Hors de la zone : rien ---------------------------------------------------
func _check_outside_zone() -> void:
	var v: Villager = _villager_at(0, BoarPack.ALERT_TILES + 0.6)
	await _wait_game(1.0)
	check(pack.target == null and _targets(v) == 0,
		"un villageois à %.1f tuiles de l'arbre : la meute ne bouge pas" % (BoarPack.ALERT_TILES + 0.6))

# --- Dans la zone : toute la meute charge le plus proche -----------------------
func _check_zone_entry() -> void:
	var far: Villager = _villager_at(1, BoarPack.ALERT_TILES - 0.2)
	var near: Villager = _villager_at(0, BoarPack.ALERT_TILES - 1.2)
	cam.position = pack.position
	var charged: bool = await wait_until(func() -> bool: return _targets(near) == 3, 1.0)
	check(charged and pack.target == near and _targets(far) == 0,
		"deux villageois entrent dans la zone : toute la meute charge le plus proche de l'arbre")
	var told: bool = game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "meute_charge")
	check(told, "le narrateur raconte la charge de la meute")
	await _wait_game(0.4)
	await shot("charge", pack.position, 1.5)
	far.move_to(tc.position + Vector2(120, 80))
	game._narrator_box.close()

# --- La laisse : trop loin de l'arbre, la meute rentre -------------------------
func _check_leash() -> void:
	var v: Villager = game._villagers[0]
	# un ordre de déplacement : il court loin de l'arbre, plus vite qu'eux
	var away: Vector2 = pack.position + (tc.position - pack.position).normalized() * 900.0
	v.move_to(away)
	var chased: bool = await wait_until(func() -> bool: return pack.tiles_from_den(v.position) > 4.5, 8.0)
	check(chased and pack.target == v and _targets(v) >= 1,
		"il s'enfuit : la meute le poursuit au-delà de sa vue, tant qu'il reste en laisse")
	var gave_up: bool = await wait_until(func() -> bool: return pack.target == null, 8.0)
	check(gave_up and pack.tiles_from_den(v.position) > BoarPack.LEASH_TILES - 0.3,
		"à plus de %d tuiles de l'arbre, la meute renonce" % int(BoarPack.LEASH_TILES))
	var home: bool = await wait_until(_all_home, 12.0)
	check(home, "et rentre à son arbre")

# --- Défense collective --------------------------------------------------------
func _check_collective_defense() -> void:
	var v: Villager = _villager_at(0, BoarPack.ALERT_TILES + 1.5)
	var boar: Boar = pack.alive()[0]
	boar._pause = 600.0
	v.attack(boar)
	var all: bool = await wait_until(func() -> bool: return _targets(v) == pack.alive().size(), 10.0)
	check(all and pack.target == v, "un sanglier attaqué hors de la zone : toute la meute se défend")
	v.move_to(tc.position + Vector2(160, 100))
	await wait_until(func() -> bool: return pack.target == null, 10.0)
	await wait_until(_all_home, 12.0)

# --- Courageux et peureux -----------------------------------------------------
func _check_brave_and_fearful() -> void:
	var brave: Villager = _villager_at(0, BoarPack.ALERT_TILES - 0.8, true)
	var fought: bool = await wait_until(func() -> bool: return brave.get_attack_target() is Boar, 6.0)
	check(fought, "un courageux chargé riposte")
	# hors de la laisse d'un coup : en marchant, un coup reçu au départ le
	# ferait riposter encore, et la meute garderait sa cible
	brave.stop()
	brave.position = tc.position + Vector2(0.0, TownCenter.FOOTPRINT_HALF.y + 40.0)
	await wait_until(func() -> bool: return pack.target == null, 10.0)
	await wait_until(_all_home, 12.0)
	var shy: Villager = _villager_at(1, BoarPack.ALERT_TILES - 0.8, false)
	var fled: bool = await wait_until(func() -> bool:
		return shy._state == Villager.State.FLEEING or shy.is_sheltered(), 6.0)
	check(fled, "un peureux chargé s'enfuit vers le Town Center")
	var safe: bool = await wait_until(func() -> bool: return shy.is_sheltered() or pack.target == null, 20.0)
	var gave_up: bool = await wait_until(func() -> bool: return pack.target == null, 8.0)
	check(safe and gave_up, "à l'abri ou hors de la laisse : la meute renonce")
	await wait_until(_all_home, 12.0)

# --- Mort et carcasse ----------------------------------------------------------
func _check_death_and_carcass() -> void:
	var before: int = pack.alive().size()
	var boar: Boar = pack.alive()[0]
	var pos: Vector2 = boar.position
	boar.take_damage(1000.0)
	var appeared: bool = await wait_until(func() -> bool:
		var c: ResourceNode = nearest_resource(ResourceNode.Type.FOOD, pos)
		return c != null and c.position.distance_to(pos) < 1.0, 2.0)
	check(appeared and pack.alive().size() == before - 1,
		"un sanglier de la meute tué : il laisse une carcasse, la meute compte un sanglier de moins")

# --- Débogage : F3 montre les zones -------------------------------------------
func _check_debug_zones() -> void:
	var ev := InputEventKey.new()
	ev.keycode = KEY_F3
	ev.pressed = true
	game._input(ev)
	check(BoarPack.show_zones, "F3 montre la zone d'alerte et la laisse de chaque meute")
	await frames(2)
	await shot("zones", pack.position, 0.6)
	game._input(ev)
	check(not BoarPack.show_zones, "F3 encore : elles disparaissent")

# --- Un sanglier isolé n'attaque pas de lui-même --------------------------------
func _check_lone_boar() -> void:
	var v: Villager = game._villagers[2]
	v.stop()
	var boar: Boar = game.spawn_test_boar()
	boar._pause = 600.0
	boar.position = v.position + Vector2(60, 20)
	boar.home = boar.position
	await _wait_game(1.0)
	check(boar.get_attack_target() == null, "un sanglier sans meute n'attaque jamais le premier")
	boar.queue_free()
