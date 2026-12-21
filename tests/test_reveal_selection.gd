extends "res://tests/base_test.gd"

## La sélection reste visible (#144) : un personnage sélectionné caché par sa
## fiche ou le menu « Construire » fait glisser la caméra, qui le montre
## dans le tiers droit de l'écran. Déjà visible, rien ne bouge ; le joueur
## qui reprend la caméra arrête le glissement. Le clic ou le tap sur un
## personnage zoome sur lui à la place (test_zoom_on_select) : ici, la
## sélection vient d'ailleurs (comme le tap qui passe au suivant d'une pile).

var v: Human

func wants_reveal() -> bool:
	return true

func run() -> void:
	game._narrator_box.close()
	game._touch_mode = true
	cam.zoom = Vector2.ONE
	v = game._villagers[0]
	park_others([v])
	await _check_hidden()
	await _check_visible()
	await _check_multi()

## La position d'écran du personnage.
func _screen_of(u: Human) -> Vector2:
	return get_viewport().get_canvas_transform() * (u.position + u.hit_rect.get_center())

## La caméra placée pour que le personnage soit à ce point de l'écran.
func _put_on_screen(u: Human, screen: Vector2) -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	cam.position = u.position + u.hit_rect.get_center() - (screen - view / 2.0) / cam.zoom.x
	cam.call("_clamp_position")

func _check_hidden() -> void:
	game._deselect_all()
	await frames(2)
	var view: Vector2 = get_viewport().get_visible_rect().size
	_put_on_screen(v, Vector2(view.x * 0.25, view.y * 0.5))
	await frames(2)
	var y_before: float = cam.position.y
	game._select_unit(v)
	check(game._selected_units == [v], "le villageois est sélectionné")
	await frames(2)
	check(game._selection_panel.get_global_rect().has_point(_screen_of(v)) \
		or game._build_menu.get_global_rect().has_point(_screen_of(v)) or game._reveal_target != null,
		"au départ, sa fiche ou le menu le cache")
	var moved: bool = await wait_until(func() -> bool: return game._reveal_target == null, 3.0)
	var x: float = _screen_of(v).x
	check(moved and absf(x - view.x * game.REVEAL_X) < 4.0,
		"la caméra glisse : il est dans le tiers droit de l'écran (x = %d sur %d)" % [roundi(x), roundi(view.x)])
	check(is_equal_approx(cam.position.y, y_before), "la caméra ne bouge qu'à l'horizontale")
	await shot("tiers_droit", cam.position, 1.0)

func _check_visible() -> void:
	game._deselect_all()
	await frames(2)
	var view: Vector2 = get_viewport().get_visible_rect().size
	_put_on_screen(v, Vector2(view.x * 0.75, view.y * 0.5))
	await frames(2)
	var before: Vector2 = cam.position
	game._select_unit(v)
	await frames(10)
	check(game._selected_units == [v] and cam.position == before, "déjà visible : la caméra ne bouge pas")
	# reprendre la caméra arrête le glissement
	game._deselect_all()
	await frames(2)
	_put_on_screen(v, Vector2(view.x * 0.25, view.y * 0.5))
	await frames(2)
	game._select_unit(v)
	await frames(1)
	cam._is_dragging = true
	var held: Vector2 = cam.position
	await frames(5)
	check(game._reveal_target == null and cam.position.distance_to(held) < 40.0,
		"le joueur tient la caméra : le glissement s'arrête")
	cam._is_dragging = false
	game._deselect_all()

func _check_multi() -> void:
	game._deselect_all()
	await frames(2)
	var view: Vector2 = get_viewport().get_visible_rect().size
	_put_on_screen(v, Vector2(view.x * 0.25, view.y * 0.5))
	await frames(2)
	var before: Vector2 = cam.position
	game.start_multi_select(v.position + Vector2(0, -20))
	await frames(10)
	check(game.is_multi_selecting() and cam.position == before, "en multi-sélection, la caméra ne bouge pas")
	game.end_multi_select(false)

func suite_name() -> String:
	return "test_reveal_selection"
