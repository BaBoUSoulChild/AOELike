extends "res://tests/base_test.gd"

## Défilement de la caméra par les bords de l'écran (retour du premier
## test de la V1) : la souris contre un bord fait glisser la caméra de ce
## côté, sur ordinateur seulement.

func run() -> void:
	var screen := Vector2(960, 540)
	var m: float = game.EDGE_SCROLL_MARGIN
	Settings.edge_scroll = true
	game._touch_mode = false
	game._mouse_inside = true
	check(game.edge_scroll_dir(screen * 0.5, screen) == Vector2.ZERO, "souris au milieu : la caméra ne bouge pas")
	check(game.edge_scroll_dir(Vector2(m - 1.0, 270), screen) == Vector2.LEFT, "contre le bord gauche : vers la gauche")
	check(game.edge_scroll_dir(Vector2(screen.x - 1.0, 270), screen) == Vector2.RIGHT, "contre le bord droit : vers la droite")
	check(game.edge_scroll_dir(Vector2(480, 1), screen) == Vector2.UP, "contre le haut : vers le haut")
	check(game.edge_scroll_dir(Vector2(480, screen.y - 1.0), screen) == Vector2.DOWN, "contre le bas : vers le bas")
	check(game.edge_scroll_dir(Vector2(0, 0), screen) == Vector2(-1, -1), "dans un coin : en diagonale")
	check(game.edge_scroll_dir(Vector2(m + 20.0, 270), screen) == Vector2.ZERO, "à %d px du bord : rien" % int(m + 20.0))
	check(game.edge_scroll_dir(Vector2(-5, 270), screen) == Vector2.ZERO, "souris hors de la fenêtre : rien")
	game._mouse_inside = false
	check(game.edge_scroll_dir(Vector2(0, 270), screen) == Vector2.ZERO, "après la sortie de la souris : rien")
	game._mouse_inside = true
	game._touch_mode = true
	check(game.edge_scroll_dir(Vector2(0, 270), screen) == Vector2.ZERO, "au doigt : rien")
	game._touch_mode = false
	Settings.edge_scroll = false
	check(game.edge_scroll_dir(Vector2(0, 270), screen) == Vector2.ZERO, "réglage coupé : rien")
	# le réglage est dans le menu de la partie
	game._game_menu.open()
	await frames(1)
	check(game._game_menu.edge_check != null and game._game_menu.edge_check.is_visible_in_tree(),
		"le menu propose « %s »" % game._game_menu.edge_check.text)
	game._game_menu.visible = false
	# en vrai : la caméra glisse du côté de la souris, à la vitesse du clavier
	Settings.edge_scroll = true
	var cam: Camera2D = game._camera
	cam.position = Vector2((cam.get("cam_limit_left") + cam.get("cam_limit_right")) * 0.5,
		(cam.get("cam_limit_top") + cam.get("cam_limit_bottom")) * 0.5)
	var start: Vector2 = cam.position
	get_viewport().warp_mouse(Vector2(1, get_viewport().get_visible_rect().size.y * 0.5))
	await frames(2)
	# sans écran, la souris reste où elle est (souvent dans le coin) : on
	# vérifie que la caméra part du côté que dit edge_scroll_dir
	var mouse: Vector2 = get_viewport().get_mouse_position()
	var want: Vector2 = game.edge_scroll_dir(mouse, get_viewport().get_visible_rect().size)
	cam.position = start
	game._move_camera_keyboard(0.5)
	var moved: Vector2 = cam.position - start
	Settings.edge_scroll = false
	if want == Vector2.ZERO:
		check(moved == Vector2.ZERO, "souris loin des bords : la caméra reste")
		return
	check(moved.length() > 50.0 and moved.normalized().dot(want.normalized()) > 0.99,
		"la caméra glisse du côté de la souris (souris %s, %d px en une demi-seconde)" % [str(mouse), int(moved.length())])
