extends "res://tests/test_story_kevin.gd"

## Le mode Histoire, chapitre 2, quêtes 5 à 8 (#269) : Corentin à l'hôpital,
## l'armée embarquée pour l'îlot aux pierres, un lieu à part, la ville pillée
## pendant ce temps, puis la cabane de la sorcière.

func wants_autosave() -> bool:
	return true

func _end_scene() -> void:
	await wait_until(func() -> bool:
		guide.scene.tap()
		return not guide.scene.playing, 60.0)

func _pause(seconds: float) -> void:
	await wait_until(func() -> bool: return false, seconds)

func _start(quest: String) -> void:
	guide.index = guide.steps.find(quest)
	guide._saved = -1
	guide._enter_step()

func run() -> void:
	guide = game.tutorial as StoryGuide
	hero = guide.hero()
	await frames(3)
	bao = guide.puppy()
	# la forge, que les quêtes d'avant ont bâtie
	guide._open_site()
	guide._site("forge").add_work(hero, INF, 1.0)
	await _check_bearer()
	await _check_hospital()
	await _check_sailing()
	await _check_islet()
	await _check_looted()
	await _check_witch()
	await _check_free()
	SaveGame.delete()

# --- Quête 5 --------------------------------------------------------------------------------
func _check_bearer() -> void:
	hero.stop()
	hero.position = IsoUtils.tile_to_screen(114.5, 153.0)
	bao._reappear()
	_start("porte_banniere")
	var q: QuestBearer = guide.quest
	check(q != null and q.him.is_seated() and q.him.who == "corentin", "une partie reprise : Corentin est assis sur le sable")
	check(bao.has_stick(), "Bao a pris sa bannière")
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() == q.him, 20.0), "la flèche le montre")
	await shot("sable", q.him.position, 1.0)
	guide._select_hero()
	await frames(2)
	game._handle_tap(q.him.position + Vector2(0.0, -30.0))
	await frames(2)
	check(hero._moving, "un tap sur lui : Ewen y va")
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return q.part == QuestBearer.Part.STREET, 20.0) and not q.him.is_seated(), "il se lève")
	check(guide.phase() == 1 and guide.target() is Hospital, "la flèche montre l'hôpital")
	game._handle_tap((guide.target() as Building).position)
	await frames(2)
	check(hero._moving, "un tap sur l'hôpital")
	await _pause(1.0)
	await shot("rue", hero.position, 1.1)
	check(q.him.position.distance_to(hero.position) < 90.0, "Corentin le suit de près (%d px)" % roundi(q.him.position.distance_to(hero.position)))
	check(await wait_until(func() -> bool: return guide.in_scene(), 40.0), "à l'hôpital, il parle")
	Engine.time_scale = 1.0

func _check_hospital() -> void:
	var q: QuestBearer = guide.quest
	check(await _play_to("Et trois"), "le troisième coup de corne")
	await _pause(0.6)
	await shot("hopital", q.him.position, 1.15)
	check(game.view_rect(0.0).has_point(q.him.position), "on voit Corentin")
	await _end_scene()
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() is ResourceNode, 20.0) \
		and (guide.target() as ResourceNode).berries, "la flèche montre les baies")
	guide._select_hero()
	await frames(2)
	game._handle_tap((guide.target() as Node2D).position)
	await frames(2)
	check(hero._gather_type == ResourceNode.Type.FOOD and guide.phase() == 2, "Ewen cueille")
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return q.part == QuestBearer.Part.BACK, 40.0), "les bras pleins, il s'arrête")
	check(guide.target() is Hospital, "la flèche revient sur l'hôpital")
	game._handle_tap((guide.target() as Building).position)
	check(await wait_until(func() -> bool: return q.part == QuestBearer.Part.CARE, 30.0) and hero.get_carry_amount() == 0, "il donne les baies")
	Engine.time_scale = 1.0
	await _pause(1.5)
	check(bao.clip() == &"sleep", "Bao s'endort à côté du vieux Héron")
	check(guide.get_text().contains("%"), "le cadre dit où en est le soin")
	await shot("soin", q.him.position, 1.3)
	check(await wait_until(func() -> bool: return guide.in_scene(), 15.0), "Corentin est guéri")
	check(await _play_to("sur les toits") and not q.him.is_seated(), "debout, il parle des chiens de chez lui")
	await _end_scene()
	check(await wait_until(func() -> bool: return guide.current() == "embarquement", 5.0), "la quête suivante")

# --- Quête 6 --------------------------------------------------------------------------------
func _check_sailing() -> void:
	check(await _play_to("bien trop lourde"), "voler la ville ? Elle est trop lourde")
	check(await _play_to("Il court vite") and Extra.find(get_tree(), "corentin") != null, "Corentin, guéri, vit en ville")
	await shot("port", hero.position, 1.0)
	await _end_scene()
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() == guide.army_button, 20.0), "« Prendre l'armée »")
	guide.army_button.pressed.emit()
	await frames(3)
	check(guide.target() == guide._flag, "puis la bannière du port")
	hero.position = IsoUtils.tile_to_screen(116.5, 150.0)
	game._handle_tap(guide._flag.position)
	await frames(2)
	Engine.time_scale = 3.0
	await _pause(1.0)
	await shot("quai", guide._flag.position, 0.7)
	var gone: Array = [false]
	game.leave_scene = func() -> void: gone[0] = true
	check(await wait_until(func() -> bool: return game.world_map.visible, 40.0), "au quai, la carte du monde s'ouvre")
	Engine.time_scale = 1.0
	var map: WorldMap = game.world_map
	check(map.chosen == "ilot" and map.party_size() >= 30 and not map._rows.visible, "l'îlot, avec toute l'armée (%d)" % map.party_size())
	check(guide.saved_index() == guide.steps.find("camp_vide"), "la quête y attend Ewen")
	await _picture("carte")
	map.travel_button.pressed.emit()
	check(await wait_until(func() -> bool: return gone[0], 8.0), "le navire y va")
	await _reopen()

func _picture(what: String) -> void:
	if shots_dir != "":
		await frames(2)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [shots_dir, (get_script() as Script).resource_path.get_file().get_basename(), what])

func _reopen() -> void:
	game.queue_free()
	await frames(3)
	await start_game()
	await frames(5)
	guide = game.tutorial as StoryGuide
	hero = guide.hero()
	bao = guide.puppy()

func _check_islet() -> void:
	check(StoryWorld.here == "ilot" and guide.current() == "camp_vide", "Ewen est sur l'îlot, la quête reprend")
	var isle: HeronIslet = guide.islet()
	check(isle.tents.size() == 4 and isle.guards.size() == 6, "quatre tentes, six gardes")
	var dry: Array = game._villagers.filter(func(h: Human) -> bool: return not game.is_water_tile(IsoUtils.round_tile(IsoUtils.screen_to_tile(h.position))))
	check(dry.size() == game._villagers.size() and dry.size() >= 31, "tout le monde a les pieds au sec (%d)" % dry.size())
	check(not game._town_center.is_visible_in_tree(), "pas de Maison commune ici")
	await _pause(1.0)
	await shot("ilot", IsoUtils.tile_to_screen(40, 42), 0.45)
	await shot("camp", IsoUtils.tile_to_screen(40, 39), 0.85)
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() == guide.army_button, 20.0), "« Prendre l'armée »")
	Engine.time_scale = 3.0
	for i in 4:
		guide.army_button.pressed.emit()
		await frames(3)
		var tent: Building = guide.target() as Building
		check(tent is HeronTent, "la flèche montre une tente")
		if tent == null:
			return
		game._handle_tap(tent.position)
		if i == 0:
			check(await wait_until(func() -> bool: return isle.fleeing, 30.0), "les gardes se sauvent")
			await _pause(1.0)
			await shot("fuite", IsoUtils.tile_to_screen(44, 40), 0.8)
		var from: float = Time.get_ticks_msec()
		check(await wait_until(func() -> bool: return tent.is_ruined(), 60.0), "elle tombe")
		print("tente %d : %.1f s de jeu" % [i, (Time.get_ticks_msec() - from) * 0.003])
	Engine.time_scale = 1.0
	check(await _play_to("Longs comme un homme") and guide.scene.current_name() == "Ewen", "des pierres toutes pareilles")
	await _pause(1.0)
	await shot("blocs", hero.position, 1.1)
	check(await _play_to("Une maquette"), "un petit mur devant des maisons")
	await _pause(1.0)
	await shot("maquette", hero.position, 1.4)
	check(await _play_to("Non. Non") and guide.islet().smoke != null, "de la fumée au-dessus de la ville")
	await _pause(0.6)
	await _picture("fumee")
	var gone: Array = [false]
	game.leave_scene = func() -> void: gone[0] = true
	await _end_scene()
	check(await wait_until(func() -> bool: return game.world_map.visible, 5.0) and game.world_map.chosen == "ville", "la carte ramène à la ville")
	check(game.world_map.party_size() == game._villagers.size() - 1, "personne ne reste sur l'îlot (%d)" % game.world_map.party_size())
	game.world_map.travel_button.pressed.emit()
	check(await wait_until(func() -> bool: return gone[0], 8.0), "retour en ville")
	await _reopen()

# --- Quête 7 --------------------------------------------------------------------------------
func _check_looted() -> void:
	check(StoryWorld.here == "ville" and guide.current() == "pillage", "la ville sans soldats")
	var q: QuestLooted = guide.quest
	check(q.burnt.size() == 3 and q.burnt.all(func(b: Building) -> bool: return b.are_flames_visible()), "trois bâtiments brûlent")
	check(q.burnt.map(func(b: Building) -> String: return b.type_id) == ["forge", "maison", "camp_mineur"], "la forge, une maison, le camp des mineurs")
	check(game._stone == 0 and game._metal == 0 and game._gold > 0, "plus de pierre ni de métal, mais tout l'or")
	check(not game._villagers.any(func(h: Human) -> bool: return h.first_name == "Tanguy" and h.class_id == "artisan"), "Tanguy n'est plus là")
	check(game.clock.is_night(), "il fait nuit")
	check(await _play_to("Prends un seau"), "Nolwenn a eu raison")
	await _pause(0.5)
	await shot("retour", hero.position, 0.9)
	await _end_scene()
	Engine.time_scale = 3.0
	for i in 3:
		check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() is Building, 20.0), "la flèche montre un feu")
		var b: Building = guide.target() as Building
		if b == null:
			return
		guide._select_hero()
		await frames(2)
		game._handle_tap(b.position)
		await frames(3)
		check(hero.get_repair_target() == b, "Ewen y va")
		if i == 0:
			await wait_until(func() -> bool: return hero.is_repairing(), 30.0)
			await _pause(1.5)
			await shot("seaux", b.position, 0.9)
			check(game._villagers.filter(func(h: Human) -> bool: return h.get_repair_target() == b).size() >= 5, "les habitants aussi")
			var saved: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
			check((saved["deja_dit"] as Array).has(QuestLooted.LOOTED), "la ville n'est pillée qu'une fois")
		var from: float = Time.get_ticks_msec()
		check(await wait_until(func() -> bool: return guide.in_scene(), 90.0) and q.count() == i + 1, "sauvé : %d sur 3" % (i + 1))
		print("feu %d : %.1f s de jeu" % [i, (Time.get_ticks_msec() - from) * 0.003])
		if i < 2:
			await _end_scene()
	Engine.time_scale = 1.0
	check(game._stone == 0, "la réserve de pierre reste vide toute la nuit (%d)" % game._stone)
	check(not q._miners.is_empty(), "les mineurs ont lâché la pioche")
	var parties: int = game._last_party.size()
	game.celebrate_village("un essai")
	check(game._last_party.size() == parties, "pas de fête pendant l'incendie")
	check(await _play_to("Une rue par hiver") and not game.clock.is_night(), "à l'aube, sur la digue, Corentin dit tout")
	await _pause(0.8)
	await _picture("aube")
	check(game.view_rect(0.0).has_point(hero.position) and Boar.tile_distance(hero.position, q._with_him.position) < 3.0, "Ewen est assis à côté de lui")
	await _end_scene()

# --- Quête 8 --------------------------------------------------------------------------------
func _check_witch() -> void:
	check(await wait_until(func() -> bool: return guide.current() == "sorciere", 5.0) and game.clock.is_night(), "la nuit suivante")
	check(game._villagers.any(func(h: Human) -> bool: return h._target_resource != null and h._target_resource.resource_type == ResourceNode.Type.STONE), "les mineurs ont repris la pioche")
	var hut: WitchCabin = guide.cabin()
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() == guide._flag, 20.0), "la bannière est devant la cabane")
	await shot("foret", hut.position, 0.7)
	guide._select_hero()
	await frames(2)
	game._handle_tap(guide._flag.position)
	await frames(2)
	Engine.time_scale = 4.0
	var from: float = Time.get_ticks_msec()
	check(await wait_until(func() -> bool: return guide.in_scene(), 60.0), "Ewen y arrive")
	print("marche : %.1f s de jeu" % ((Time.get_ticks_msec() - from) * 0.004))
	Engine.time_scale = 1.0
	check(await _play_to("la terre bâille") and guide.scene.current_name() == "La sorcière", "trois choses, une fausse")
	await _pause(0.8)
	await shot("sorciere", hut.position, 1.0)
	await _end_scene()
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.phase() == 1 and guide.target() == guide._flag, 20.0) \
		and guide._flag.position == guide.quest.spot("porte"), "puis la porte de la ville")
	guide._select_hero()
	await frames(2)
	game._handle_tap(guide._flag.position)
	Engine.time_scale = 4.0
	check(await wait_until(func() -> bool: return guide.in_scene(), 60.0), "en chemin, la terre tremble")
	Engine.time_scale = 1.0
	check(await _play_to("vers la mer") and bao.mood() == &"growl", "Bao grogne vers la mer")
	await _pause(0.6)
	await shot("grogne", bao.position, 1.2)
	await _end_scene()
	await wait_until(func() -> bool: return guide._glide_wait <= 0.0, 20.0)
	guide._select_hero()
	await frames(2)
	game._handle_tap(guide._flag.position)
	Engine.time_scale = 4.0
	check(await wait_until(func() -> bool: return guide.current() == "duel", 60.0), "la quête suivante")
	Engine.time_scale = 1.0

## L'histoire finie (les trois dernières quêtes passées : test_story_duel,
## test_story_vague et test_story_depart les jouent), la ville est libre : on
## peut retourner sur l'îlot, vide.
func _check_free() -> void:
	for i in 3:
		guide.scene.skip()
		await frames(3)
		guide.skip()
		await frames(3)
	check(game.game_over and guide.saved_index() == guide.steps.size(), "« À suivre… »")
	game.get_end_screen().continue_button.pressed.emit()
	await frames(3)
	check(game.can_travel(), "Ewen peut voyager")
	game.open_world_map()
	game.world_map.choose("ilot")
	check(game.world_map._rows.visible and game.world_map.party_size() == 0, "l'îlot est sur la carte ; cette fois, on choisit qui vient")
	var gone: Array = [false]
	game.leave_scene = func() -> void: gone[0] = true
	game.world_map.travel_button.pressed.emit()
	await wait_until(func() -> bool: return gone[0], 8.0)
	await _reopen()
	check(StoryWorld.here == "ilot" and guide.islet().tents.is_empty() and guide.islet().guards.is_empty(), "le camp est resté en ruine")
