extends "res://tests/base_test.gd"

## Personnages produits (#156) : ils sortent devant le bâtiment, jamais
## derrière son toit, chacun à sa place ; au doigt, un tap sur le
## sélectionné passe au suivant quand d'autres sont sous le doigt.

var tc: TownCenter

func run() -> void:
	game._narrator_box.close()
	game._touch_mode = true
	cam.zoom = Vector2.ONE
	tc = game._town_center
	park_others([])
	var made: Array[Human] = []
	for i in 4:
		game._on_villager_produced(tc)
		made.append(game._villagers[game._villagers.size() - 1])
	await frames(2)
	var front: bool = true
	var apart: bool = true
	for i in made.size():
		var v: Human = made[i]
		front = front and v.position.y > tc.position.y and not tc.contains_point(v.position + Vector2(0, -22))
		for j in range(i + 1, made.size()):
			apart = apart and v.position.distance_to(made[j].position) >= game.SPAWN_SPACING - 1.0
	check(front, "les nouveaux sortent devant la Maison commune, pas derrière son toit")
	check(apart, "chacun à sa place, sans s'empiler")
	for v: Human in made:
		game._deselect_all()
		game._handle_tap(v.position + Vector2(0, -22))
		if game._selected_units != [v]:
			check(false, "un tap sélectionne %s" % v.name)
			return
	check(true, "un tap sélectionne chacun d'eux")
	# une pile : le tap sur le sélectionné passe au suivant
	var a: Human = made[0]
	var b: Human = made[1]
	b.position = a.position + Vector2(4, 2)
	b.move_to(b.position)
	a.move_to(a.position)
	await frames(2)
	var tap: Vector2 = a.position + Vector2(2, -22)
	game._deselect_all()
	game._handle_tap(tap)
	var first: Human = game._selected_units[0] if game._selected_units.size() == 1 else null
	game.fold_panels()  # fiche fermée (20/12)
	game._handle_tap(tap)
	var second: Human = game._selected_units[0] if game._selected_units.size() == 1 else null
	check(first != null and second != null and first != second and [a, b].has(first) and [a, b].has(second),
		"deux personnages l'un sur l'autre : le second tap passe à celui de derrière")
	b.position = a.position + Vector2(200, 0)
	b.move_to(b.position)
	await frames(2)
	game._deselect_all()
	game._handle_tap(a.position + Vector2(0, -22))
	game.fold_panels()
	game._handle_tap(a.position + Vector2(0, -22))
	check(game._selected_units.is_empty(), "seul sous le doigt : le tap sur le sélectionné le désélectionne, comme avant")

func suite_name() -> String:
	return "test_spawn_front"
