extends "res://tests/base_test.gd"

## Le mode Cataclysme (demande du PO du 20/12) : ni vagues, ni camp, ni
## objectif, ni cataclysme tiré au sort ; un panneau pour choisir un
## cataclysme et sa force, et le déclencher au centre de l'écran, un à la
## fois ; l'alarme reste là. Et son bouton sur l'écran titre.

func wants_mode() -> String:
	return "cataclysme"

func run() -> void:
	game._narrator_box.close()
	_check_start()
	await _check_trigger()
	await _check_without_signs()
	await _check_tornado()
	await _check_panels()
	await _check_title_screen()
	await _check_village_gone()

func _plain(text: String) -> String:
	return text.replace(Encyclopedia.NBSP, " ").replace(" ", " ")

# --- Le départ ------------------------------------------------------------------------
func _check_start() -> void:
	check(game.mode == "cataclysme" and game.raids == null and game.enemy_camp == null,
		"ni vagues ni camp ennemi en mode Cataclysme")
	check(not game.has_goal() and not game._goal_label.visible, "pas d'objectif à atteindre")
	check(game.apocalypses != null and not game.apocalypses.is_on(), "aucun cataclysme tiré au sort")
	game.apocalypses.elapsed = 3600.0
	game.apocalypses.tick()
	check(game.apocalypses.events.is_empty(), "même après une heure de jeu")
	check(game.get_alarm_button() != null, "le bouton « Alarme » est là")
	var panel: CataclysmPanel = game.cataclysm_panel
	check(panel != null and panel.visible, "le panneau du cataclysme est ouvert dès le début")
	check(panel.kind_buttons.size() == Apocalypses.KINDS.size(), "un bouton par cataclysme en jeu")
	check(panel.magnitude_buttons.size() == 5 and panel.magnitude == 3, "une force de 1 à 5, 3 au départ")
	game._cataclysm_button.button_pressed = false
	check(not panel.visible, "son bouton le ferme")
	game._cataclysm_button.button_pressed = true
	check(panel.visible, "et le rouvre")

# --- Déclencher, avec les signes ---------------------------------------------------------
func _check_trigger() -> void:
	var panel: CataclysmPanel = game.cataclysm_panel
	var spot: Vector2i = free_site("maison", game.TC_TILE + Vector2i(0, 14))
	cam.position = game._tile_to_screen(spot.x, spot.y)
	(panel.magnitude_buttons[4] as Button).pressed.emit()
	check(panel.magnitude == 4, "choisir la force 4")
	var struck: Array = []
	game.apocalypses.struck.connect(func(e: Apocalypses.Event) -> void: struck.append(e))
	panel.trigger_button.pressed.emit()
	await frames(1)
	var e: Apocalypses.Event = panel.pending
	check(e != null and e.kind == "seisme" and e.magnitude == 4, "le bouton déclenche le séisme choisi, de force 4")
	check(e != null and e.center.distance_to(cam.position) < 64.0, "au centre de l'écran")
	check(panel.is_busy() and panel.trigger_button.disabled, "un seul à la fois : le bouton attend")
	check(_plain(panel.status.text).contains("arrive dans"), "le panneau dit quand il arrive (%s)" % _plain(panel.status.text))
	check(game.trigger_cataclysm("seisme", 2, true) == null, "un second déclenchement est refusé")
	check(struck.is_empty(), "les signes d'abord : le choc n'est pas encore là")
	await wait_until(func() -> bool: return not struck.is_empty(), 20.0)
	check(struck.size() == 1 and struck[0] == e, "puis le choc")
	await frames(2)
	check(not panel.is_busy() and not panel.trigger_button.disabled, "le choc passé, on peut en déclencher un autre")

# --- Sans les signes : le choc tout de suite ---------------------------------------------
func _check_without_signs() -> void:
	var panel: CataclysmPanel = game.cataclysm_panel
	var before: int = game.apocalypses.count
	panel.signs_check.button_pressed = false
	(panel.magnitude_buttons[1] as Button).pressed.emit()
	panel.trigger_button.pressed.emit()
	await frames(1)
	check(game.apocalypses.count == before + 1, "sans les signes, le choc est immédiat")
	check(not panel.is_busy(), "et le bouton est aussitôt libre")
	shot("cataclysme-panneau", cam.position, 1.0)

# --- La tornade (#75) : elle dure ; un seul cataclysme à la fois ---------------------------
func _check_tornado() -> void:
	var panel: CataclysmPanel = game.cataclysm_panel
	check(panel.kind_buttons.has("tornade"), "le panneau propose la tornade")
	(panel.kind_buttons["tornade"] as Button).pressed.emit()
	check(panel.kind == "tornade", "la choisir")
	panel.signs_check.button_pressed = false
	panel.trigger_button.pressed.emit()
	await frames(2)
	var ts: Array[Tornado] = game.get_tornadoes()
	check(ts.size() == 1 and ts[0].tile_pos.distance_to(IsoUtils.screen_to_tile(cam.position)) < 2.0,
		"une tornade touche le sol au centre de l'écran")
	check(panel.is_busy() and panel.trigger_button.disabled, "tant qu'elle traverse la carte, on attend")
	check(_plain(panel.status.text).contains("traverse la carte"), "le panneau le dit (%s)" % _plain(panel.status.text))
	check(game.trigger_cataclysm("seisme", 2, false) == null, "pas de séisme en même temps")
	if not ts.is_empty():
		ts[0].age = ts[0].life - 0.1
	await wait_until(func() -> bool: return game.get_tornadoes().is_empty(), 3.0)
	await frames(2)
	check(not panel.is_busy() and not panel.trigger_button.disabled, "dissipée, on peut en déclencher un autre")
	# la pluie de météorites (#77) : elle dure aussi
	check(panel.kind_buttons.has("meteores") and (panel.kind_buttons["meteores"] as Button).text == "Météorites",
		"le panneau propose les météorites")
	(panel.kind_buttons["meteores"] as Button).pressed.emit()
	panel.trigger_button.pressed.emit()
	await frames(2)
	var ms: Array[MeteorShower] = game.get_showers()
	check(ms.size() == 1 and ms[0].started, "la pluie commence au centre de l'écran")
	check(panel.is_busy() and _plain(panel.status.text).contains("météorites tombent"),
		"tant qu'elle tombe, on attend (%s)" % _plain(panel.status.text))
	if not ms.is_empty():
		ms[0].t = float(ms[0].impacts[-1]["t"]) + 1.0
	await wait_until(func() -> bool: return game.get_showers().is_empty(), 3.0)
	await frames(2)
	check(not panel.is_busy(), "finie, on peut en déclencher un autre")
	(panel.kind_buttons["seisme"] as Button).pressed.emit()
	panel.signs_check.button_pressed = true

# --- L'écran titre ------------------------------------------------------------------------
func _check_title_screen() -> void:
	var keep: String = Settings.mode
	var title: Control = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	add_child(title)
	await frames(2)
	var buttons: Dictionary = title.mode_buttons
	check(buttons.has("cataclysme"), "l'écran titre propose le mode Cataclysme")
	(buttons["cataclysme"] as Button).pressed.emit()
	await frames(1)
	check(Settings.mode == "cataclysme" and _plain(title.mode_help.text) == _plain(GameModes.phrase_of("cataclysme")),
		"le choisir le garde pour la partie, avec sa phrase")
	title.queue_free()
	Settings.set_mode(keep)
	await frames(1)

# --- Le panneau et les fiches (recette en ligne du 20/12) ---------------------------------
func _check_panels() -> void:
	var panel: CataclysmPanel = game.cataclysm_panel
	game._cataclysm_button.button_pressed = true
	var v: Human = game._villagers[0]
	game._select_unit(v)
	game._layout_left_panels()
	await frames(1)
	check(game._build_menu.visible and not panel.visible,
		"un villageois sélectionné : sa fiche et « Construire » prennent la place, le panneau se replie")
	game._deselect_all()
	game._layout_left_panels()
	await frames(1)
	check(panel.visible, "la sélection vidée, le panneau revient")
	game._cataclysm_button.button_pressed = false
	game._select_unit(v)
	game._layout_left_panels()
	await frames(1)
	game._cataclysm_button.button_pressed = true
	await frames(1)
	check(panel.visible and game._selected_units.is_empty() and not game._build_menu.visible,
		"rouvrir le panneau pendant une sélection la vide : plus rien ne se superpose")

# --- Le village disparu (demande du PO du 20/12) -----------------------------------------
## Plus un habitant et la Maison commune en ruine : la partie s'arrête, sur
## un écran « Le village a disparu », avec « Rejouer cette carte ».
func _check_village_gone() -> void:
	check(not game.village_gone(), "au départ, le village est là")
	game._town_center.health.take_damage(game._town_center.health.hp + 1.0)
	await frames(2)
	check(not game.game_over, "la Maison commune tombée, la partie continue tant qu'il reste du monde")
	for v: Human in game._villagers.duplicate():
		v.health.kill(null)
	await frames(3)
	check(game.village_gone() and game.game_over, "plus personne, et plus de Maison commune : la partie s'arrête")
	check(game._end_screen.visible and game._end_screen.title_label.text == "Le village a disparu",
		"l'écran de fin dit « Le village a disparu »")
	check(game._end_screen.replay_button.visible, "et propose de rejouer la carte")
	get_tree().paused = false
