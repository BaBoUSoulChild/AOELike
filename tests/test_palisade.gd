extends "res://tests/base_test.gd"

## La palissade du village (#193) : elle se tire en ligne à la souris, en deux
## taps au doigt ; aperçu et prix total, cases prises refusées, bâtisseurs
## répartis ; sa porte ne laisse passer que le village ; les pillards passent
## par la brèche, ou s'attaquent au mur s'il ferme tout.

var grid: PathGrid
var base: Vector2i

func run() -> void:
	game._narrator_box.close()
	grid = game.path_grid
	base = game.TC_TILE + Vector2i(9, -4)
	_clear_area()
	await frames(2)
	Engine.time_scale = 4.0
	await _check_menu()
	_check_shape()
	await _check_drag()
	await _check_blocked_and_poor()
	await _check_touch()
	await _check_gate_and_raid()
	await _check_breach()
	_check_family()
	Engine.time_scale = 1.0

func _at(dx: float, dy: float) -> Vector2:
	return IsoUtils.tile_to_screen(base.x + dx, base.y + dy)

func _clear_area() -> void:
	for n: ResourceNode in game._resource_nodes.duplicate():
		var t: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position)) - base
		if absi(t.x) <= 8 and absi(t.y) <= 8:
			game._resource_nodes.erase(n)
			game._occupied_tiles.erase(t + base)
			n.queue_free()

func _walls() -> Array[Wall]:
	var out: Array[Wall] = []
	for b: Building in game._buildings:
		if b is Wall:
			out.append(b as Wall)
	return out

func _remove_walls() -> void:
	for w: Wall in _walls():
		game._remove_wall(w)

func _crew(n: int, dx: float, dy: float) -> Array[Human]:
	var out: Array[Human] = []
	out.assign(game._villagers.slice(0, n))
	park_others(out)
	game._deselect_all()
	for i in n:
		out[i].stop()
		out[i].position = _at(dx, dy + i * 0.5)
		out[i].set_selected(true)
	game._selected_units.assign(out)
	return out

func _wall(dx: int, dy: int, id: String = "palissade") -> Wall:
	return game.restore_building(id, base + Vector2i(dx, dy), "bois", true) as Wall

## Un anneau de demi-côté 3 autour de `base`, une porte à l'ouest.
func _ring() -> void:
	for dx in range(-3, 4):
		for dy in range(-3, 4):
			if maxi(absi(dx), absi(dy)) == 3:
				_wall(dx, dy, "porte_palissade" if dx == -3 and dy == 0 else "palissade")

func _mouse(kind: String, at: Vector2) -> void:
	var screen: Vector2 = game.get_viewport().get_canvas_transform() * at
	if kind == "move":
		var m := InputEventMouseMotion.new()
		m.position = screen
		game._unhandled_input(m)
		return
	var b := InputEventMouseButton.new()
	b.button_index = MOUSE_BUTTON_RIGHT if kind == "right" else MOUSE_BUTTON_LEFT
	b.pressed = kind != "up"
	b.position = screen
	game._unhandled_input(b)

func _check_menu() -> void:
	check(BuildingCatalog.buildable().has("palissade") and BuildingCatalog.buildable().has("porte_palissade")
		and game._build_menu.get_button("palissade") != null, "la palissade et sa porte sont au menu « Construire »")
	_crew(1, 0, 0)
	await frames(5)
	var menu: BuildMenu = game._build_menu
	check(menu.visible and menu.get_global_rect().end.y <= game.get_viewport().get_visible_rect().size.y,
		"le menu « Construire » tient à l'écran, il défile s'il le faut (%s)" % menu.is_scrolling())
	await shot("menu-construire", _at(0, 0), 1.0)

func _check_shape() -> void:
	var line: Array[Vector2i] = game.line_tiles(Vector2i(2, 2), Vector2i(6, 0))
	check(line.size() == 7 and line[0] == Vector2i(2, 2) and line[4] == Vector2i(6, 2) and line[-1] == Vector2i(6, 0),
		"une ligne : le long côté d'abord, un seul coude")
	var touching: bool = true
	for i in range(1, line.size()):
		var d: Vector2i = line[i] - line[i - 1]
		touching = touching and absi(d.x) + absi(d.y) == 1
	check(touching and game.line_tiles(Vector2i(3, 3), Vector2i(3, 3)) == [Vector2i(3, 3)], "tous ses tronçons se touchent par un côté")

## À la souris : bouton enfoncé au premier pieu, relâché au dernier.
func _check_drag() -> void:
	var crew: Array[Human] = _crew(2, 0, -1)
	game._touch_mode = false
	game._wood = 200
	game.start_placement("palissade", "bois")
	_mouse("down", _at(2, -4))
	check(_walls().is_empty() and game.is_placing(), "le bouton s'enfonce : rien n'est encore posé")
	_mouse("move", _at(2, 4))
	check(game._ghost.line_count() == 9 and game.help_text().contains("9 tronçons, 90 bois"),
		"on tire : l'aperçu montre 9 tronçons et le prix total")
	await shot("palissade-apercu", _at(2, 0), 0.9)
	_mouse("right", _at(2, 4))
	check(game.is_placing() and game._ghost.line_count() == 0 and game._wood == 200, "clic droit : la ligne est abandonnée, pas la pose")
	_mouse("up", _at(2, 4))
	check(_walls().is_empty(), "et relâcher ne pose rien")
	_mouse("down", _at(2, -4))
	_mouse("move", _at(2, 1))
	_mouse("move", _at(2, 4))
	_mouse("up", _at(2, 4))
	var line: Array[Wall] = _walls()
	check(line.size() == 9 and game._wood == 110, "relâché : 9 chantiers, 90 bois payés d'un coup")
	check(game.is_placing(), "la pose continue pour la suite du mur")
	var targets: Array = crew.map(func(h: Human) -> Object: return h.get_build_target())
	check(targets[0] != null and targets[1] != null and targets[0] != targets[1], "les deux bâtisseurs se partagent la ligne")
	game.cancel_placement()
	var before: int = game._toasts.get_toasts().filter(func(t: Variant) -> bool: return t.text.contains("terminée")).size()
	check(await wait_until(func() -> bool: return line.all(func(w: Wall) -> bool: return w.built), 200.0),
		"ils bâtissent toute la ligne, un tronçon après l'autre")
	var after: int = game._toasts.get_toasts().filter(func(t: Variant) -> bool: return t.text.contains("terminée")).size()
	check(after - before <= 1, "un seul message quand la ligne est finie")
	check(line[4].links == 12 and grid.is_wall_at(line[4].position) and not line[4].wears, "reliés, ils ferment le passage et ne s'usent pas")
	# un clic sans glisser : un seul tronçon, comme pour la digue
	game.start_placement("palissade", "bois")
	_mouse("down", _at(3, 4))
	_mouse("up", _at(3, 4))
	check(_walls().size() == 10 and game.is_placing(), "un simple clic pose un seul tronçon")
	game.cancel_placement()
	for h: Human in crew:
		h.stop()
	_remove_walls()

func _check_blocked_and_poor() -> void:
	_crew(1, 0, 0)
	var tree: ResourceNode = game._add_resource(ResourceNode.Type.WOOD, base + Vector2i(2, 0))
	_wall(2, 2)
	game._wood = 100
	game.start_placement("palissade", "bois")
	_mouse("down", _at(2, -2))
	_mouse("move", _at(2, 3))
	var bad: int = game._ghost._line.values().count(false)
	check(game._ghost.line_count() == 4 and bad == 1, "un arbre dans la ligne : sa case est refusée ; un tronçon déjà là ne compte pas")
	_mouse("up", _at(2, 3))
	check(_walls().size() == 5 and game._wood == 60 and game.wall_at(base + Vector2i(2, 0)) == null, "les autres tronçons sont posés")
	game.cancel_placement()
	_remove_walls()
	tree.collect(tree.quantity)
	game._wood = 35
	game.start_placement("palissade", "bois")
	_mouse("down", _at(3, -2))
	_mouse("move", _at(3, 3))
	check(game.help_text().contains("réserves insuffisantes"), "l'aide prévient que les réserves ne suffisent pas")
	_mouse("up", _at(3, 3))
	check(_walls().size() == 3 and game._wood == 5 and not game.is_placing(), "la ligne s'arrête là où le bois manque")
	_remove_walls()
	await frames(2)

## Au doigt : un premier tronçon, un tap plus loin, « Poser » tire la ligne.
func _check_touch() -> void:
	_crew(1, 0, 0)
	game._touch_mode = true
	game._wood = 200
	game.start_placement("palissade", "bois")
	game.move_ghost(_at(2, -2))
	game.confirm_placement()
	game.move_ghost(_at(2, 3))
	check(game._ghost.line_count() == 5 and not game._place_confirm.disabled, "au doigt, un tap plus loin montre la ligne")
	game.confirm_placement()
	check(_walls().size() == 6 and game._ghost_tile == base + Vector2i(2, 4), "« Poser » la bâtit, le fantôme attend à la suite")
	game._on_place_cancel()
	check(not game.is_placing() and game._ghost.line_count() == 0, "« Annuler » termine le mur")
	game._touch_mode = false
	for v: Human in game._villagers:
		v.stop()
	_remove_walls()

func _check_gate_and_raid() -> void:
	_ring()
	await frames(2)
	var gate: Wall = game.wall_at(base + Vector2i(-3, 0))
	check(gate is PalisadeGate and gate.along_y() and not grid.is_blocked_at(gate.position), "la porte est ouverte au village")
	check(not gate.has_method("holds_water") and game.dike_at(gate.tiles[0]) == null, "une palissade n'arrête pas l'eau")
	var v: Human = _crew(1, -6, 0)[0]
	var who: Array[Human] = [v]
	check(game._handle_move(_at(0, 0), who), "l'ordre d'entrer est accepté")
	var opened: Array[bool] = [false]
	await wait_until(func() -> bool:
		if gate.is_open and not opened[0]:
			opened[0] = true
		return not v._moving, 40.0)
	check(opened[0] and v.position.distance_to(_at(0, 0)) < 40.0, "il passe par la porte, qui s'ouvre")
	await shot("palissade-anneau", _at(0, 0), 0.8)
	# un pillard dehors, l'anneau fermé : il s'en prend au mur
	var foe: Human = game.spawn_foe("pillard", _at(-7, 2))
	foe.attack(v, false)
	var inside: Array[bool] = [false]
	var sieged: bool = await wait_until(func() -> bool:
		var t: Vector2 = IsoUtils.screen_to_tile(foe.position) - Vector2(base)
		if maxf(absf(t.x), absf(t.y)) < 2.6:
			inside[0] = true
		return foe.get_siege_target() is Wall, 40.0)
	check(sieged and not inside[0], "tout est fermé : le pillard attaque la palissade")
	foe.health.kill()
	_remove_walls()
	await frames(2)

func _check_breach() -> void:
	_ring()
	await frames(2)
	var house: Building = game.restore_building("maison", base + Vector2i(-1, -1), "bois", true)
	_crew(1, -12, 8)[0].stop()
	var hole: Wall = game.wall_at(base + Vector2i(3, 1))
	hole.health.kill()
	await frames(2)
	check(hole.is_ruined() and not grid.is_blocked_at(hole.position), "un tronçon abattu ouvre une brèche")
	# il voit le mur de près, mais son but est derrière : il passe par le trou
	var foe: Human = game.spawn_foe("pillard", _at(0, -6))
	foe.raid(house.position)
	var hit_wall: Array[bool] = [false]
	var reached: bool = await wait_until(func() -> bool:
		if foe.get_siege_target() is Wall:
			hit_wall[0] = true
		return foe.get_siege_target() == house and foe.tiles_to_building(house) < 1.0, 60.0)
	check(reached and not hit_wall[0], "un pillard contourne le mur et entre par la brèche")
	foe.health.kill()
	# on referme : un tronçon neuf prend la place de la ruine
	check(game.can_place("palissade", hole.tiles[0]), "la brèche peut être rebâtie")
	var again := game.place_building("palissade", hole.tiles[0], [] as Array[Human], "bois") as Wall
	check(game.wall_at(again.tiles[0]) == again and grid.is_wall_at(again.position), "et le chantier la referme")
	# la sauvegarde garde le mur et sa porte
	var saved: Array = SaveGame.capture(game)["batiments"]
	check(saved.filter(func(e: Dictionary) -> bool: return str(e["id"]) == "palissade").size() == 23
		and saved.any(func(e: Dictionary) -> bool: return str(e["id"]) == "porte_palissade"), "la sauvegarde garde le mur et sa porte")
	game._unregister_building(house)
	house.queue_free()
	_remove_walls()

## Digue et palissade ne se dessinent pas l'une vers l'autre.
func _check_family() -> void:
	var a: Wall = _wall(0, 0)
	var b: Wall = _wall(1, 0)
	var d := game.restore_building("digue", base + Vector2i(2, 0), "pierre", true) as Wall
	check(a.links == 1 and b.links == 2 and d.links == 0, "chaque mur se relie aux siens")
	check(not game.can_place("porte_digue", a.tiles[0]) and game.can_place("porte_palissade", a.tiles[0]),
		"une porte ne remplace qu'un tronçon de son mur")
	_remove_walls()
