extends "res://tests/base_test.gd"

## Le tutoriel « Apprendre à jouer » (#149) : les six étapes se valident
## d'elles-mêmes, dans l'ordre, quand l'action est faite ; chaque étape a sa
## consigne, sa progression (« 3 / 6 ») et ce qu'il faut toucher ; le
## narrateur ne parle que de l'étape en cours ; à la fin, l'écran de fin.

func wants_mode() -> String:
	return "tutoriel"

## Les baies de la première étape.
func wants_berries() -> bool:
	return true

var tc: TownCenter
var tuto: Tutorial

func run() -> void:
	tc = game._town_center
	tuto = game.tutorial
	_check_start()
	await _check_berries()
	await _check_villager()
	await _check_wood()
	await _check_house()
	await _check_barracks()
	await _check_soldier()
	_check_narrator_quiet()
	_check_texts()
	_check_replay()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _step_is(n: int, id: String) -> bool:
	return await wait_until(func() -> bool: return tuto.current() == id, 5.0) \
		and tuto.get_progress() == "%d / 6" % n

func _select(v: Human) -> void:
	game._select_unit(v)
	game._on_villager_selected(v)

func _villager(i: int) -> Human:
	return game._villagers[i]

## Un bâtiment terminé, comme si les villageois l'avaient bâti.
func _build(type_id: String) -> Building:
	var tile: Vector2i = free_site(type_id, game.TC_TILE + Vector2i(6, 6))
	var b: Building = game.place_building(type_id, tile)
	check(b != null, "%s : chantier posé" % type_id)
	await frames(2)
	check(tuto.current() == type_id, "un chantier ne valide pas l'étape")
	b.add_work(null, b.work_needed, 1.0)
	game._on_building_completed(b, _villager(0))
	return b

# --- Le départ ----------------------------------------------------------------------
func _check_start() -> void:
	check(game.mode == "tutoriel" and tuto != null and tuto.active and tuto.visible, "le tutoriel démarre")
	check(Tutorial.step_ids() == ["baies", "villageois", "bois", "maison", "caserne", "soldat"], "six étapes, dans l'ordre du ticket")
	check(tuto.get_progress() == "1 / 6" and tuto.get_title() == "Cueillir des baies", "étape 1 / 6 : cueillir des baies")
	check(tuto.get_text().contains("buisson de baies"), "une phrase courte dit quoi faire")
	check(game.raids == null and not game._goal_label.visible, "ni vagues ni objectif pendant le tutoriel")
	check(game._gold == Carte.starting_stock("or") + Tutorial.bonus_gold() and Tutorial.bonus_gold() == 70,
		"70 or en plus : la caserne et le soldat sans aller miner")
	check(game._wood == Carte.starting_stock("bois") + Tutorial.bonus_wood() and Tutorial.bonus_wood() == 100,
		"100 bois en plus : la maison et la caserne sans attendre (#169)")
	check(is_equal_approx(Tutorial.build_factor(), 3.0), "les chantiers vont trois fois plus vite (#169)")
	check(game._toasts.max_visible == ToastStack.MAX_VISIBLE_TUTORIAL and ToastStack.MAX_VISIBLE_TUTORIAL == 3,
		"au plus 3 toasts pendant le tutoriel (#170)")
	check(_told("debut") == null and _told("tutoriel_baies") != null, "le narrateur présente l'étape, pas le mot d'accueil habituel")
	check(tuto.skip_button.visible and tuto.quit_button.visible, "« Passer l'étape » et « Quitter le tutoriel » toujours là")
	var r: Rect2 = tuto._panel.get_global_rect()
	var view: Vector2 = game.get_viewport().get_visible_rect().size
	check(r.end.x <= view.x and r.position.x > view.x * 0.5 and r.position.y >= game._clock_display.get_global_rect().end.y,
		"le cadre est en haut à droite, sous l'horloge, loin de la fiche et du menu « Construire » (%s, horloge %s)" % [r, game._clock_display.get_global_rect()])
	check(game._toasts.offset_top >= r.end.y, "les toasts passent sous le cadre")
	# recette : des lapins arrivaient par le bord de la carte, la nuit venue
	var animals: int = game.wildlife_renewal.count()
	for i in 20:
		game.clock.night.emit()
	check(game.wildlife_renewal.count() == animals and game._toasts.find_toast("Des lapins arrivent par le bord de la carte") == null,
		"vingt nuits, aucun animal n'arrive pendant le tutoriel")

# --- 1. Les baies ----------------------------------------------------------------------
func _check_berries() -> void:
	game._encyclopedia_button.pressed.emit()
	await frames(2)
	check(not tuto.visible, "l'encyclopédie ouverte : le cadre s'efface")
	game._encyclopedia.close()
	await frames(2)
	check(tuto.visible and tuto.active, "refermée, il revient")
	game._deselect_all()
	await frames(2)
	check(tuto.target() is Human, "rien de sélectionné : la flèche montre un villageois")
	await frames(3)
	var r: Rect2 = game._toasts.yield_rect
	check(r.has_area() and r.has_point(tuto.pointer.tip - Vector2(0.0, 4.0)),
		"la flèche sur la carte : les toasts qu'elle traverse s'effacent (#170, %s)" % r)
	var v: Human = _villager(0)
	_select(v)
	var bush: Variant = tuto.target()
	check(bush is ResourceNode and (bush as ResourceNode).berries, "un villageois sélectionné : la flèche montre un buisson")
	await frames(2)
	check(tuto.pointer.kind == TutorialPointer.Kind.WORLD, "la flèche est sur la carte")
	var size: Vector2 = TutorialPointer.arrow_size()
	check(size == size.floor() and size.y + TutorialPointer.BOUNCE <= TutorialPointer.LENGTH,
		"le dessin de la flèche, rebond compris, tient dans sa hauteur (%s)" % size)
	check(TutorialPointer.arrow_frame(0.0) == 0 and TutorialPointer.arrow_frame(3.5 / TutorialPointer.SHINE_FPS) == 3
		and TutorialPointer.arrow_frame(TutorialPointer.SHINE_EVERY - 0.1) == 0,
		"la flèche est au repos, un reflet passe, puis elle revient au repos")
	# recette : la flèche sur le haut du buisson dessiné, pas sur le vide
	# transparent de son image (elle montrait l'arbre d'à côté)
	var sprite: Sprite2D = (bush as ResourceNode)._sprite
	var drawn: Rect2 = TutorialPointer._drawn_rect(sprite)
	check(sprite.get_rect().encloses(drawn) and drawn.size.x > 0.0,
		"le dessin du buisson, sans ses bords vides (%s dans %s)" % [drawn, sprite.get_rect()])
	# recette : un clic droit là où pointe la flèche vise bien le buisson
	var at: Vector2 = game.get_viewport().get_canvas_transform().affine_inverse() * TutorialPointer.tip_for(game, bush)
	check(game._find_resource_at(at) == bush, "un clic sous la pointe de la flèche vise le buisson montré")
	# même au plus haut du rebond de la flèche
	var up: Vector2 = game.get_viewport().get_canvas_transform().affine_inverse() \
		* (TutorialPointer.tip_for(game, bush) - Vector2(0.0, TutorialPointer.BOUNCE))
	check(game._find_resource_at(up) == bush, "un clic sous la pointe, au plus haut de son rebond, vise encore le buisson")
	var toggle: Control = game._mini_map._toggle
	check(not tuto._free_on_screen(toggle.get_global_rect().get_center()), "jamais de flèche sous le bouton « Carte ▾ »")
	v.go_collect(bush, tc.get_deposit_position())
	check(await _step_is(2, "villageois"), "il part cueillir : étape 2 / 6")

# --- 2. Produire un villageois --------------------------------------------------------------
func _check_villager() -> void:
	game._deselect_all()
	await frames(2)
	check(tuto.target() == tc, "la flèche montre la Maison commune")
	var toast: Control = game._toasts.find_toast("Étape réussie : cueillir des baies")
	check(toast != null and not tuto._free_on_screen(toast.get_global_rect().get_center()),
		"jamais de pointe de flèche sur un toast (« Étape réussie… »)")
	# recette : la Maison commune à moitié sous le menu Construire et sous le
	# cadre du tutoriel, la flèche se pose sur un morceau de mur visible
	_select(_villager(0))
	for dx: float in [-260.0, -60.0, 140.0]:
		game._focus_camera(tc.position + Vector2(dx, 40.0))
		await frames(3)
		check(tuto.pointer.kind == TutorialPointer.Kind.WORLD and tuto._arrow_free(),
			"Maison commune décalé de %d : la pointe de la flèche hors de l'interface" % int(dx))
	game._deselect_all()
	game._select_building(tc)
	await frames(2)
	check(tuto.target() == game._produce_button, "puis le bouton « Produire villageois »")
	check(tuto.pointer.kind == TutorialPointer.Kind.UI, "encadré d'or")
	game._on_produce_pressed()
	check(await _step_is(3, "bois"), "un villageois commandé : étape 3 / 6")
	game._select_building(null)

# --- 3. Le bois -----------------------------------------------------------------------
func _check_wood() -> void:
	var v: Human = _villager(1)
	_select(v)
	var tree: Variant = tuto.target()
	check(tree is ResourceNode and (tree as ResourceNode).resource_type == ResourceNode.Type.WOOD, "la flèche montre un arbre")
	var under: ResourceNode = game._find_resource_at(game.get_viewport().get_canvas_transform().affine_inverse() * TutorialPointer.tip_for(game, tree))
	check(under != null and under.resource_type == ResourceNode.Type.WOOD, "un clic sous la pointe de la flèche vise un arbre")
	# recette : la cime de l'arbre montré n'est pas sous le narrateur ni sous
	# un panneau, la flèche se voit en entier
	# l'arbre le plus proche est hors de l'écran : la vue se centre dessus,
	# une fois
	await frames(3)
	await wait_until(func() -> bool: return not game.is_gliding(), 1.5)  # la vue glisse (#171)
	check(tuto._arrow_free(), "la vue centrée sur l'arbre : sa flèche se voit en entier")
	check(tuto.target() == tree and tuto._can_point_at(tree), "le même arbre, désormais à l'écran")
	# et rapprochée du centre, dans un coin libre, sans perdre l'arbre
	tuto._bring_into_view(tree)
	await frames(2)
	await wait_until(func() -> bool: return not game.is_gliding(), 1.5)  # la vue glisse (#171)
	check(tuto._can_point_at(tree), "replacée par le tutoriel, la vue garde l'arbre et sa flèche hors de l'interface")
	var cam: Vector2 = game._camera.position
	game._focus_camera(cam + Vector2(0.0, 600.0))
	await frames(3)
	check(game._camera.position != cam, "puis la joueuse bouge la vue librement")
	v.go_collect(tree, tc.get_deposit_position())
	check(await _step_is(4, "maison"), "il part couper du bois : étape 4 / 6")

# --- 4. La maison ----------------------------------------------------------------------
func _check_house() -> void:
	_select(_villager(2))
	await frames(3)
	check(tuto.target() == game._build_menu.get_button("maison"), "un villageois sélectionné : le bouton « Maison » du menu Construire")
	game._selection_panel.collapsed = true
	check(tuto.target() == game._selection_panel._fold, "au doigt, fiche réduite après un ordre : le ▸ qui rouvre le menu")
	game._selection_panel.collapsed = false
	game._wood = maxi(game._wood, 300)
	check(tuto.get_text().contains("un autre villageois"), "la consigne : « un autre villageois » (#169)")
	# un chantier du tutoriel : trois fois plus de travail par coup de marteau, et son avancement dans la consigne
	var tile: Vector2i = free_site("maison", game.TC_TILE + Vector2i(6, 6))
	var site: Building = game.place_building("maison", tile)
	game._on_build_tick(_villager(2), site, 2.0)
	check(is_equal_approx(site.work_done, 6.0), "un coup de 2 de travail en vaut 6 (%.1f)" % site.work_done)
	site.add_work(null, site.work_needed * 0.4 - site.work_done, 1.0)
	await wait_until(func() -> bool: return tuto.get_text().contains("Chantier"), 2.0)
	check(tuto.get_text().contains("Chantier") and tuto.get_text().contains("40"),
		"« Chantier : 40 %% » dans la consigne (%s)" % tuto.get_text())
	site.add_work(null, site.work_needed, 1.0)
	game._on_building_completed(site, _villager(0))
	check(await _step_is(5, "caserne"), "la maison terminée : étape 5 / 6")
	check(not tuto.get_text().contains("Chantier"), "plus de chantier en cours : la ligne s'en va")

# --- 5. La caserne ----------------------------------------------------------------------
func _check_barracks() -> void:
	game._deselect_all()
	await frames(2)
	check(tuto.target() is Human, "rien de sélectionné : la flèche montre un villageois")
	_select(_villager(2))
	# recette : 170 bois après la maison, la caserne en coûte 225, son
	# bouton est grisé : la consigne dit ce qui manque, la flèche un arbre
	game._wood = 170
	game._gold = maxi(game._gold, 50)
	await wait_until(func() -> bool: return not tuto._shortfall.is_empty(), 2.0)
	check(tuto.missing("caserne") == {"bois": 55} and tuto.get_text().contains("Il manque encore 55 bois"),
		"170 bois : « Il manque encore 55 bois » dans la consigne (%s)" % tuto.get_text())
	var t: Variant = tuto.target()
	check(t is ResourceNode and (t as ResourceNode).resource_type == ResourceNode.Type.WOOD,
		"la flèche montre un arbre, pas le bouton grisé")
	game._wood = 300
	await wait_until(func() -> bool: return tuto._shortfall.is_empty(), 2.0)
	check(not tuto.get_text().contains("Il manque"), "assez de bois : la phrase s'en va")
	await frames(3)
	check(tuto.target() == game._build_menu.get_button("caserne"), "le bouton « Caserne »")
	await _build("caserne")
	check(await _step_is(6, "soldat"), "la caserne terminée : étape 6 / 6")

# --- 6. Le soldat -------------------------------------------------------------------------
func _check_soldier() -> void:
	game._deselect_all()
	await frames(2)
	var barracks: Building = tuto._finished("caserne")
	check(tuto.target() == barracks, "la flèche montre la caserne")
	game._select_building(barracks)
	await frames(3)
	check(tuto.target() == game._product_buttons["soldat"][0], "puis le bouton « Produire soldat »")
	check(game.produce("soldat", barracks), "un soldat en formation, payé avec la nourriture et l'or du départ")
	await frames(3)
	check(tuto.current() == "soldat", "en formation, l'étape attend le soldat")
	check(await wait_until(func() -> bool: return game.game_over, 20.0), "le soldat sorti : le tutoriel est fini")
	check(game.victory and not tuto.active and not tuto.visible, "l'écran de fin le salue")
	check(game.summary_lines().has("Mode : Apprendre à jouer"), "le bilan nomme le tutoriel")
	get_tree().paused = false

# --- Le narrateur -------------------------------------------------------------------------
func _check_narrator_quiet() -> void:
	var others: Array[String] = []
	for e: Narrator.Entry in game._narrator.chronicle:
		if not e.event.begins_with("tutoriel_"):
			others.append(e.event)
	check(others.is_empty(), "pendant le tutoriel, le narrateur ne parle que des étapes (%s)" % ", ".join(others))
	for id: String in Tutorial.step_ids():
		check(_told("tutoriel_" + id) != null, "il explique l'étape « %s »" % Tutorial.title_of(id))

func _check_texts() -> void:
	for id: String in Tutorial.step_ids():
		check(Tutorial.instruction(id, false) != "" and Tutorial.instruction(id, true) != "",
			"« %s » : une consigne à la souris et une au doigt" % Tutorial.title_of(id))
	check(Encyclopedia.has_article("tutoriel") and Encyclopedia.unknown_values("tutoriel").is_empty(),
		"l'article « Apprendre à jouer » existe")

## Recette : « Rejouer cette carte », à la fin du tutoriel, relance le
## tutoriel sur la même carte, pas une partie de Survie.
func _check_replay() -> void:
	var seed_before: int = Settings.map_seed
	game.prepare_replay()
	check(Settings.tutorial_requested and Settings.map_seed == game.map_seed,
		"« Rejouer cette carte » : le tutoriel, sur la même carte")
	Settings.tutorial_requested = false
	Settings.map_seed = seed_before
