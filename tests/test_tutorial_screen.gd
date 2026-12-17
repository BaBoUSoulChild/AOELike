extends "res://tests/base_test.gd"

## Le tutoriel (#149) sur un écran de navigateur, 1280 × 720 (recette du
## sprint 17) : un villageois sélectionné, la fiche, le menu Construire, le
## narrateur, la mini-carte et le cadre du tutoriel couvrent presque tout ;
## la flèche montre quand même un buisson, puis un arbre, la pointe hors de
## l'interface, quitte à déplacer la vue une fois. Sans aucune place libre,
## la vue ne saute pas pour rien.

func wants_mode() -> String:
	return "tutoriel"

func wants_berries() -> bool:
	return true

var tuto: Tutorial

func run() -> void:
	var size_before: Vector2i = get_window().size
	get_window().size = Vector2i(1280, 720)
	await frames(5)
	tuto = game.tutorial
	var bush := func(t: Variant) -> bool: return t is ResourceNode and (t as ResourceNode).berries
	var tree := func(t: Variant) -> bool:
		return t is ResourceNode and (t as ResourceNode).resource_type == ResourceNode.Type.WOOD
	await _check_step("baies", bush, "un buisson")
	# la mini-carte rangée (touche M) : de la place à droite
	game._mini_map.set_shown(false)
	await frames(2)
	await _check_step("baies", bush, "un buisson", true)
	game._mini_map.set_shown(true)
	tuto.next()
	tuto.next()
	await _check_step("bois", tree, "un arbre")
	get_window().size = size_before
	await frames(3)

## Vrai s'il reste à l'écran une place où poser la pointe de la flèche.
func _room() -> bool:
	for p: Vector2 in tuto._spots():
		if tuto._point_ok(p):
			return true
	return false

func _check_step(id: String, is_target: Callable, what: String, needs_room: bool = false) -> void:
	check(tuto.current() == id, "étape « %s »" % Tutorial.title_of(id))
	for i: int in 3:
		var v: Human = game._villagers[i]
		game._focus_camera(game._town_center.position + Vector2(120.0 * i - 120.0, 80.0))
		await frames(3)
		game._select_unit(v)
		game._on_villager_selected(v)
		await frames(2)
		var room: bool = _room()
		var cam: Vector2 = game._camera.position
		await frames(4)
		if game.is_gliding():
			cam = game.camera_goal()
		await wait_until(func() -> bool: return not game.is_gliding(), 1.5)  # la vue glisse (#171)
		if needs_room:
			check(room, "villageois %d sélectionné : il reste de la place à l'écran" % (i + 1))
		if room:
			check(is_target.call(tuto._aimed) and tuto.pointer.kind == TutorialPointer.Kind.WORLD and tuto._arrow_free()
				and not tuto._hidden_behind_tree(tuto._aimed),
				"villageois %d sélectionné : la flèche montre %s, la pointe hors de l'interface et pas sur un arbre devant (pointe %s)" % [i + 1, what, tuto.pointer.tip])
		else:
			check(is_target.call(tuto._aimed) and game._camera.position == cam,
				"villageois %d sélectionné, l'écran couvert : la flèche montre %s, la vue ne saute pas" % [i + 1, what])
		game._deselect_all()
		await frames(2)
		tuto._framed.clear()
