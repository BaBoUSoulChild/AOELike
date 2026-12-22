extends "res://tests/base_test.gd"

## Zoom sur le personnage choisi (demande du PO, 21/12) : un clic ou un tap
## sur un personnage seul ouvre sa fiche, la caméra zoome à fond et le centre
## dans la place qui reste à droite de la fiche et du menu « Construire ».
## Il fait coucou de la main, et sa réplique reste le temps de la lire.
## Le rectangle et la multi-sélection ne zooment pas ; la joueuse qui reprend
## la caméra arrête le zoom.

var v: Human

func wants_reveal() -> bool:
	return true

func run() -> void:
	game._narrator_box.close()
	v = game._villagers[0]
	park_others([v])
	await _check_click()
	await _check_tap()
	await _check_rect()
	await _check_held()

func _screen_of(u: Human) -> Vector2:
	return get_viewport().get_canvas_transform() * (u.position + u.hit_rect.get_center())

func _put_on_screen(u: Human, screen: Vector2) -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	cam.position = u.position + u.hit_rect.get_center() - (screen - view / 2.0) / cam.zoom.x
	cam.call("_clamp_position")

## Remet la vue de départ : personne de choisi, zoom 1, lui à cet endroit.
func _reset(screen_frac: Vector2) -> void:
	game._deselect_all()
	await frames(2)
	cam.zoom = Vector2.ONE
	var view: Vector2 = get_viewport().get_visible_rect().size
	_put_on_screen(v, view * screen_frac)
	v.move_to(v.position)
	v.wave_left = 0.0
	await frames(2)

## Le zoom arrivé : à fond, et lui au milieu de la place libre.
func _check_framed(how: String) -> void:
	var done: bool = await wait_until(func() -> bool:
		return game._zoom_unit != null and game._zoom_t >= game.ZOOM_ON_TIME, 3.0)
	var goal: Vector2 = game.free_view_center()
	var at: Vector2 = _screen_of(v)
	var left: float = game._build_menu.get_global_rect().end.x if game._build_menu.visible \
		else game._selection_panel.get_global_rect().end.x
	check(done and is_equal_approx(cam.zoom.x, float(cam.get("zoom_max"))),
		"%s : la caméra zoome à fond (%.2f)" % [how, cam.zoom.x])
	check(at.distance_to(goal) < 6.0,
		"%s : il est au milieu de la place libre (%d, %d), visé (%d, %d)" % [how, roundi(at.x), roundi(at.y), roundi(goal.x), roundi(goal.y)])
	check(at.x > left, "%s : la fiche et le menu ne le cachent pas" % how)

## Le coucou fini : la vue revient au zoom d'avant (1), lui toujours au
## milieu de la place libre (22/12).
func _check_back(how: String) -> void:
	var done: bool = await wait_until(func() -> bool: return not game.is_zooming_on(), 5.0)
	var goal: Vector2 = game.free_view_center()
	var at: Vector2 = _screen_of(v)
	check(done and is_equal_approx(cam.zoom.x, 1.0), "%s : le coucou fini, la vue revient au zoom d'avant (%.2f)" % [how, cam.zoom.x])
	check(at.distance_to(goal) < 6.0,
		"%s : dézoomé, il reste au milieu de la place libre (%d, %d), visé (%d, %d)" % [how, roundi(at.x), roundi(at.y), roundi(goal.x), roundi(goal.y)])

func _check_click() -> void:
	game._touch_mode = false
	await _reset(Vector2(0.3, 0.5))
	game._handle_select(v.position + v.hit_rect.get_center())
	check(game._selected_units == [v], "au clic, le villageois est sélectionné")
	var bubble: SpeechBubble = game._bubbles.bubble_of(v)
	check(bubble != null, "au clic, il dit comment il va")
	await frames(1)
	check(v.is_waving() and v._current_clip() == UnitAnimations.WAVE, "il fait coucou de la main")
	check(game.music != null and game.music._last_sfx.has("babil"), "il babille d'une petite voix, avec le geste")
	# 8 syllabes, une par image du geste (6 images par seconde)
	var babil: AudioStream = load(str(Music.cfg().get_value("bruitages", "babil", ""))) as AudioStream
	check(babil != null and absf(babil.get_length() - 8.0 / Villager.WAVE_FPS) < 0.03,
		"le babil dure 8 images du geste (%.2f s)" % (babil.get_length() if babil != null else 0.0))
	await _check_framed("au clic")
	check(is_instance_valid(bubble) and game._bubbles.bubble_of(v) == bubble and bubble.left > 1.0,
		"le zoom fini, sa réplique reste le temps de la lire")
	check(v.is_waving(), "il fait encore coucou, le zoom fini")
	# rapide (22/12) : le dézoom part dès la fin du coucou et du babil, moins
	# de 2 s après le clic
	check(is_equal_approx(game.ZOOM_OUT_AT, Unit.WAVE_TIME) and absf(babil.get_length() - Unit.WAVE_TIME) < 0.03
		and game.ZOOM_TOTAL < 2.0, "rapide : le coucou et le babil finis, la vue revient aussitôt (%.1f s en tout)" % game.ZOOM_TOTAL)
	await shot("zoom_clic", cam.position, cam.zoom.x)
	await _check_back("au clic")

func _check_tap() -> void:
	game._touch_mode = true
	await _reset(Vector2(0.75, 0.3))
	game._handle_tap(v.position + v.hit_rect.get_center())
	check(game._selected_units == [v], "au doigt, le villageois est sélectionné")
	await _check_framed("au doigt")
	await _check_back("au doigt")
	game._touch_mode = false

func _check_rect() -> void:
	# assez à droite pour que le menu « Construire » ne le cache pas : avec le
	# port, le chantier naval et le marché, il passe sur deux colonnes ici et
	# la vue glisserait pour le montrer (test_reveal_selection)
	await _reset(Vector2(0.75, 0.5))
	var before: Vector2 = cam.position
	var s: Vector2 = _screen_of(v)
	game._select_in_rect(s - Vector2(40, 60), s + Vector2(40, 40))
	await frames(10)
	check(game._selected_units == [v] and not game.is_zooming_on() and cam.zoom.x == 1.0 \
		and cam.position == before, "au rectangle, ni zoom ni glissement")
	check(not v.is_waving(), "au rectangle, pas de coucou")

func _check_held() -> void:
	await _reset(Vector2(0.5, 0.5))
	game._handle_select(v.position + v.hit_rect.get_center())
	await frames(3)
	cam._is_dragging = true
	await frames(2)
	var z: float = cam.zoom.x
	await frames(5)
	check(not game.is_zooming_on() and cam.zoom.x == z and z < float(cam.get("zoom_max")),
		"la joueuse tient la caméra : le zoom s'arrête")
	cam._is_dragging = false
	game._deselect_all()

func suite_name() -> String:
	return "test_zoom_on_select"
