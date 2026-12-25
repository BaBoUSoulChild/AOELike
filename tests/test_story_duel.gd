extends "res://tests/test_story_fumee.gd"

## Le mode Histoire, chapitre 2, quête 9 (#269) : le navire de guerre, les deux
## gardes de l'îlot, le duel avec Kevin, et la mer qui se retire.

func run() -> void:
	await _wake("duel")
	_check_words()
	await _check_ship()
	await _check_guards()
	await _check_duel()

## La ville après la nuit du pillage : la digue est bâtie, Tanguy n'est plus là.
func _wake(quest: String) -> void:
	guide = game.tutorial as StoryGuide
	hero = guide.hero()
	await frames(3)
	bao = guide.puppy()
	guide._draw_line()
	guide._line.finish()
	var smith: Human = guide._cast("tanguy")
	game._villagers.erase(smith)
	smith.queue_free()
	guide.mark(QuestLooted.LOOTED)
	guide.mark(QuestIslet.TAKEN)
	# l'équipage tiré au sort peut compter une Nolwenn : c'est elle, alors
	for b: Boat in game.marine.boats:
		if b is WarShip and not b.passengers.is_empty():
			b.passengers[0].first_name = "Nolwenn"
			b.passengers[0].female = true
	_start(quest)

func _check_words() -> void:
	var long: Array = []
	var words: int = 0
	for quest: String in ["duel", "digue_ronde", "sil_te_plait"]:
		for key: String in guide.texts().get_section_keys(quest):
			if key.begins_with("scene_"):
				for line: Array in guide.texts().get_value(quest, key):
					if line[0] != StoryScene.STAGE and line[0] != "narrateur":
						words += 1
						if str(line[1]).length() > 60 or not ResourceLoader.exists(Art.path("ui", StoryScene.PORTRAIT % line[0])):
							long.append(line[1])
	check(words >= 90 and long.is_empty(), "%d répliques, courtes, chacune avec son portrait %s" % [words, long])

func _at_goal(what: Callable, seconds: float = 25.0) -> bool:
	return await wait_until(func() -> bool: return not guide.in_scene() and guide._glide_wait <= 0.0 and what.call(), seconds)

func _tap_hero(at: Vector2) -> void:
	guide._select_hero()
	await frames(2)
	game._handle_tap(at)
	await frames(2)

func _check_ship() -> void:
	var q: QuestDuel = guide.quest
	check(q != null and q.ship != null and q.ship.passengers.size() == 3 \
		and q.ship.passengers.all(func(h: Human) -> bool: return h.class_id == "soldat"), "le navire de guerre attend, trois soldats à bord")
	check(await _play_to("Contre quarante lances"), "Nolwenn s'inquiète")
	await _pause(1.0)
	await shot("port", hero.position, 1.0)
	check(Boar.tile_distance(hero.position, guide.corentin().position) < 4.0, "Corentin est là aussi")
	check(await _play_to("pas dans l'eau") and bao.mood() == &"growl", "Bao grogne contre la mer")
	await _end_scene()
	check(await _at_goal(func() -> bool: return guide.target() == q.ship), "la flèche montre le navire")
	await _tap_hero(q.ship.position + Vector2(0.0, -30.0))
	check(hero.get_boat_target() == q.ship, "un tap : Ewen va monter à bord")
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return q.aboard(), 30.0) and bao.is_aboard(), "à bord, avec Bao")

func _check_guards() -> void:
	var q: QuestDuel = guide.quest
	for i in 2:
		check(await _at_goal(func() -> bool: return guide.target() is HeronBoat or guide.target() == q.ship), "un navire gris à écarter")
		game.marine.select([q.ship] as Array[Boat])
		await frames(2)
		var foe: HeronBoat = guide.target() as HeronBoat
		check(foe != null and not foe.landed_here, "la flèche le montre, équipage à bord")
		if foe == null:
			return
		game._handle_tap(foe.position + Vector2(0.0, -20.0))
		var from: float = Time.get_ticks_msec()
		await _pause(1.6)
		if i == 0:
			await shot("gardes", foe.position, 0.8)
		check(await wait_until(func() -> bool: return q.struck == i + 1, 60.0) and foe.leaving, "à la moitié, il amène sa voile (%.0f s de jeu)" % ((Time.get_ticks_msec() - from) * 0.003))
	check(await _at_goal(func() -> bool: return guide.phase() == 2 and guide.target() in [guide._flag, q.ship]), "puis la bannière, sur l'îlot")
	game.marine.select([q.ship] as Array[Boat])
	await frames(2)
	check(guide.target() == guide._flag, "le navire choisi, la flèche montre la bannière")
	game._handle_tap(guide._flag.position)
	check(await wait_until(func() -> bool: return guide.in_scene(), 60.0) and not hero.is_aboard(), "Ewen débarque")
	Engine.time_scale = 1.0

func _check_duel() -> void:
	var q: QuestDuel = guide.quest
	var isle: SkyIslet = guide.sky_islet()
	check(SkyIslet.holds(hero.position) and isle.soldiers().size() == 3, "sur l'îlot, avec ses trois soldats")
	check(await _play_to("Leur soufflet") and guide._cast("tanguy") == isle.tanguy and isle.tanguy != null, "Tanguy est là, en vrai")
	await _pause(1.2)
	await _picture("camp")
	check(await _play_to("Prends son épée"), "le guide s'avance")
	await _pause(1.0)
	await _picture("guide")
	check(await _play_to("mille pierres"), "un duel")
	await _end_scene()
	check(await _at_goal(func() -> bool: return guide.target() == isle.kevin), "la flèche montre Kevin")
	await _tap_hero(isle.kevin.position + Vector2(0.0, -30.0))
	check(q.part() == QuestDuel.Part.FIGHT, "un tap : le duel commence")
	var from: float = Time.get_ticks_msec()
	await _pause(4.0)
	await shot("duel", isle.kevin.position, 1.4)
	await _tap_hero(hero.position + IsoUtils.tile_to_screen(-1.0, 2.0))
	check(await wait_until(func() -> bool: return guide.in_scene(), 40.0), "au milieu, on se parle")
	print("première moitié : %.1f s de jeu" % ((Time.get_ticks_msec() - from) * 0.001))
	check(Boar.tile_distance(hero.position, isle.kevin.position) < 2.6, "on ne quitte pas un duel")
	check(await _play_to("Deux portes fermées"), "deux villes, deux portes fermées")
	await _pause(0.5)
	await _picture("tourne")
	await _end_scene()
	from = Time.get_ticks_msec()
	check(await wait_until(func() -> bool: return guide.in_scene(), 40.0) and absf(q.life / float(q.value("duel_pv")) - 0.45) < 0.08, "Kevin à la moitié de sa vie")
	print("seconde moitié : %.1f s de jeu" % ((Time.get_ticks_msec() - from) * 0.001))
	check(await _play_to("Ton chien ne grogne plus") and bao.mood() == &"bark", "Bao aboie vers la mer")
	check(await _play_to("la marée") and game.get_tsunamis().size() == 1, "la mer s'est retirée")
	await _pause(0.8)
	await _picture("mer_partie")
	check(isle.chest == null and isle.hood == null and guide.has_mark(SkyIslet.STOLEN), "le guide est parti avec les six lames")
	check(q.ship.aground, "le navire est sur le sable")
	await _end_scene()
	check(await wait_until(func() -> bool: return guide.current() == "digue_ronde", 5.0), "la quête suivante")
