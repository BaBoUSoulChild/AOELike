extends "res://tests/base_test.gd"

## Fiche réduite après un ordre (#159) : au doigt, un ordre donné sur la
## carte réduit la fiche à sa ligne de titre et cache le menu « Construire » ;
## le bouton ▸ les déroule ; une autre sélection les montre en entier. À la
## souris, rien ne change.

var a: Human
var b: Human

func run() -> void:
	game._narrator_box.close()
	game._touch_mode = true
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
	check(game._selected_units == [a] and not panel.collapsed and game._build_menu.visible,
		"sélectionné : sa fiche en entier et le menu « Construire »")
	# un ordre sur le sol
	var ground: Vector2 = a.position + Vector2(0, 150)
	clear_resources_at(ground)
	game._handle_tap(ground)
	await frames(3)
	check(game._selected_units == [a] and panel.visible and panel.collapsed and not game._build_menu.visible,
		"un tap sur le sol : il y va, la fiche se réduit et le menu se cache")
	check(panel.size.y < tall * 0.5, "la fiche ne garde que sa ligne de titre (%d → %d pixels)" % [roundi(tall), roundi(panel.size.y)])
	check(panel.get_fold_button().visible and panel.get_fold_button().text == "▸", "un bouton ▸ pour la dérouler")
	panel.get_fold_button().pressed.emit()
	await frames(3)
	check(not panel.collapsed and game._build_menu.visible, "▸ : la fiche et le menu reviennent en entier")
	panel.get_fold_button().pressed.emit()
	await frames(2)
	check(panel.collapsed and not game._build_menu.visible, "▾ : on peut aussi la réduire soi-même")
	# une autre sélection : tout en entier
	game._handle_tap(b.position + Vector2(0, -22))
	await frames(3)
	check(game._selected_units == [b] and not panel.collapsed and game._build_menu.visible,
		"un autre personnage sélectionné : sa fiche s'affiche en entier")
	# à la souris : rien ne change
	game._touch_mode = false
	game._handle_right_action(b.position + Vector2(0, 150))
	await frames(2)
	check(not panel.collapsed and game._build_menu.visible, "à la souris, le clic droit ne réduit rien")
	game._deselect_all()

func suite_name() -> String:
	return "test_fold_panels"
