extends "res://tests/test_story_duel.gd"

## Le mode Histoire, chapitre 2, quête 11 (#269) : « s'il te plaît », l'or de la
## ville contre de la pierre, et le départ pour Port-Héron.

func run() -> void:
	await _wake("sil_te_plait")
	await _check_please()
	await _check_departure()
	get_tree().paused = false  # l'écran « À suivre… » arrête le jeu
	SaveGame.delete()

func _check_please() -> void:
	var q: QuestPlease = guide.quest
	check(hero.level() == 4 and is_equal_approx(hero.health.max_hp, 130.0), "le chapitre 2 a rendu Ewen plus fort : niveau 4")
	check(await _play_to("Tu as sonné") and q.kevin != null, "sur le quai")
	await _pause(0.8)
	await _picture("quai")
	check(not game._villagers.any(func(h: Human) -> bool: return SkyIslet.holds(h.position)) and guide._sky_islet == null, "personne n'est resté sur l'îlot")
	check(await _play_to("S'il te plaît"), "il le dit")
	await _picture("sil_te_plait")
	await _end_scene()
	check(await _at_goal(func() -> bool: return guide.target() is Building and (guide.target() as Building).type_id == "marche"), "la flèche montre le marché")
	var gold: int = game._gold
	await _tap_hero((guide.target() as Building).position)
	check(hero._moving, "un tap : Ewen y va")
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return q.count() > 100, 60.0), "l'or contre de la pierre")
	await shot("marche", hero.position, 1.0)
	check(await wait_until(func() -> bool: return guide.in_scene(), 40.0) and q.count() == q.total() and game._gold < maxi(gold, 600), "six cents pierres (or : %d, puis %d)" % [gold, game._gold])
	Engine.time_scale = 1.0

func _check_departure() -> void:
	var q: QuestPlease = guide.quest
	check(await _play_to("Une forge s'est allumée") and q._glow != null, "au nord, une forge")
	await _picture("nord")
	await _end_scene()
	check(await _at_goal(func() -> bool: return guide.target() == guide._flag), "la bannière, près du navire")
	await _tap_hero(guide._flag.position)
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return guide.in_scene(), 40.0), "Ewen y arrive")
	Engine.time_scale = 1.0
	check(await _play_to("le mensonge"), "la sorcière")
	await _pause(0.8)
	await _picture("sorciere")
	check(await _play_to("Le rêve") and hero.get_boat() == q.ship and bao.is_aboard(), "à bord")
	await _picture("a_bord")
	check(await _play_to("Six voiles grises"), "les voiles")
	await _pause(1.5)
	await _picture("voiles")
	await _end_scene()
	check(await wait_until(func() -> bool: return game.game_over, 8.0) and guide.saved_index() == guide.steps.size(), "« À suivre… »")
	check(not hero.is_aboard() and SaveGame.exists(), "Ewen n'est pas perdu en mer")
	await frames(3)
	check(game.marine.selected.is_empty() and game.marine.panel.boats.is_empty(), "le navire de Kevin, retiré, n'est plus sélectionné")
