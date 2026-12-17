extends "res://tests/base_test.gd"

## Tâches selon la classe (#162) : la fiche met en avant les tâches
## principales de la sélection (classes.cfg, clé `taches`) ; les autres
## passent sous « Autres tâches ▸ ». L'artisan construit, le soldat et le
## chevalier s'entraînent ; un groupe mêlé a les deux.

var artisan: Human
var soldier: Human
var knight: Human
var villager: Human
var panel: SelectionPanel
var menu: BuildMenu

func run() -> void:
	game._narrator_box.close()
	cam.zoom = Vector2.ONE
	var base: Vector2i = free_site("maison", game.TC_TILE + Vector2i(0, 6))
	villager = game._spawn_villager_at(base.x, base.y)
	artisan = game._spawn_villager_at(base.x + 2, base.y, "artisan")
	soldier = game._spawn_villager_at(base.x, base.y + 2, "soldat")
	knight = game._spawn_villager_at(base.x + 2, base.y + 2, "chevalier")
	park_others([villager, artisan, soldier, knight])
	panel = game._selection_panel
	menu = game._build_menu
	await frames(3)
	_check_config()
	await _check_artisan()
	await _check_soldier()
	await _check_knight()
	await _check_mixed_group()
	await _check_new_selection()

func _select(units: Array) -> void:
	game._deselect_all()
	for u: Human in units:
		u.set_selected(true)
	await _layout()

func _layout() -> void:
	game._layout_left_panels()
	await frames(2)
	game._layout_left_panels()

func _toggle_others() -> void:
	panel.get_others_button().pressed.emit()
	await _layout()

func _check_config() -> void:
	check(UnitStats.primary_tasks("artisan") == ["construire"] and UnitStats.primary_tasks("villageois") == ["construire", "recolter"],
		"classes.cfg : villageois et artisan construisent")
	check(UnitStats.primary_tasks("soldat") == ["entrainement"] and UnitStats.primary_tasks("chevalier") == ["entrainement"],
		"classes.cfg : soldat et chevalier s'entraînent")
	check(UnitStats.primary_tasks("sanglier") == UnitStats.TASKS, "sans la clé : toutes les tâches sont principales")

# --- L'artisan : construire en avant -------------------------------------------------
func _check_artisan() -> void:
	await _select([artisan])
	check(menu.visible and menu.get_title() == "Construire", "artisan : le menu « Construire » est là, sans mention")
	check(not panel._train.visible and panel.get_others_button().visible
		and panel.get_others_button().text == "Autres tâches ▸",
		"artisan : « S'entraîner » est rangé sous « Autres tâches ▸ »")
	await shot("artisan", artisan.position, 1.0)
	await _toggle_others()
	check(panel._train.visible and panel.get_others_button().text == "Autres tâches ▴"
		and panel._train.get_index() > panel.get_others_button().get_index(),
		"« Autres tâches » déplié : « S'entraîner » apparaît, sous le bouton")
	await _toggle_others()
	check(not panel._train.visible, "« Autres tâches ▴ » le range de nouveau")

# --- Le soldat : s'entraîner en avant, construire sous « Autres » --------------------
func _check_soldier() -> void:
	await _select([soldier])
	check(panel._train.visible and panel._train.get_index() < panel.get_others_button().get_index(),
		"soldat : « S'entraîner » en avant, avant « Autres tâches »")
	check(not menu.visible, "soldat : pas de menu « Construire » d'emblée")
	await shot("soldat", soldier.position, 1.0)
	await _toggle_others()
	await shot("soldat_autres", soldier.position, 1.0)
	check(menu.visible and menu.get_title() == "Construire (autre métier)"
		and menu.get_button("maison") != null,
		"soldat, « Autres tâches » déplié : « Construire (autre métier) » apparaît")
	menu.get_button("maison").pressed.emit()
	await frames(1)
	check(game._placing == "maison", "il peut quand même poser un chantier : on n'a parfois que lui sous la main")
	game.cancel_placement()
	await _toggle_others()
	check(not menu.visible, "« Autres tâches ▴ » range le menu")

# --- Le chevalier : comme le soldat --------------------------------------------------
func _check_knight() -> void:
	await _select([knight])
	check(panel._train.visible and not menu.visible and panel.get_others_button().visible,
		"chevalier : « S'entraîner » en avant, « Construire » sous « Autres tâches »")

# --- Un groupe mêlé : les tâches de chacun -------------------------------------------
func _check_mixed_group() -> void:
	await _select([artisan, soldier])
	check(panel._train.visible and menu.visible and menu.get_title() == "Construire"
		and not panel.get_others_button().visible,
		"artisan et soldat ensemble : les deux tâches en avant, pas de bouton « Autres »")

# --- Une nouvelle sélection referme « Autres tâches » --------------------------------
func _check_new_selection() -> void:
	await _select([soldier])
	await _toggle_others()
	check(game.others_open and menu.visible, "(« Autres tâches » ouvert)")
	await _select([knight])
	check(not game.others_open and not menu.visible, "une nouvelle sélection referme « Autres tâches »")
	game._deselect_all()

func suite_name() -> String:
	return "test_class_tasks"
