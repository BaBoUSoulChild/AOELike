extends "res://tests/test_story_kevin.gd"

## Le mode Histoire, chapitre 2, quêtes 3 et 4 (#269) : la digue posée d'un tap
## sur la plage, le camp de l'îlot, puis les six barques grises, Kevin devant
## le mur, Corentin oublié sur le sable et Bao qui rapporte la bannière.

func run() -> void:
	guide = game.tutorial as StoryGuide
	hero = guide.hero()
	await frames(3)
	bao = guide.puppy()
	_stand_on_the_square()
	await _check_plan()
	await _check_dike()
	await _check_islet()
	await _check_dawn()
	await _check_assault()
	await _check_wall()
	await _check_after()

func _stand_on_the_square() -> void:
	hero.stop()
	hero.position = IsoUtils.tile_to_screen(116.0, 137.0)
	bao._reappear()
	guide.index = guide.steps.find("digue")
	guide._enter_step()

func _end_scene() -> void:
	await wait_until(func() -> bool:
		guide.scene.tap()
		return not guide.scene.playing, 60.0)

func _check_plan() -> void:
	check(await _play_to("Un mur bas") and guide.scene.current_name() == "Tanguy", "Tanguy propose un mur bas")
	await _end_scene()
	var line: DikeLine = guide._line
	check(line.total() == 17 and line.built() == 0 and not line.is_laid(), "le tracé est à la craie (%d tuiles)" % line.total())
	check(line.tiles.all(func(t: Vector2i) -> bool: return not game.is_water_tile(t)), "tout entier sur la terre")
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() == line, 20.0), "la flèche le montre")
	await shot("trace", line.position, 0.75)

func _check_dike() -> void:
	var line: DikeLine = guide._line
	var stone: int = game._stone
	guide._select_hero()
	await frames(3)
	game._handle_tap(IsoUtils.tile_to_screen(110.0, 157.0))
	await frames(3)
	check(line.is_laid() and stone - game._stone == 510, "un tap pose toute la ligne (%d pierres)" % (stone - game._stone))
	check(game.dike_at(line.gate) is DikeGate, "et sa porte")
	var crew: int = game._villagers.filter(func(h: Human) -> bool: return h.get_build_target() is Dike).size()
	check(crew >= 7 and hero.get_build_target() is Dike, "Ewen, les artisans et des volontaires s'y mettent (%d)" % crew)
	# une partie reprise en plein chantier
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	check(int(d["histoire"]) == guide.steps.find("digue"), "la sauvegarde garde la quête")
	Engine.time_scale = 4.0
	check(await wait_until(func() -> bool: return line.built() >= 7, 60.0), "les tronçons montent (%d)" % line.built())
	await shot("chantier", line.position, 0.75)
	check(guide.get_text().contains("/ 17"), "le cadre compte les tronçons")
	check(guide._tides.visible and guide._tides.gone > 0.0, "les marées descendent")
	var began: float = guide._tides.gone
	check(await wait_until(func() -> bool: return guide.in_scene(), 120.0) and line.is_closed(), "la digue est fermée")
	print("marées passées : %.2f puis %.2f" % [began, guide._tides.gone])
	check(guide._chat == 4, "on a plaisanté au chantier (%d bulles)" % guide._chat)
	Engine.time_scale = 1.0

func _check_islet() -> void:
	check(await _play_to("Avec ma pierre") and guide.scene.current_name() == "Kevin", "sur l'îlot, Kevin regarde le mur")
	await wait_until(func() -> bool: return false, 1.5)
	check(game.view_rect(0.0).has_point(guide._camp.talkers[0].position), "la vue a traversé la mer")
	await shot("ilot", guide._camp.talkers[0].position, 1.0)
	for t: Extra in guide._camp.talkers + guide._camp.sentries:
		check(not game.is_water_at(t.position), "%s a les pieds au sec" % t.who)
	for s: Node2D in guide._camp.ships:
		check(game.is_water_at(s.position), "un navire au mouillage")
	await _end_scene()

func _check_dawn() -> void:
	check(await wait_until(func() -> bool: return guide.current() == "debarquement" and guide.in_scene(), 5.0), "« Deux coups de corne »")
	check(await _play_to("Personne devant"), "Nolwenn place les archers")
	await _end_scene()
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() == guide.army_button, 20.0) \
		and guide.army_button.text == "Prendre les archers", "la flèche montre « Prendre les archers »")
	guide.army_button.pressed.emit()
	await frames(3)
	check(game._selected_units.size() == 11 and game._selected_units.all(func(h: Human) -> bool: return h is Hero or h.class_id == "archer"),
		"Ewen et les dix archers (%d)" % game._selected_units.size())
	check(guide.target() == guide._flag, "puis la bannière")
	check(not guide._assault.started, "Kevin attend : on prend son temps")
	game._handle_tap(guide._flag.position)
	Engine.time_scale = 4.0
	check(await wait_until(func() -> bool: return guide._joined, 60.0), "Ewen y est, les barques partent")
	Engine.time_scale = 1.0

func _check_assault() -> void:
	var a: HeronAssault = guide._assault
	Engine.time_scale = 2.0
	check(await wait_until(func() -> bool: return a.boats.size() >= 2, 20.0), "les barques grises arrivent")
	check(SaveGame.capture(game)["marine"]["raids"].is_empty(), "elles ne s'enregistrent pas")
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() is WarShip, 15.0), "la flèche montre le navire de guerre")
	check(await wait_until(func() -> bool: return a._parties.size() > 0 or a.repulsed > 0, 60.0), "la première touche le sable, ou coule avant")
	await _check_fisher()
	await shot("assaut", a.beach() + Vector2(0.0, -60.0), 0.75)
	var south: Array = game._villagers.filter(func(h: Human) -> bool:
		return h.class_id == "archer" and not h.is_aboard() and IsoUtils.screen_to_tile(h.position).y > 157.5)
	var late: Callable = func() -> Array:
		return game._villagers.filter(func(h: Human) -> bool:
			return not h.is_aboard() and DikeLine.on_the_sand(IsoUtils.screen_to_tile(h.position))).map(func(h: Human) -> String:
				return "%s %s %s" % [h.first_name, h.class_id, IsoUtils.screen_to_tile(h.position)])
	# (le dernier rappelé passe encore la porte)
	check(await wait_until(func() -> bool: return late.call().is_empty(), 5.0), "plus aucun habitant sur le sable %s" % str(late.call()))
	check(south.is_empty(), "aucun archer ne passe devant le mur (%d)" % south.size())
	check(await wait_until(func() -> bool: return a.repulsed >= 1, 90.0), "une barque est repoussée")
	await shot("nage", a.beach(), 0.9)
	check(await wait_until(func() -> bool: return a._parties.values().any(func(p: Dictionary) -> bool: return p["pille"] >= 0.0), 60.0), "des lances passent par une brèche")
	await wait_until(func() -> bool: return a.stolen > 0, 1.0)
	await shot("breche", _beach() + Vector2(0.0, -110.0), 1.0)
	var t: float = a._time
	check(await wait_until(func() -> bool: return a.kevin_boat != null, 120.0), "trois repoussées : Kevin vient (%.0f s)" % a._time)
	print("première à %.0f s, Kevin part à %.0f s" % [t, a._time])
	check(await wait_until(func() -> bool: return a.kevin_is_here(), 60.0), "sa barque touche le sable sans une flèche")
	Engine.time_scale = 1.0

## Un pêcheur d'un autre quai qui coupe par la plage est renvoyé derrière le mur.
func _check_fisher() -> void:
	var bank: ResourceNode = null
	for r: Node in get_tree().get_nodes_in_group(ResourceNode.GROUP):
		if r is ResourceNode and r.fish and not r.is_depleted() and (bank == null or r.position.distance_to(_beach()) < bank.position.distance_to(_beach())):
			bank = r
	var fisher: Human = null
	for h: Human in game._villagers:
		if h.class_id == "villageois" and h.can_be_picked() and h.is_idle() and not h.is_aboard():
			fisher = h
			break
	check(bank != null and fisher != null, "un pêcheur et son banc")
	if bank == null or fisher == null:
		return
	fisher.position = IsoUtils.tile_to_screen(113.0, 158.5)
	fisher.go_collect(bank, game._town_center.get_deposit_position())
	check(await wait_until(func() -> bool: return not fisher._is_fishing(), 3.0), "il est rappelé")
	check(guide._fishers.any(func(f: Array) -> bool: return f[0] == fisher and f[1] == bank), "et retrouvera son banc")

func _beach() -> Vector2:
	return guide._assault.beach()

func _check_wall() -> void:
	var a: HeronAssault = guide._assault
	check(await wait_until(func() -> bool: return guide.in_scene(), 2.0) and a.nearest() == null, "plus personne ne tire")
	check(await _play_to("Qui a posé ces pierres"), "Kevin s'arrête au pied du mur")
	check(Boar.tile_distance(a.kevin.position, hero.position) < 3.2, "Ewen est de l'autre côté (%.1f)" % Boar.tile_distance(a.kevin.position, hero.position))
	check(bao.mood() == &"growl" and IsoUtils.screen_to_tile(bao.position).y < 157.0, "Bao grogne, à l'abri du mur")
	var smith: Human = guide._cast("tanguy")
	check(smith != null and Boar.tile_distance(smith.position, hero.position) < 4.0, "Tanguy est là")
	await shot("mur", a.kevin.position, 1.1)
	# un peu plus dur (demande du PO, 23/12) : les lances percent, et volent
	check(a.breaches > 0 and guide._line.built() == guide._line.total() - a.breaches, "les lances ont percé la digue (%d)" % a.breaches)
	check(a.stolen > 0 and a.stolen <= 5 * int(HeronAssault.value("butin", 0)), "et emporté de la pierre (%d)" % a.stolen)
	check(guide.scene.lines.any(func(l: Array) -> bool: return str(l[1]).contains("un trou")), "Kevin s'en vante")
	check(await _play_to("repli"), "Kevin fait sonner le repli")
	check(await _play_to("oublie"), "on a oublié quelqu'un")
	check(not a.kevin_is_here() and Extra.find(get_tree(), "corentin") == a.corentin, "Kevin est parti, Corentin reste")
	check(await _play_to("secours"), "Ewen va le chercher")
	check(await _play_to("une bannière"), "il plaisante encore")
	check(bao.has_stick() and Boar.tile_distance(hero.position, a.corentin.position) < 2.5, "Bao rapporte la bannière, Ewen est près de Corentin")
	await shot("banniere", a.corentin.position, 1.2)

var _sunk: int = 0

func _check_after() -> void:
	var assault: HeronAssault = guide._assault
	guide.step_done.connect(func(_i: int) -> void: _sunk = assault.repulsed, CONNECT_ONE_SHOT)
	await _end_scene()
	check(await wait_until(func() -> bool: return guide.current() == "porte_banniere", 8.0) and _sunk == 6, "six barques repoussées, la quête suivante commence (%d)" % _sunk)
	check(guide._corentin != null and guide._corentin.is_seated(), "Corentin attend, assis sur le sable")
	# les deux quêtes passées sans y toucher : la digue est là, et tout se range
	guide._dismiss_assault()
	guide.resume(guide.steps.find("debarquement"))
	await frames(3)
	check(guide.in_scene() and guide._line.is_closed(), "reprise au débarquement")
	guide.scene.skip()
	await frames(3)
	guide.skip()
	await frames(5)
	check(game.marine.raid_boats.is_empty() and guide._assault == null, "la quête passée, plus une barque")
	get_tree().paused = false
