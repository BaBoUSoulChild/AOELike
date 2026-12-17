extends "res://tests/base_test.gd"

## Meutes de sangliers (#42) : où elles vivent, combien elles sont, et comment
## elles errent autour de leur arbre.

func wants_wildlife() -> bool:
	return true

func run() -> void:
	_check_layout()
	_check_den_rule()
	_check_wander_spots()
	await _check_wandering()
	await _check_no_pushing()
	await _check_first_sight()
	_check_lone_boar()

## Distance en tuiles entre deux points de l'écran.
func _tiles(a: Vector2, b: Vector2) -> float:
	return Boar.tile_distance(a, b)

# --- Trois meutes, loin du village, autour de leur arbre --------------------
func _check_layout() -> void:
	var packs: Array[BoarPack] = game.get_packs()
	check(packs.size() == game.PACK_COUNT, "%d meutes sur la carte (%d attendues)" % [packs.size(), game.PACK_COUNT])
	var sizes_ok: bool = true
	var boars_ok: bool = true
	var near_ok: bool = true
	var far_ok: bool = true
	var dens_ok: bool = true
	var tiles: Array[Vector2i] = []
	var sizes: Array[int] = []
	for pack: BoarPack in packs:
		sizes.append(pack.members.size())
		sizes_ok = sizes_ok and pack.members.size() >= BoarPack.MIN_SIZE and pack.members.size() <= BoarPack.MAX_SIZE
		dens_ok = dens_ok and pack.den != null and pack.den.resource_type == ResourceNode.Type.WOOD \
			and game._resource_nodes.has(pack.den)
		var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(pack.den.position))
		var d: Vector2i = (tile - game.TC_TILE).abs()
		far_ok = far_ok and maxi(d.x, d.y) >= game.DEN_MIN_TC_DISTANCE
		for o: Vector2i in tiles:
			far_ok = far_ok and Vector2(tile - o).length() >= game.DEN_SPACING
		tiles.append(tile)
		for b: Boar in pack.members:
			boars_ok = boars_ok and b.pack == pack and b.stats != null and b.stats.class_id == "sanglier" \
				and b.faction == Unit.Faction.WILD and b.home == pack.den.position
			# l'écartement doux entre sangliers peut les pousser un peu
			near_ok = near_ok and _tiles(b.position, pack.den.position) <= Boar.WANDER_TILES + 0.5
	check(sizes_ok, "chaque meute compte de %d à %d sangliers (%s)" % [BoarPack.MIN_SIZE, BoarPack.MAX_SIZE, str(sizes)])
	check(dens_ok, "chaque meute vit autour d'un arbre de la carte")
	check(boars_ok, "ce sont des sangliers sauvages, rattachés à leur meute et à son arbre")
	check(near_ok, "ils apparaissent autour de leur arbre (%s tuile, à l'écartement près)" % str(Boar.WANDER_TILES))
	check(far_ok, "les arbres des meutes sont à %d tuiles au moins de la Maison commune, et à %d l'un de l'autre"
		% [game.DEN_MIN_TC_DISTANCE, int(game.DEN_SPACING)])
	var trees: int = 0
	for r: ResourceNode in game._resource_nodes:
		trees += 1 if r.resource_type == ResourceNode.Type.WOOD else 0
	check(trees == game.WOOD_COUNT, "les arbres des meutes comptent parmi les %d arbres (%d)" % [game.WOOD_COUNT, trees])
	var view: Vector2 = game.get_viewport().get_visible_rect().size
	var start := Rect2(game._town_center.position - view / 2.0, view)
	var hidden: bool = true
	for pack: BoarPack in packs:
		for b: Boar in pack.members:
			hidden = hidden and not start.has_point(b.position)
	check(hidden, "aucune meute n'est visible au début : on les découvre en explorant")
	check(game._narrator.chronicle.filter(func(e: Narrator.Entry) -> bool: return e.event == "sangliers_vus").is_empty(),
		"le narrateur n'en parle pas tant qu'on ne les a pas vues")

# --- Règle de placement des arbres ------------------------------------------
func _check_den_rule() -> void:
	var tc: Vector2i = game.TC_TILE
	var none: Array[Vector2i] = []
	var n: int = game.DEN_MIN_TC_DISTANCE
	check(not game.is_den_tile_allowed(tc + Vector2i(3, 0), none)
		and not game.is_den_tile_allowed(tc + Vector2i(n - 1, 1 - n), none)
		and game.is_den_tile_allowed(tc + Vector2i(n, 0), none)
		and game.is_den_tile_allowed(tc + Vector2i(2, -n), none),
		"une meute vit à %d tuiles au moins du cœur de la Maison commune (en carré)" % n)
	var other: Array[Vector2i] = [tc + Vector2i(10, 0)]
	check(not game.is_den_tile_allowed(tc + Vector2i(10, 3), other)
		and game.is_den_tile_allowed(tc + Vector2i(10, 5), other),
		"deux meutes sont à %d tuiles au moins l'une de l'autre" % int(game.DEN_SPACING))

# --- Les points d'errance ---------------------------------------------------
func _check_wander_spots() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var center: Vector2 = IsoUtils.tile_to_screen(10.0, 10.0)
	var ok: bool = true
	var widest: float = 0.0
	for i in 300:
		var p: Vector2 = Boar.random_spot(center, rng)
		var d: float = _tiles(p, center)
		widest = maxf(widest, d)
		ok = ok and d >= Boar.WANDER_MIN_TILES - 0.01 and d <= Boar.WANDER_TILES + 0.01
	check(ok and widest > Boar.WANDER_TILES * 0.9,
		"un sanglier se promène entre %s et %s tuile de son arbre, jamais sur le tronc"
		% [str(Boar.WANDER_MIN_TILES), str(Boar.WANDER_TILES)])
	var corner: Vector2 = IsoUtils.tile_to_screen(0.0, 0.0)
	var inside: bool = true
	for i in 100:
		var t: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(Boar.random_spot(corner, rng)))
		inside = inside and IsoUtils.in_bounds(t, Boar.MAP_SIZE)
	check(inside, "près du bord, il ne sort pas de la carte")

# --- Ils errent sans quitter leur coin ---------------------------------------
func _check_wandering() -> void:
	var starts: Dictionary = {}
	for pack: BoarPack in game.get_packs():
		for b: Boar in pack.members:
			starts[b] = b.position
	var widest: Array = [0.0]
	var moved: Array = [false]
	var t: float = 0.0
	# 20 s d'observation, prolongées jusqu'à 40 s tant qu'aucun n'a bougé
	# (leurs pauses sont tirées au hasard)
	while t < 20.0 or (t < 40.0 and not moved[0]):
		await get_tree().process_frame
		t += get_process_delta_time()
		for b: Boar in starts:
			widest[0] = maxf(widest[0], _tiles(b.position, b.home))
			moved[0] = moved[0] or b.position.distance_to(starts[b]) > 20.0
	check(moved[0], "en 20 à 40 s, les sangliers se sont promenés")
	check(widest[0] <= Boar.WANDER_TILES + 0.5,
		"sans quitter leur coin : %s tuile au plus de leur arbre" % str(snappedf(widest[0], 0.01)))

# --- Un sanglier ne bouscule pas un villageois ------------------------------
func _check_no_pushing() -> void:
	var v: Villager = game._villagers[0]
	v.move_to(v.position)
	await frames(2)
	var keep: Vector2 = v.position
	var boar: Boar = game.spawn_test_boar()
	boar.wander_pause_min = 600.0
	boar.wander_pause_max = 600.0
	boar._pause = 600.0
	boar.position = keep + Vector2(4, 2)
	boar.home = boar.position
	await wait_until(func() -> bool: return false, 1.0)
	check(not v.crowds_with(boar) and not boar.crowds_with(v) and v.crowds_with(game._villagers[1]),
		"l'écartement doux joue entre humains, ou entre animaux, pas entre les deux")
	check(v.position.distance_to(keep) < 2.0,
		"un sanglier collé à un villageois ne le pousse pas (%.1f px)" % v.position.distance_to(keep))
	boar.queue_free()
	await frames(1)

# --- Le narrateur présente la meute la première fois qu'on la voit ----------
func _check_first_sight() -> void:
	var pack: BoarPack = game.get_packs()[0]
	cam.position = pack.den.position
	var said: bool = await wait_until(func() -> bool:
		return game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "sangliers_vus"), 2.0)
	var entries: Array = game._narrator.chronicle.filter(func(e: Narrator.Entry) -> bool: return e.event == "sangliers_vus")
	check(said and game._packs_seen.has(pack) and entries[0].first and entries[0].article == "sanglier",
		"une meute apparaît à l'écran : le narrateur la présente, avec un lien vers l'article")
	# une autre meute peut être en vue en même temps : une ligne chacune
	check(entries.size() == game._packs_seen.size() and entries.slice(1).all(
		func(e: Narrator.Entry) -> bool: return not e.first and not e.shown),
		"une autre meute en vue en même temps : une ligne de plus dans la chronique, sans encadré")
	await shot("meute", pack.den.position, 1.5)
	var count: int = entries.size()
	await wait_until(func() -> bool: return false, 1.5)
	entries = game._narrator.chronicle.filter(func(e: Narrator.Entry) -> bool: return e.event == "sangliers_vus")
	# une autre meute peut entrer dans l'écran pendant l'attente : elle a sa ligne
	check(entries.size() >= count and entries.size() == game._packs_seen.size(), "il ne présente chaque meute qu'une fois")
	game._narrator_box.close()
	cam.position = game._town_center.position

# --- Un sanglier isolé (pour les tests) --------------------------------------
func _check_lone_boar() -> void:
	var boar: Boar = game.spawn_test_boar()
	check(boar.pack == null and boar.stats != null and boar.stats.class_id == "sanglier",
		"un sanglier isolé n'a pas de meute")
	boar.queue_free()
