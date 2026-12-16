extends "res://tests/base_test.gd"

## Construction de bâtiments (#53) : menu, fantôme de placement, chantier en
## trois étapes, travail des bâtisseurs, qualité des fondations, annulation.

var tc: TownCenter
var _saved_bubbles: Settings.BubbleMode

func run() -> void:
	tc = game._town_center
	_saved_bubbles = Settings.bubbles
	Settings.bubbles = Settings.BubbleMode.ALL
	game._narrator_box.close()
	cam.position = tc.position
	await _check_menu()
	_check_can_place()
	await _check_ghost()
	await _check_site_and_build()
	await _check_cancel()
	await _check_right_click_and_exit()
	Settings.bubbles = _saved_bubbles

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _select(units: Array) -> void:
	game._deselect_all()
	game._select_building(null)
	for v: Villager in units:
		v.set_selected(true)

# --- Le menu ----------------------------------------------------------------------
func _check_menu() -> void:
	var menu: BuildMenu = game._build_menu
	await frames(2)
	check(not menu.visible, "rien de sélectionné : pas de menu de construction")
	_select([game._villagers[0]])
	await frames(2)
	var b: Button = menu.get_button("maison")
	check(menu.visible and b != null and b.text == "Maison en bois · 30 bois" and not b.disabled,
		"un villageois sélectionné : le menu Construire montre la maison et son prix (%s)" % [b.text if b else "?"])
	var sp: Control = game._selection_panel
	var below: bool = menu.position.y > sp.position.y + 20.0
	var beside: bool = menu.position.x >= sp.position.x + sp.size.x and menu.position.y >= game._clock_display.position.y + game._clock_display.size.y
	var vh: float = game.get_viewport().get_visible_rect().size.y
	check((below or beside) and menu.position.y + menu.size.y <= vh - game.BUILD_MENU_BOTTOM_MARGIN + 0.5,
		"le menu est sous la fiche du villageois, ou en haut à droite sous l'horloge s'il n'y tient pas : il reste entier à l'écran")
	var keep: int = game._wood
	game._wood = 10
	await frames(2)
	check(b.disabled, "pas assez de bois : la maison est grisée")
	game._wood = keep
	await frames(2)
	await shot("menu", tc.position, 1.0)

# --- Où peut-on poser ? --------------------------------------------------------------
func _free_tile(skip: Array[Vector2i] = []) -> Vector2i:
	for t: Vector2i in [Vector2i(3, 10), Vector2i(5, 8), Vector2i(3, 12), Vector2i(7, 8), Vector2i(4, 8)]:
		var tile: Vector2i = t
		if not game._occupied_tiles.has(tile) and not skip.has(tile):
			return tile
	return Vector2i(-1, -1)

func _check_can_place() -> void:
	var res: ResourceNode = game._resource_nodes[0]
	var res_tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(res.position))
	check(game.can_place("maison", _free_tile()), "une tuile libre près du Town Center : on peut bâtir")
	check(not game.can_place("maison", game.TC_TILE), "pas sur le Town Center")
	check(not game.can_place("maison", res_tile), "pas sur une ressource")
	check(not game.can_place("maison", Vector2i(-1, 3)) and not game.can_place("maison", Vector2i(game.MAP_W, 3)),
		"pas hors de la carte")

# --- Le fantôme --------------------------------------------------------------------
func _check_ghost() -> void:
	_select([game._villagers[0]])
	game.start_placement("maison")
	var ghost: PlacementGhost = game._ghost
	game.move_ghost(IsoUtils.tile_to_screen(float(_free_tile().x), float(_free_tile().y)))
	check(game.is_placing() and ghost.visible and ghost.valid, "le fantôme suit la souris : vert sur une tuile libre")
	await shot("fantome_vert", ghost.position, 1.0)
	game.move_ghost(tc.position)
	check(not ghost.valid, "rouge sur le Town Center")
	await shot("fantome_rouge", ghost.position, 1.0)
	var wood: int = game._wood
	game.confirm_placement()
	check(game.is_placing() and game._wood == wood and game._toasts.find_toast(game.MSG_NO_ROOM) != null,
		"poser sur un emplacement occupé : refusé, rien n'est payé")
	check(game.help_text().contains("Clic : poser le chantier"), "les instructions expliquent la pose")
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	game._input(esc)
	check(not game.is_placing() and not ghost.visible, "Échap : plus de fantôme")

# --- Le chantier, du début à la fin ------------------------------------------------------
func _check_site_and_build() -> void:
	game._wood = 200
	var builders: Array = game._villagers.slice(0, 3)
	_select(builders)
	game.start_placement("maison")
	var tile: Vector2i = _free_tile()
	game.move_ghost(IsoUtils.tile_to_screen(float(tile.x), float(tile.y)))
	game.confirm_placement()
	var site: Building = game._buildings[-1]
	check(game._wood == 170 and site.type_id == "maison" and not site.built and game._occupied_tiles.has(tile),
		"posé : 30 bois payés d'avance, la tuile est prise")
	check(site.stage() == Building.Stage.FOUNDATION and site.get_texture() == Building.TEX_FOUNDATION
		and is_equal_approx(site.health.hp, Building.SITE_START_HP), "le chantier commence par les fondations, à 1 PV")
	check(_told("chantier_pose") != null, "le narrateur explique la construction")
	var going: bool = true
	for v: Villager in builders:
		going = going and v.get_build_target() == site
	check(going, "les villageois sélectionnés partent bâtir")
	await wait_until(func() -> bool: return site.stage() == Building.Stage.SCAFFOLD, 25.0)
	check(site.get_texture() == Building.TEX_SCAFFOLD and site.health.hp > site.health.max_hp * 0.4,
		"à mi-chemin : l'échafaudage, et les PV montent avec l'avancement (%d)" % roundi(site.health.hp))
	game._deselect_all()
	game._select_building(site)
	await frames(2)
	await frames(3)
	check(game._building_panel.visible and game._building_panel.get_value_text("batisseurs") == "3"
		and game._building_panel.position.y < 60.0,
		"la fiche du chantier montre l'avancement et les 3 bâtisseurs")
	await shot("echafaudage", site.position, 1.4)
	check(site.contributions.size() == 3, "le chantier retient le travail de chaque bâtisseur")
	await wait_until(func() -> bool: return site.built, 30.0)
	check(site.built and site is House and site.get_texture() == House.TEXTURE
		and is_equal_approx(site.health.hp, site.health.max_hp),
		"terminé : la maison bretonne, à tous ses PV")
	var expected: float = 0.0
	var total: float = 0.0
	for v: Villager in builders:
		expected += site.work_of(v) * BuildingCatalog.mastery(v.stats)
		total += site.work_of(v)
	check(is_equal_approx(site.foundation_quality, expected / total) and site.foundation_quality > 0.2
		and site.foundation_quality < 0.3,
		"fondations : moyenne des maîtrises pondérée par le travail, environ 25 %% pour des villageois (%d %%)"
		% roundi(site.foundation_quality * 100.0))
	var idle: bool = true
	for v: Villager in builders:
		idle = idle and v.get_build_target() == null and v.build_work > 0.0
	check(idle, "les bâtisseurs s'arrêtent, et gardent le travail fourni")
	check(game._toasts.find_toast("La maison est terminée : +5 places") != null and _told("maison_finie") != null,
		"un toast et le narrateur annoncent la fin du chantier")
	await shot("maison_terminee", site.position, 1.4)

# --- Annuler ------------------------------------------------------------------------
func _check_cancel() -> void:
	game._wood = 100
	var tile: Vector2i = _free_tile()
	var site: Building = game.place_building("maison", tile)
	site.add_work(null, site.work_needed * 0.4, 0.25)
	game._deselect_all()
	game._select_building(site)
	var count: int = game._buildings.size()
	await frames(2)
	check(game._building_panel.get_cancel_button().visible, "la fiche d'un chantier propose de l'annuler")
	game._building_panel.get_cancel_button().pressed.emit()
	await frames(2)
	check(game._wood == 70 + 18 and not game._occupied_tiles.has(tile) and game._buildings.size() == count - 1,
		"annulé à 40 %% : 60 %% des 30 bois rendus (18), la tuile se libère (bois : %d)" % game._wood)
	check(_told("chantier_annule") != null, "le narrateur explique l'annulation")

# --- Clic droit sur un chantier, et sortir de l'emprise ------------------------------------
func _check_right_click_and_exit() -> void:
	game._wood = 100
	var v: Villager = game._villagers[0]
	v.stop()
	var tile: Vector2i = _free_tile()
	v.position = IsoUtils.tile_to_screen(float(tile.x), float(tile.y))
	await frames(2)
	var site: Building = game.place_building("maison", tile, [v] as Array[Human])
	await wait_until(func() -> bool: return v.is_building(), 5.0)
	check(v.is_building() and not v.is_inside(site), "posé sous ses pieds : il sort de l'emprise, puis bâtit")
	var w: Villager = game._villagers[1]
	w.stop()
	_select([w])
	game._handle_right_action(site.position)
	check(w.get_build_target() == site, "clic droit sur un chantier : on le bâtit")
	check(site.contains_point(site.position + Vector2(0.0, -30.0)), "un clic sur le chantier le touche")
