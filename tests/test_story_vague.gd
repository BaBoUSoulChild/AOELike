extends "res://tests/test_story_duel.gd"

## Le mode Histoire, chapitre 2, quête 10 (#269) : la digue en rond, les trois
## coups de corne, et la vague qui passe autour.

func run() -> void:
	await _wake("digue_ronde")
	await _check_ring()
	await _check_wave()

func _check_ring() -> void:
	var q: QuestRing = guide.quest
	check(SkyIslet.holds(hero.position) and guide.sky_islet().soldiers().size() == 3, "Ewen et ses soldats sont sur l'îlot")
	check(await _play_to("Une digue en rond, ça") and q.total() == 24, "vingt-quatre tronçons")
	await _pause(0.5)
	await _picture("pierre")
	await _end_scene()
	check(await _at_goal(func() -> bool: return guide.target() == q.line), "le tracé, au sol")
	await _tap_hero(IsoUtils.tile_to_screen(124.0, 185.0))
	check(q.line.is_laid() and hero.get_build_target() != null and guide.sky_islet().blocks.is_empty(), "un tap : les blocs sont posés")
	Engine.time_scale = 3.0
	var from: float = Time.get_ticks_msec()
	await _pause(2.5)
	await shot("chantier", SkyIslet.spot("milieu"), 0.85)
	check(guide.get_text().contains("secondes") and not guide.get_text().contains("{"), "le cadre compte : %s" % guide.get_text().replace("\n", " "))
	check(await wait_until(func() -> bool: return guide.in_scene(), 80.0) and q.count() >= 8, "en plein chantier, Kevin parle")
	Engine.time_scale = 1.0
	var builder: Human = q._crew[2]
	var stood: Vector2 = builder.position
	builder.position = _on_the_wall(q.line)
	check(q.stays_out(builder) and not q._crew.any(func(h: Human) -> bool: return h.first_name == "Nolwenn"), "un bâtisseur debout sur le mur reste à l'ouvrage, et Nolwenn est en ville")
	builder.position = stood
	check(await _play_to("pas sonné"), "il n'avait pas sonné")
	check(await _play_to("Trois coups") and guide.scene.current_name() == "Corentin", "en ville, on entend la corne")
	await _pause(1.2)
	await _picture("ville")
	check(await _play_to("la porte de la digue"), "Nolwenn sonne l'alarme")
	await _end_scene()
	check(game.alarm_on and not hero.alarmed and not q._crew.any(func(h: Human) -> bool: return h.alarmed), "la ville à l'abri ; sur l'îlot, on bâtit")
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return guide.in_scene(), 90.0) and q.line.is_closed(), "la digue est fermée")
	print("chantier : %.1f s de jeu, reste %d s" % [(Time.get_ticks_msec() - from) * 0.003, q.seconds_left()])
	Engine.time_scale = 1.0

func _check_wave() -> void:
	var q: QuestRing = guide.quest
	var hp: float = hero.health.hp
	check(await wait_until(func() -> bool: return q._wave.phase != Tsunami.Phase.SIGNS, 15.0), "la vague arrive")
	await _pause(3.0)
	await _picture("vague")
	check(await wait_until(func() -> bool: return guide.scene.lines[guide.scene.at][1] == "ville_tient", 10.0), "la ville")
	await _pause(2.4)
	await _picture("ville_tient")
	var beach: Array = DikeLine.path_tiles()
	check(beach.all(func(t: Vector2i) -> bool: return game.dike_at(t) == null or game.dike_at(t).holds_water()), "la digue de la plage tient")
	check(await _play_to("assis sur mes bottes") and bao.position.distance_to(guide.sky_islet().kevin.position) < 40.0 and bao.mood() == &"growl", "Bao grogne, sur ses bottes")
	await _pause(0.8)
	await _picture("bottes")
	check(q.count() == 24 and hero.health.hp >= hp, "la digue en rond tient, personne n'est touché")
	var inside: int = 0
	for x in range(122, 127):
		for y in range(180, 185):
			inside += 1 if q._wave.flooded.has(Vector2i(x, y)) else 0
	check(inside == 0 and q._wave.flooded.has(Vector2i(124, 186)), "l'eau passe autour, pas dedans (%d)" % inside)
	await _end_scene()
	check(await wait_until(func() -> bool: return guide.current() == "sil_te_plait", 5.0) and not game.alarm_on, "la quête suivante")

func _on_the_wall(line: DikeLine) -> Vector2:
	for t: Vector2i in line.tiles:
		if game.dike_at(t) != null and game.dike_at(t).built:
			return IsoUtils.tile_to_screen(t.x, t.y)
	return line.position
