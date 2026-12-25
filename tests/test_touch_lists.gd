extends "res://tests/test_story_fumee.gd"

## Les listes au doigt (#298) : un doigt posé sur un panneau ne fait pas
## glisser la carte dessous, la molette sur une liste ne zoome pas, et la
## liste des recherches reste où on la met pendant la quête.

func run() -> void:
	guide = game.tutorial as StoryGuide
	hero = guide.hero()
	await frames(5)
	_start("recherche")
	await frames(5)
	game.open_research_panel()
	var panel: ResearchPanel = game.research_panel
	# la flèche se montre après le coucou d'Ewen : on la demande sans attendre
	await _aim_until(func() -> bool: return guide._listed)
	var view: Vector2 = get_viewport().get_visible_rect().size
	check(panel.get_global_rect().end.x <= guide.frame_left() and Rect2(Vector2.ZERO, view).encloses(panel.get_global_rect()),
		"le menu des recherches laisse lire la quête (%s)" % panel.get_global_rect())
	check(guide._research_target() == panel.get_button(StoryGuide.TECHNIQUE) and panel.shows_button(StoryGuide.TECHNIQUE),
		"à l'ouverture, la liste montre la forge du métal céleste")
	panel._scroll.scroll_vertical = 0
	await _aim_until(func() -> bool: return panel._scroll.scroll_vertical != 0)
	check(panel._scroll.scroll_vertical == 0, "on remonte la liste : elle y reste")
	check(guide._research_target() == null, "le bouton caché : pas de cadre doré à côté du menu")
	_check_camera(panel)
	panel.close_panel()
	await frames(2)
	check(guide._research_target() != null and not guide._listed, "refermé : la flèche montre la bibliothèque")

## Une seconde au plus, en demandant la cible à chaque image, comme le guide.
func _aim_until(done: Callable) -> void:
	await wait_until(func() -> bool:
		guide._research_target()
		return done.call(), 1.0)

func _check_camera(panel: ResearchPanel) -> void:
	var middle: Vector2 = panel._scroll.get_global_rect().get_center()
	check(not _touch(middle), "un doigt sur la liste ne prend pas la carte")
	var free: Vector2 = Vector2.INF
	for y in range(100, 500, 20):
		for x in range(20, 900, 20):
			if not game._camera._covered(game._camera.ui_layer, Vector2(x, y)):
				free = Vector2(x, y)
	check(free != Vector2.INF and _touch(free), "un doigt sur la carte la prend (%s)" % free)
	var before: float = game._camera.zoom.x
	_wheel(middle)
	check(game._camera.zoom.x == before, "la molette sur la liste ne zoome pas la carte")
	_wheel(free)
	check(game._camera.zoom.x > before, "la molette sur la carte zoome")

## Pose un doigt ici, puis le lève ; vrai si la caméra l'a pris.
func _touch(at: Vector2) -> bool:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = true
	game._camera._handle_touch(e)
	var held: bool = game._camera.is_held()
	e.pressed = false
	game._camera._handle_touch(e)
	return held

func _wheel(at: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_WHEEL_UP
	e.position = at
	e.pressed = true
	game._camera._handle_mouse_button(e)
