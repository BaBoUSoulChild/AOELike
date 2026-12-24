extends "res://tests/base_test.gd"

## Les boutons « ✓ Poser » et « ✕ Annuler » au doigt (#207) : grands, vert et
## rouge sourd, en bas au centre ; rien ne les couvre (barre d'aide,
## narrateur, mini-carte, fiche) ; « Poser » est grisé quand l'emplacement
## est refusé.

const LONG_TEXT: String = "Cet arbre est entièrement coupé : il n'en reste qu'une souche. Les villageois qui y travaillaient passent d'eux-mêmes à un arbre voisin."

var v: Human
var free: Vector2i

func run() -> void:
	game._narrator_box.close()
	game._wood = 5000
	v = game._villagers[0]
	free = free_site("maison", game.TC_TILE + Vector2i(4, -1))
	await _check_mouse()
	await _check_look()
	await _check_refused()
	var before: Vector2i = get_window().size
	for screen: Vector2i in [Vector2i(960, 540), Vector2i(844, 390), Vector2i(1280, 720), Vector2i(390, 844)]:
		get_window().size = screen
		await frames(4)
		await _check_screen("%d × %d" % [screen.x, screen.y])
	get_window().size = before
	await frames(4)
	await _check_taps()
	game._touch_mode = false
	game._deselect_all()

func _start() -> void:
	game.cancel_placement()
	game._deselect_all()
	v.set_selected(true)
	game._selected_units.assign([v])
	game._touch_mode = true
	game.start_placement("maison")
	_aim(free)

func _aim(tile: Vector2i) -> void:
	game.move_ghost(game.footprint_center(tile, BuildingCatalog.footprint_tiles("maison")))

func _check_mouse() -> void:
	_start()
	game._touch_mode = false
	await frames(2)
	check(not game._place_confirm.visible and not game._place_cancel.visible, "à la souris : pas de boutons de pose")
	game.cancel_placement()

func _check_look() -> void:
	_start()
	await frames(2)
	var ok: Button = game._place_confirm
	var no: Button = game._place_cancel
	check(ok.is_visible_in_tree() and no.is_visible_in_tree() and not ok.disabled, "au doigt, emplacement libre : les deux boutons, « Poser » actif")
	check(ok.size.y >= 56.0 and no.size.y >= 56.0, "au moins 56 pixels de haut (%d)" % roundi(ok.size.y))
	var green: StyleBoxFlat = ok.get_theme_stylebox("normal") as StyleBoxFlat
	var red: StyleBoxFlat = no.get_theme_stylebox("normal") as StyleBoxFlat
	check(green.bg_color.g > green.bg_color.r and red.bg_color.r > red.bg_color.g
		and green.border_width_top > 0 and red.border_width_top > 0, "« Poser » en vert, « Annuler » en rouge, avec un contour")

func _check_refused() -> void:
	_aim(game.TC_TILE)
	check(game._place_confirm.disabled and not game._place_cancel.disabled, "emplacement refusé : « Poser » est grisé, « Annuler » non")
	check(game.help_text().contains(game.MSG_NO_ROOM), "la barre d'aide dit pourquoi")
	await frames(2)
	await shot("refuse", game._ghost.position, 1.0)
	_aim(free)
	check(not game._place_confirm.disabled and game.help_text().contains("✓ Poser"), "emplacement libre : « Poser » revient")
	# l'emplacement se prend sans que le fantôme bouge
	game._occupied_tiles[free] = true
	await frames(2)
	check(game._place_confirm.disabled and not game._ghost.valid, "la tuile vient d'être prise : fantôme rouge, « Poser » grisé")
	game._occupied_tiles.erase(free)
	await frames(2)
	check(not game._place_confirm.disabled and game._ghost.valid, "la tuile se libère : « Poser » revient sans nouveau tap")

func _check_screen(what: String) -> void:
	_start()
	var e := Narrator.Entry.new()
	e.event = "essai"
	e.text = LONG_TEXT
	game._narrator_box.say(e)
	await frames(4)
	var ok: Rect2 = game._place_confirm.get_global_rect()
	var no: Rect2 = game._place_cancel.get_global_rect()
	var view := Rect2(Vector2.ZERO, game.get_viewport().get_visible_rect().size)
	check(view.encloses(ok) and view.encloses(no) and not ok.intersects(no) and ok.position.y > view.size.y / 2.0,
		"%s : les deux boutons sont à l'écran, en bas, côte à côte" % what)
	check(ok.end.y <= game._help.get_global_rect().position.y and no.end.y <= game._help.get_global_rect().position.y,
		"%s : au-dessus de la barre d'aide" % what)
	var hit: String = ""
	for c: Control in [game._narrator_box, game._mini_map, game._selection_panel, game._help, game._toasts]:
		if c.is_visible_in_tree() and (c.get_global_rect().intersects(ok) or c.get_global_rect().intersects(no)):
			hit += " " + c.name
	check(hit == "", "%s : ni le narrateur, ni la mini-carte, ni la fiche ne les couvrent%s" % [what, hit])
	await shot("pose_" + what.replace(" × ", "x"), game._ghost.position, 1.0)
	game._narrator_box.close()
	game.cancel_placement()

## Un vrai tap sur chaque bouton : il agit, et ne déplace pas le fantôme.
func _tap(b: Button) -> void:
	var at: Vector2 = game.get_viewport().get_screen_transform() * b.get_global_rect().get_center()
	for down: bool in [true, false]:
		var t := InputEventScreenTouch.new()
		t.position = at
		t.pressed = down
		Input.parse_input_event(t)
		await frames(2)

func _check_taps() -> void:
	_start()
	_aim(game.TC_TILE)
	await frames(2)
	var tile: Vector2i = game._ghost_tile
	var count: int = game._buildings.size()
	await _tap(game._place_confirm)
	check(game.is_placing() and game._ghost_tile == tile and game._buildings.size() == count,
		"tap sur « Poser » grisé : rien n'est posé, le fantôme ne bouge pas")
	await _tap(game._place_cancel)
	check(not game.is_placing() and not game._place_cancel.visible, "tap sur « Annuler » : la pose s'arrête")
	_start()
	await frames(2)
	await _tap(game._place_confirm)
	check(not game.is_placing() and game._buildings.size() == count + 1 and game._buildings[-1].tiles.has(free),
		"tap sur « Poser » : le chantier est posé à l'endroit choisi")
	v.stop_build()
