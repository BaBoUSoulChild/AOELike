extends "res://tests/base_test.gd"

## Le monde vivant (#51) : ciel et vent, oiseaux, petite faune (lapins,
## cerfs, papillons), détails vivants, interrupteur « Ambiance ».

func wants_ambience() -> bool:
	return true

func wants_small_game() -> bool:
	return true

func run() -> void:
	game.clock.running = false
	await _check_sky()
	await _check_birds()
	await _check_butterflies()
	await _check_small_game()
	await _check_hunt()
	await _check_details()
	await _check_switch()

func _amb() -> Ambience:
	return game._ambience

func _check_sky() -> void:
	var a: Ambience = _amb()
	check(a.is_on() and a.shadow_count() >= 3 and a.cloud_count() >= 2,
		"ombres de nuages (%d) et petits nuages (%d) au-dessus de la carte" % [a.shadow_count(), a.cloud_count()])
	var before: Vector2 = a.first_shadow_position()
	await wait_until(func() -> bool: return a.first_shadow_position().distance_to(before) > 10.0, 3.0)
	check(a.first_shadow_position().distance_to(before) > 10.0, "les ombres glissent lentement sur le sol")
	cam.zoom = Vector2(0.7, 0.7)
	await frames(2)
	var far: float = a.cloud_alpha()
	cam.zoom = Vector2(2.0, 2.0)
	await frames(2)
	check(far > 0.3 and a.cloud_alpha() < 0.01, "les nuages deviennent transparents quand on zoome (%.2f puis %.2f)" % [far, a.cloud_alpha()])
	cam.zoom = Vector2.ONE
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, game._town_center.position)
	var tree2: ResourceNode = null
	for n: ResourceNode in game._resource_nodes:
		if n.resource_type == ResourceNode.Type.WOOD and n != tree:
			tree2 = n
	# seuls les arbres à l'écran bougent (#130) : la vue se pose sur l'arbre
	var cam_before: Vector2 = cam.position
	cam.position = tree.position
	# le balancement passe par zéro : on attend un instant où il se voit
	var swaying := func() -> bool:
		return absf(tree.get_sway()) > 0.0001 and not is_equal_approx(tree.get_sway(), tree2.get_sway())
	await wait_until(swaying, 2.0)
	check(swaying.call(), "le feuillage se balance, chaque arbre à son rythme")
	cam.position = cam_before
	check(a.tuft_count() >= 20, "des touffes d'herbe sur la carte (%d)" % a.tuft_count())
	a.start_gust()
	var gust: bool = await wait_until(func() -> bool: return a.is_gusting(), 1.0)
	var waved: bool = await wait_until(func() -> bool:
		for t: Sprite2D in a._tufts:
			if absf(t.skew) > 0.2:
				return true
		return false, 15.0)
	check(gust and waved, "une rafale traverse la carte : l'herbe ondule à son passage")

func _check_birds() -> void:
	var a: Ambience = _amb()
	var n0: int = a.flying_count()
	a.spawn_flock()
	check(a.flying_count() >= n0 + 3, "un petit groupe d'oiseaux traverse la carte (%d)" % (a.flying_count() - n0))
	var b: Ambience.Bird = a._birds[-1]
	var p0: Vector2 = b.pos
	await frames(10)
	check(b.pos.distance_to(p0) > 5.0 and b.shadow.position == b.pos and b.sprite.position.y < b.pos.y - 100.0,
		"ils volent, en battant des ailes, avec leur ombre au sol")
	# oiseau posé sur un arbre loin des villageois
	var tree: ResourceNode = _far_tree()
	a.perch_now(tree)
	check(a.is_perched_on(tree), "un oiseau se pose sur un arbre")
	var v: Human = game._villagers[0]
	# un oiseau du vol peut quitter la carte au même moment : on cherche le nouveau
	var before: Array = a._birds.duplicate()
	v.position = tree.position + Vector2(60, 30)
	await wait_until(func() -> bool: return not a.is_perched_on(tree), 1.0)
	var took_off: bool = a._birds.any(func(bird: Ambience.Bird) -> bool: return not before.has(bird))
	check(not a.is_perched_on(tree) and took_off, "un villageois approche : l'oiseau s'envole")
	v.position = game._town_center.position + Vector2(120, 60)
	var tree2: ResourceNode = _far_tree(tree)
	a.perch_now(tree2)
	v.position = tree2.position + Vector2(400, 0)
	await frames(2)
	tree2.collect(1)
	tree2._show_cut_stage()
	await wait_until(func() -> bool: return not a.is_perched_on(tree2), 1.0)
	check(not a.is_perched_on(tree2), "on coupe son arbre : il s'envole aussi")
	# un arbre tranquille au hasard : jamais une souche, jamais près de quelqu'un
	var calm: bool = true
	for i in 200:
		var t: ResourceNode = a._calm_tree(a._trees)
		calm = calm and t != null and not t.is_depleted() and not a._human_near(t.position)
	check(calm, "l'oiseau choisit toujours un arbre debout et tranquille")
	var taken: Array[ResourceNode] = [a._calm_tree(a._trees)]
	a.perch_now(taken[0])
	check(a._calm_tree(taken) == null, "un seul arbre, déjà pris : il ne se pose pas")
	v.position = game._town_center.position + Vector2(120, 60)

func _far_tree(other: ResourceNode = null) -> ResourceNode:
	var best: ResourceNode = null
	for n: ResourceNode in game._resource_nodes:
		if n.resource_type != ResourceNode.Type.WOOD or n == other or n.is_depleted():
			continue
		# pas au bord : un oiseau qui s'envole de là quitte aussitôt la carte
		var t: Vector2 = IsoUtils.screen_to_tile(n.position)
		if minf(t.x, t.y) < 4.0 or maxf(t.x - game.MAP_W, t.y - game.MAP_H) > -5.0:
			continue
		if best == null or n.position.distance_to(game._town_center.position) > best.position.distance_to(game._town_center.position):
			best = n
	return best

func _check_butterflies() -> void:
	var a: Ambience = _amb()
	await frames(2)
	check(a.butterflies_shown() > 0, "le jour, des papillons volettent (%d)" % a.butterflies_shown())
	game.clock.skip_to(0.8)
	await frames(2)
	check(a.butterflies_shown() == 0, "la nuit, plus de papillons")
	game.clock.skip_to(0.2)
	await frames(2)
	var clickable: bool = false
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		clickable = clickable or node is Ambience.Butterflies
	check(not clickable, "les papillons ne se cliquent pas (ce ne sont pas des personnages)")

func _check_small_game() -> void:
	var animals: Array[SmallGame] = game.get_small_game()
	var rabbits: int = 0
	var deer: int = 0
	for an: SmallGame in animals:
		rabbits += 1 if an is Rabbit else 0
		deer += 1 if an is Deer else 0
	check(rabbits == game.RABBIT_COUNT and deer == game.DEER_COUNT, "%d lapins et %d cerfs sur la carte" % [rabbits, deer])
	var far_ok: bool = true
	for an: SmallGame in animals:
		far_ok = far_ok and Boar.tile_distance(an.home, game._town_center.position) >= game.GAME_MIN_TC_DISTANCE - 0.5
	check(far_ok, "ils apparaissent loin du village")
	var r: SmallGame = _first(Rabbit)
	check(r.move_speed >= 3.85 and r.move_speed <= 4.75, "le lapin court à 4,3 m/s (±10 %%) : %.2f" % r.move_speed)
	check(not r.crowds_with(game._villagers[0]), "les animaux ne bloquent pas les villageois")
	# fuite : environ 3 tuiles, puis il broute
	var v: Human = game._villagers[0]
	r.stop()
	r._calm_left = 0.0
	r.position = game._tile_to_screen(12, 12)
	r.home = r.position
	await frames(1)
	var start: Vector2 = r.position
	v.position = r.position + Vector2(60, 0)
	await wait_until(func() -> bool: return r.is_fleeing(), 1.5)
	check(r.is_fleeing(), "un humain approche : le lapin s'enfuit")
	await wait_until(func() -> bool: return not r._moving, 4.0)
	var gone: float = Boar.tile_distance(start, r.position)
	check(not r._moving and gone >= 2.6 and gone <= 3.4, "il ne fuit que sur environ 3 tuiles (%.1f), puis s'arrête pour brouter" % gone)
	v.position = game._town_center.position + Vector2(120, 60)

func _first(kind: Variant) -> SmallGame:
	for an: SmallGame in game.get_small_game():
		if is_instance_of(an, kind) and not an.is_dead():
			return an
	return null

func _check_hunt() -> void:
	var v: Human = game._villagers[0]
	# une vraie chasse : le lapin fuit à chaque coup, mais s'arrête vite
	var prey: SmallGame = _first(Rabbit)
	prey.stop()
	prey._calm_left = 0.0
	prey.position = game._tile_to_screen(12, 12)
	prey.home = prey.position
	v.position = prey.position + Vector2(150, 40)
	v.attack(prey)
	var prey_id: int = prey.get_instance_id()
	Engine.time_scale = 4.0
	var caught: bool = await wait_until(func() -> bool:
		return not is_instance_id_valid(prey_id) or (instance_from_id(prey_id) as SmallGame).is_dead(), 90.0)
	Engine.time_scale = 1.0
	check(caught, "un villageois chasse un lapin : le lapin fuit, s'arrête, et le chasseur finit par l'attraper")
	await frames(30)
	# le cerf, plus rapide que le chasseur, visé de loin (recette du sprint 12)
	var deer: SmallGame = _first(Deer)
	deer.stop()
	deer._calm_left = 0.0
	deer.position = game._tile_to_screen(14, 6)
	deer.home = deer.position
	v.position = game._tile_to_screen(10, 6)
	v.attack(deer)
	var deer_id: int = deer.get_instance_id()
	Engine.time_scale = 4.0
	var got_deer: bool = await wait_until(func() -> bool:
		return not is_instance_id_valid(deer_id) or (instance_from_id(deer_id) as SmallGame).is_dead(), 150.0)
	Engine.time_scale = 1.0
	check(got_deer, "un cerf visé à 4 tuiles : le chasseur le suit malgré ses fuites, jusqu'à l'abattre")
	await frames(30)
	for kind: Variant in [Rabbit, Deer]:
		var an: SmallGame = _first(kind)
		var food: int = an.carcass_food()
		an.stop()
		# seul à cet endroit : un animal de sa harde peut être pile au même point
		for other: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
			if other != an and other is Unit and (other as Unit).hit_test(an.position + Vector2(0, -8)):
				(other as Unit).position += Vector2(0, 200)
		v.position = an.position + Vector2(40, 0)
		var picked: Unit = game._hostile_unit_at(an.position + Vector2(0, -8))
		an.health.take_damage(9999.0, v)
		var pos: Vector2 = an.position
		var id: int = an.get_instance_id()
		await wait_until(func() -> bool: return not is_instance_id_valid(id), 3.0)
		var carcass: ResourceNode = null
		for n: ResourceNode in game._resource_nodes:
			if n.resource_type == ResourceNode.Type.FOOD and n.position == pos:
				carcass = n
		var name: String = "lapin" if kind == Rabbit else "cerf"
		check(picked == an, "on peut viser le %s (clic droit pour l'attaquer)" % name)
		check(carcass != null and carcass.quantity == food and food == (25 if kind == Rabbit else 80),
			"tué, le %s laisse une carcasse de %d de nourriture" % [name, food])
	var said: bool = false
	for e: Narrator.Entry in game._narrator.chronicle:
		said = said or e.event == "gibier_abattu"
	check(said, "le narrateur explique la chasse")
	v.position = game._town_center.position + Vector2(120, 60)

func _check_details() -> void:
	var a: Ambience = _amb()
	await wait_until(func() -> bool: return a.air_puffs().count() > 0, 3.0)
	check(a.air_puffs().count() > 0, "de la fumée monte de la Maison commune")
	var v: Human = game._villagers[1]
	v.move_to(v.position + Vector2(400, 0))
	var dust: bool = await wait_until(func() -> bool: return a.ground_puffs().count() > 0, 3.0)
	check(dust, "un peu de poussière sous les pieds de qui marche")
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, game._town_center.position)
	var before: int = a.air_puffs().count()
	a.on_strike(tree)
	check(a.air_puffs().count() >= before + 3, "des copeaux de bois à chaque coup de hache")
	var gold: ResourceNode = nearest_resource(ResourceNode.Type.GOLD, game._town_center.position)
	before = a.air_puffs().count()
	a.on_strike(gold)
	check(a.air_puffs().count() >= before + 3, "des éclats sur les rochers d'or")
	var glint: bool = false
	var leaf: bool = false
	for i in 400:
		await frames(1)
		for p: Puffs.Puff in a.air_puffs()._puffs:
			glint = glint or p.texture == Ambience.TEX_GLINT
			leaf = leaf or p.texture == Ambience.TEX_LEAF
		if glint and leaf:
			break
	check(glint, "l'or scintille de temps en temps")
	check(leaf, "des feuilles tombent des arbres")
	await shot("monde_vivant", game._town_center.position, 1.0)

func _check_switch() -> void:
	var a: Ambience = _amb()
	var menu: GameMenu = game._game_menu
	var keep_on: bool = Settings.ambience
	var keep_level: Settings.Intensity = Settings.intensity
	menu.open()
	menu.ambience_check.button_pressed = false
	await frames(3)
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, game._town_center.position)
	check(not a.is_on() and a.shadow_count() == 0 and a.flying_count() == 0 and a.air_puffs().count() == 0
		and tree.get_sway() == 0.0, "« Ambiance » coupée dans le menu : le décor ne bouge plus")
	menu.ambience_check.button_pressed = true
	menu.intensity_choice.select(Settings.Intensity.HIGH)
	menu.intensity_choice.item_selected.emit(Settings.Intensity.HIGH)
	await frames(2)
	var high: int = a.shadow_count()
	menu.intensity_choice.item_selected.emit(Settings.Intensity.LOW)
	await frames(2)
	check(a.is_on() and high > a.shadow_count(), "l'intensité dose le décor (%d ombres en forte, %d en discrète)" % [high, a.shadow_count()])
	Settings.set_ambience(keep_on)
	Settings.set_intensity(keep_level)
	menu.close()
