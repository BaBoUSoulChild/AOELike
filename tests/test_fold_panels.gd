extends "res://tests/base_test.gd"

## La fiche au doigt (#159, revu le 20/12 avec le PO). Une sélection montre
## la fiche en entier et le menu « Construire ». Tant qu'elle est ouverte,
## un tap sur la carte, même sur un personnage, la ferme seulement : elle se
## réduit à sa ligne de titre, la sélection reste. Le tap suivant donne
## l'ordre ; la sélection se vide alors et l'anneau du personnage s'efface
## doucement. Pendant la pose d'un chantier, la sélection reste ; le
## chantier posé, elle se vide. À la souris, rien ne change.

var a: Human
var b: Human

func run() -> void:
	game._narrator_box.close()
	game._touch_mode = true
	game._wood = 5000
	cam.zoom = Vector2.ONE
	a = game._villagers[0]
	b = game._villagers[1]
	park_others([a, b])
	b.position = a.position + Vector2(120, 0)
	b.move_to(b.position)
	clear_resources_over([a, b])
	await frames(2)
	var panel: SelectionPanel = game._selection_panel
	game._handle_tap(a.position + Vector2(0, -22))
	await frames(2)
	var tall: float = panel.size.y
	check(game._selected_units == [a] and not panel.collapsed and game._build_menu.visible and game.sheet_open(),
		"sélectionné : sa fiche en entier et le menu « Construire »")
	# fiche ouverte : un tap sur le sol la ferme, sans ordre
	var ground: Vector2 = a.position + Vector2(0, 150)
	clear_resources_at(ground)
	game._handle_tap(ground)
	await frames(3)
	check(game._selected_units == [a] and panel.visible and panel.collapsed and not game._build_menu.visible
		and not a._moving, "fiche ouverte, un tap sur le sol : la fiche se ferme, il ne bouge pas, il reste sélectionné")
	check(panel.size.y < tall * 0.5, "la fiche ne garde que sa ligne de titre (%d → %d pixels)" % [roundi(tall), roundi(panel.size.y)])
	check(panel.get_fold_button().visible and panel.get_fold_button().text == "▸", "un bouton ▸ pour la dérouler")
	panel.get_fold_button().pressed.emit()
	await frames(3)
	check(not panel.collapsed and game._build_menu.visible, "▸ : la fiche et le menu reviennent en entier")
	# fiche ouverte : un tap sur un autre personnage la ferme aussi, sans le sélectionner
	game._handle_tap(b.position + Vector2(0, -22))
	await frames(2)
	check(game._selected_units == [a] and panel.collapsed and not b.is_selected,
		"fiche ouverte, un tap sur un autre personnage : la fiche se ferme, la sélection reste")
	# fiche fermée : l'ordre, puis la sélection se vide
	game._handle_tap(ground)
	await frames(2)
	check(a._moving and game._selected_units.is_empty() and not panel.visible,
		"fiche fermée, un tap sur le sol : il y va, la sélection se vide")
	check(a.is_order_ring_fading() and a._ring.visible and a._ring.modulate.a < 1.0,
		"son anneau s'efface doucement pour confirmer l'ordre")
	await wait_until(func() -> bool: return not a._ring.visible, 2.0)
	check(not a._ring.visible, "puis l'anneau disparaît")
	a.stop()
	# fiche fermée, un tap sur un autre : il le sélectionne, fiche en entier
	game._handle_tap(a.position + Vector2(0, -22))
	game.fold_panels()
	game._handle_tap(b.position + Vector2(0, -22))
	await frames(3)
	check(game._selected_units == [b] and not panel.collapsed and game._build_menu.visible,
		"fiche fermée, un tap sur un autre personnage : sa fiche s'affiche en entier")
	# la pose d'un chantier : la sélection reste, puis se vide
	game.start_placement("maison")
	var spot: Vector2i = free_site("maison", game.TC_TILE + Vector2i(6, -6))
	game.move_ghost(game.footprint_center(spot, BuildingCatalog.footprint_tiles("maison")))
	await frames(2)
	check(game.is_placing() and game._selected_units == [b], "pendant la pose du chantier, il reste sélectionné")
	game.confirm_placement()
	await frames(2)
	check(not game.is_placing() and game._selected_units.is_empty() and b.is_order_ring_fading()
		and b._state == Unit.State.GOING_TO_BUILD, "le chantier posé : il part bâtir, la sélection se vide")
	b.stop_build()
	# à la souris : rien ne change
	game._touch_mode = false
	game._select_unit(b)
	await frames(2)
	game._handle_right_action(b.position + Vector2(0, 150))
	await frames(2)
	check(game._selected_units == [b] and not panel.collapsed and game._build_menu.visible,
		"à la souris, le clic droit ne réduit rien et garde la sélection")
	game._deselect_all()

func suite_name() -> String:
	return "test_fold_panels"
