extends "res://tests/base_test.gd"

## Un ordre hors du métier (retour de la session de test de la V1) : un
## chevalier envoyé couper du bois demande d'abord confirmation.

func run() -> void:
	var v: Human = game._villagers[0]
	var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(v.position))
	var soldier: Human = game._spawn_villager_at(tile.x + 1, tile.y, "soldat")
	var knight: Human = game._spawn_villager_at(tile.x, tile.y + 1, "chevalier")
	var artisan: Human = game._spawn_villager_at(tile.x + 1, tile.y + 1, "artisan")
	await frames(2)
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, v.position)
	var at_tree: Vector2 = tree.position + Vector2(0, -20)
	check(game.order_task_at(at_tree) == "recolter", "un arbre : une tâche de récolte")
	check(game.off_class([v, soldier, artisan] as Array[Human], "recolter") == ([soldier, artisan] as Array[Human]),
		"récolter : le métier du villageois, pas du soldat ni de l'artisan")
	check(game.off_class([v, soldier] as Array[Human], "").is_empty(), "se déplacer : jamais de question")
	# le chevalier seul sur un arbre
	_select([knight])
	game._handle_right_action(at_tree)
	await frames(1)
	var dlg: ConfirmationDialog = game.off_class_dialog
	check(dlg != null and dlg.visible and knight._state != Unit.State.GOING_TO_RES,
		"chevalier sur un arbre : une question, il ne part pas encore")
	check(dlg.dialog_text.contains(knight.get_display_name()) and dlg.dialog_text.contains("couper du bois")
		and dlg.dialog_text.contains("pas son métier"), "« %s »" % dlg.dialog_text)
	dlg.hide()  # « Non »
	await frames(1)
	check(knight._state != Unit.State.GOING_TO_RES, "« Non » : il reste où il est")
	game._handle_right_action(at_tree)
	dlg.confirmed.emit()
	dlg.hide()
	await frames(1)
	check(knight._state == Unit.State.GOING_TO_RES, "« Oui, quand même » : il va couper du bois")
	# un groupe mêlé : le villageois part tout de suite
	_select([v, soldier, artisan])
	game._handle_right_action(at_tree)
	await frames(1)
	check(v._state == Unit.State.GOING_TO_RES and soldier._state != Unit.State.GOING_TO_RES,
		"groupe mêlé : le villageois part, le soldat attend la réponse")
	check(dlg.dialog_text.contains("1 soldat et 1 artisan") or dlg.dialog_text.contains("1 artisan et 1 soldat"),
		"la question les compte : « %s »" % dlg.dialog_text)
	dlg.hide()
	# un chantier : bâtir n'est pas le métier du soldat
	game._wood = 1000
	var site: Building = game.place_building("maison", _free_tile())
	if site != null:
		check(game.order_task_at(site.position) == "construire", "un chantier : une tâche de construction")
		_select([soldier])
		game._handle_right_action(site.position)
		await frames(1)
		check(dlg.visible and dlg.dialog_text.contains("bâtir"), "soldat sur un chantier : « %s »" % dlg.dialog_text)
		dlg.hide()
		_select([artisan])
		game._handle_right_action(site.position)
		await frames(1)
		check(not dlg.visible and artisan.get_build_target() == site, "l'artisan bâtit sans question")
	# se déplacer : jamais de question
	_select([soldier])
	game._handle_right_action(v.position + Vector2(200, 100))
	await frames(1)
	check(not dlg.visible, "un ordre de déplacement ne demande rien")
	game._deselect_all()

func _select(units: Array) -> void:
	game._deselect_all()
	for u: Human in units:
		u.set_selected(true)

func _free_tile() -> Vector2i:
	var tc: Vector2i = game.TC_TILE
	for r in range(12, 20):
		for dx in range(-r, r + 1):
			for dy in [-r, r]:
				var t := Vector2i(tc.x + dx, tc.y + dy)
				if game.can_place("maison", t):
					return t
	return tc + Vector2i(8, 8)
