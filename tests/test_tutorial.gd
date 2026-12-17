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
	check(_told("debut") == null and _told("tutoriel_baies") != null, "le narrateur présente l'étape, pas le mot d'accueil habituel")
	check(tuto.skip_button.visible and tuto.quit_button.visible, "« Passer l'étape » et « Quitter le tutoriel » toujours là")

# --- 1. Les baies ----------------------------------------------------------------------
func _check_berries() -> void:
	game._deselect_all()
	await frames(2)
	check(tuto.target() is Human, "rien de sélectionné : la flèche montre un villageois")
	var v: Human = _villager(0)
	_select(v)
	var bush: Variant = tuto.target()
	check(bush is ResourceNode and (bush as ResourceNode).berries, "un villageois sélectionné : la flèche montre un buisson")
	await frames(2)
	check(tuto.pointer.kind == TutorialPointer.Kind.WORLD, "la flèche est sur la carte")
	v.go_collect(bush, tc.get_deposit_position())
	check(await _step_is(2, "villageois"), "il part cueillir : étape 2 / 6")

# --- 2. Produire un villageois --------------------------------------------------------------
func _check_villager() -> void:
	game._deselect_all()
	await frames(2)
	check(tuto.target() == tc, "la flèche montre le Town Center")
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
	await _build("maison")
	check(await _step_is(5, "caserne"), "la maison terminée : étape 5 / 6")

# --- 5. La caserne ----------------------------------------------------------------------
func _check_barracks() -> void:
	game._deselect_all()
	await frames(2)
	check(tuto.target() is Human, "rien de sélectionné : la flèche montre un villageois")
	_select(_villager(2))
	await frames(3)
	check(tuto.target() == game._build_menu.get_button("caserne"), "le bouton « Caserne »")
	game._wood = maxi(game._wood, 300)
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
