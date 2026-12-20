extends "res://tests/base_test.gd"

## Sélection au doigt (#120) : taper un des siens le sélectionne, taper le
## reste donne l'ordre. Sur un bâtiment : l'ordre s'il a un sens, sinon la
## sélection. Tap sur le sélectionné et bouton ✕ : désélection. Un tap qui
## ne touche personne prend le personnage le plus proche, à 24 pixels près.
## Fiche ouverte (20/12) : le premier tap sur la carte la ferme seulement ;
## l'ordre donné, la sélection se vide et l'anneau s'efface.

var tc: TownCenter
var a: Human
var b: Human
var soldier: Human
var _home: Vector2  # où b est apparu

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	game._wood = 5000
	game._touch_mode = true
	cam.zoom = Vector2.ONE
	# trois personnages côte à côte, loin des arbres, au sud-est de la Maison commune
	var base: Vector2i = _free_spot()
	a = game._spawn_villager_at(base.x, base.y)
	b = game._spawn_villager_at(base.x + 2, base.y)
	_home = b.position
	soldier = game._spawn_villager_at(base.x, base.y + 2, "soldat")
	park_others([a, b, soldier])
	clear_resources_over([a, b, soldier])
	cam.position = b.position
	await frames(3)
	_check_tap_on_own()
	await _check_buildings()
	_check_close_button()
	_check_tolerance()
	_check_group_panel()

## Une tuile libre, sans ressource ni bâtiment dans un rayon de 2 tuiles.
func _free_spot() -> Vector2i:
	for r: int in range(4, 9):
		for dx: int in range(-r, r + 1):
			var t: Vector2i = game.TC_TILE + Vector2i(dx, r)
			var free: bool = true
			for ox: int in range(-1, 4):
				for oy: int in range(-1, 4):
					if game._occupied_tiles.has(t + Vector2i(ox, oy)) \
							or not IsoUtils.in_bounds(t + Vector2i(ox, oy), Vector2i(game.MAP_W, game.MAP_H)):
						free = false
			if free:
				return t
	return game.TC_TILE + Vector2i(0, 5)

func _selected() -> Array[Human]:
	return game._selected_units

## Un tap, fiche fermée : la règle de l'ordre et de la sélection.
func _tap(pos: Vector2) -> void:
	game.fold_panels()
	game._handle_tap(pos)

# --- Tap sur un des siens ---------------------------------------------------------------
func _check_tap_on_own() -> void:
	game._handle_tap(a.position + Vector2(0, -20))
	check(_selected() == [a], "sans sélection, un tap sur un villageois le sélectionne")
	var a_pos: Vector2 = a.position
	check(game.sheet_open() and game.help_text().contains("tapez la carte pour fermer la fiche"),
		"sa fiche s'ouvre en entier ; l'aide dit qu'un tap sur la carte la ferme")
	game._handle_tap(b.position + Vector2(0, -20))
	check(_selected() == [a] and not b.is_selected and not game.sheet_open() and game._selection_panel.collapsed,
		"fiche ouverte : un tap, même sur un autre personnage, ferme la fiche ; la sélection reste")
	game._handle_tap(a.position + Vector2(0, 150))
	check(_selected().is_empty() and a._moving and a.is_order_ring_fading(),
		"fiche fermée : un tap sur le sol l'y envoie, la sélection se vide, son anneau s'efface")
	a.stop()
	a.position = a_pos
	game._handle_tap(a.position + Vector2(0, -20))
	a_pos = a.position
	_tap(b.position + Vector2(0, -20))
	check(_selected() == [b] and not a.is_selected,
		"un tap sur un autre villageois le sélectionne à la place du premier")
	check(a._state == Unit.State.FREE and a.position.distance_to(a_pos) < 1.0,
		"le premier ne part pas marcher vers lui")
	_tap(soldier.position + Vector2(0, -20))
	check(_selected() == [soldier], "un tap sur un soldat le sélectionne aussi")
	_tap(soldier.position + Vector2(0, -20))
	check(_selected().is_empty(), "un tap sur le personnage sélectionné le désélectionne")
	_tap(a.position + Vector2(0, -20))
	game.fold_panels()
	check(game.help_text().contains("Tap sur un autre : le sélectionner") and game.help_text().contains("✕"),
		"la barre d'aide au doigt explique comment changer de personnage et le bouton ✕")
	game._deselect_all()

# --- Tap sur un bâtiment : l'ordre s'il a un sens, sinon la sélection -------------------
func _check_buildings() -> void:
	var site: Building = game.place_building("maison", _house_tile())
	clear_resources_at(site.position + Vector2(0, -10))
	# un chantier : bâtir
	game._handle_tap(a.position + Vector2(0, -20))
	_tap(site.position + Vector2(0, -10))
	check(_selected().is_empty() and a._state == Unit.State.GOING_TO_BUILD,
		"chantier : le villageois sélectionné part le bâtir, puis la sélection se vide")
	game._on_build_tick(a, site, site.work_needed)
	await frames(2)
	check(site.built, "la maison est terminée")
	a.stop_build()
	# intact, rien à y faire : il est sélectionné
	game._deselect_all()
	game._handle_tap(a.position + Vector2(0, -20))
	_tap(site.position + Vector2(0, -30))
	check(_selected().is_empty() and game._selected_building == site,
		"maison intacte : elle est sélectionnée, le villageois ne l'est plus")
	# abîmé : réparer
	site.take_damage(site.health.max_hp * 0.4)
	game._select_building(null)
	game._handle_tap(a.position + Vector2(0, -20))
	_tap(site.position + Vector2(0, -30))
	check(_selected().is_empty() and a._state == Unit.State.GOING_TO_REPAIR,
		"maison abîmée : le villageois part la réparer")
	a.stop_repair()
	# en ruine : pas d'ordre, elle est sélectionnée
	site.take_damage(site.health.max_hp * 2.0)
	await frames(1)
	game._deselect_all()
	game._handle_tap(a.position + Vector2(0, -20))
	_tap(site.position + Vector2(0, -10))
	check(_selected().is_empty() and game._selected_building == site,
		"maison en ruine : elle est sélectionnée, aucun ordre")
	game._select_building(null)
	# la Maison commune sans charge : sélectionné
	game._handle_tap(b.position + Vector2(0, -20))
	_tap(tc.position + Vector2(0, -80))
	check(_selected().is_empty() and game._selected_building == tc,
		"Maison commune, sans charge : il est sélectionné")
	game._select_building(null)
	# avec une charge : déposer
	b._carry_amount = 10
	b._carry_type = ResourceNode.Type.WOOD
	game._handle_tap(b.position + Vector2(0, -20))
	_tap(tc.position + Vector2(0, -80))
	check(_selected().is_empty() and b._state == Unit.State.GOING_TO_DEPOT,
		"Maison commune, avec une charge : le villageois va la déposer")
	b.stop()
	b._carry_amount = 0
	# la Maison commune abîmée : réparer
	tc.take_damage(200.0)
	game._handle_tap(b.position + Vector2(0, -20))
	_tap(tc.position + Vector2(0, -80))
	check(_selected().is_empty() and b._state == Unit.State.GOING_TO_REPAIR,
		"Maison commune abîmée : le villageois part le réparer")
	b.stop()
	tc.repair(tc.health.max_hp)
	game._deselect_all()

## Un emplacement de maison à droite de la Maison commune à l'écran, pas derrière
## lui : ses 18 m de haut cacheraient la maison (#125).
func _house_tile() -> Vector2i:
	return free_site("maison", game.TC_TILE + Vector2i(6, -6))

# --- Le bouton ✕ ------------------------------------------------------------------------
func _check_close_button() -> void:
	game._handle_tap(b.position + Vector2(0, -20))
	game._layout_left_panels()
	var panel: SelectionPanel = game._selection_panel
	check(panel.visible and panel._close.visible and panel._close.text == "✕",
		"le panneau de sélection porte un bouton ✕")
	panel._close.pressed.emit()
	check(_selected().is_empty() and not b.is_selected, "✕ désélectionne, sans viser le personnage")

# --- Tolérance au doigt -----------------------------------------------------------------
func _check_tolerance() -> void:
	# le villageois est peut-être encore en route vers la Maison commune à réparer :
	# selon l'image où on le prend, le point d'essai tombait près d'un autre
	# personnage ou du bâtiment (échec rare de la passe lente). On le ramène.
	game._deselect_all()
	b.stop()
	b.position = _home
	# 20 pixels de l'écran à droite de son dessin : assez près
	var edge: float = b.position.x + b.hit_rect.end.x
	var near := Vector2(edge + 20.0, b.position.y - 20.0)
	var far := Vector2(edge + 40.0, b.position.y - 20.0)
	check(not b.hit_test(near), "le point d'essai est bien hors de sa zone de clic")
	game._handle_tap(far)
	check(_selected().is_empty(), "sans sélection, un tap à 40 pixels ne sélectionne personne")
	game._handle_tap(near)
	check(_selected() == [b], "sans sélection, un tap à 20 pixels sélectionne le personnage le plus proche")
	# avec un autre sélectionné : on prend le voisin au lieu de s'y rendre
	game._deselect_all()
	game._handle_tap(soldier.position + Vector2(0, -20))
	_tap(near)
	check(_selected() == [b] and soldier._state == Unit.State.FREE and not soldier._moving,
		"avec un soldat sélectionné, un tap à 20 pixels d'un villageois le sélectionne")
	_tap(far)
	check(_selected().is_empty() and b._moving, "un tap à 40 pixels reste un déplacement")
	b.stop()
	# zoomé deux fois : 24 pixels de l'écran font 12 pixels du monde
	cam.zoom = Vector2(2.0, 2.0)
	sync_camera()
	game._deselect_all()
	game._handle_tap(Vector2(edge + 15.0, b.position.y - 20.0))
	check(_selected().is_empty(), "zoom ×2 : le rayon suit l'écran (15 pixels du monde = 30 à l'écran : trop loin)")
	game._handle_tap(Vector2(edge + 10.0, b.position.y - 20.0))
	check(_selected() == [b], "zoom ×2 : 10 pixels du monde (20 à l'écran) suffisent")
	cam.zoom = Vector2.ONE
	sync_camera()
	game._deselect_all()

## La transformation de l'écran suit la caméra à l'image suivante ; on la
## force pour que le rayon se calcule tout de suite.
func sync_camera() -> void:
	cam.force_update_scroll()

# --- Le panneau d'un groupe -------------------------------------------------------------
func _check_group_panel() -> void:
	a.set_selected(true)
	b.set_selected(true)
	soldier.set_selected(true)
	game._layout_left_panels()
	var panel: SelectionPanel = game._selection_panel
	check(panel.visible and panel._title.text == "3 personnages" and panel._group_label.text.contains("2 villageois")
		and panel._group_label.text.contains("1 soldat") and not panel._grid.visible,
		"un groupe : « %s », « %s »" % [panel._title.text, panel._group_label.text])
	game._deselect_all()
	game._layout_left_panels()
	check(not panel.visible, "sans sélection, le panneau disparaît")
