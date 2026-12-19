extends "res://tests/base_test.gd"

## Mini-carte (#134) : en bas à droite, le pays en losange (sol, forêts,
## collines, arbres, rochers, grottes), les bâtiments, les personnages et
## le cadre de la vue ; cliquer ou toucher déplace la caméra ; clic droit
## envoie la sélection ; plus grande au doigt ; masquable.

var mm: MiniMap

func wants_landscape() -> bool:
	return true

func wants_wildlife() -> bool:
	return true

func test_map_size() -> Vector2i:
	return Vector2i(96, 96)

func test_seed() -> int:
	return 4242

func run() -> void:
	game._narrator_box.close()
	mm = game._mini_map
	MiniMap.hidden_by_player = false
	_check_place()
	_check_background()
	_check_layers()
	await _check_jump()
	await _check_order()
	await _check_touch()
	await _check_toggle()

func _check_place() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var r := Rect2(mm.global_position, mm.size)
	check(mm != null and mm.visible and mm.is_shown(), "une mini-carte, montrée au départ")
	check(r.end.x <= view.x and r.end.x > view.x - 20.0 and r.end.y <= view.y + game._help.offset_top,
		"en bas à droite, au-dessus de la barre d'aide (%s)" % r)
	check(mm.diamond_width == MiniMap.WIDTH_MOUSE and is_equal_approx(mm.size.y, mm.diamond_width / 2.0 + MiniMap.BUTTON_HEIGHT + 4.0),
		"un losange de %d × %d pixels, tourné comme la vue" % [roundi(mm.diamond_width), roundi(mm.diamond_width / 2.0)])
	var t := Vector2(17.3, 52.8)
	check(mm.local_to_tile(mm.tile_to_local(t)).is_equal_approx(t), "un point de la mini-carte retombe sur sa tuile")

## Le fond : sol du plan, arbres, rochers, grottes.
func _check_background() -> void:
	var g: MapGen = game.plan
	var tree_ok: bool = false
	var forest_ok: bool = false
	var hill_ok: bool = false
	for n: ResourceNode in game._resource_nodes:
		var t: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position))
		if n.resource_type == ResourceNode.Type.WOOD and not n.is_depleted():
			tree_ok = mm.base_color(t) == MiniMap.COLOR_TREE
			break
	for y in g.height:
		for x in g.width:
			var t := Vector2i(x, y)
			if g.thing_at(t) == MapGen.Thing.NONE and not game._occupied_tiles.has(t):
				if g.ground_at(t) == MapGen.Ground.FOREST and not forest_ok:
					forest_ok = mm.base_color(t) == MiniMap.COLOR_FOREST
				elif g.ground_at(t) == MapGen.Ground.HILL and not hill_ok:
					hill_ok = mm.base_color(t) == MiniMap.COLOR_HILL
	check(tree_ok and forest_ok and hill_ok, "le fond : arbres, sol de forêt plus sombre, collines plus claires")
	var gold: ResourceNode = nearest_resource(ResourceNode.Type.GOLD, game._town_center.position)
	var gt: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(gold.position))
	check(mm.base_color(gt) == MiniMap.COLOR_GOLD, "les rochers d'or en abricot")
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, game._town_center.position)
	var tt: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(tree.position))
	tree.collect(tree.quantity)
	check(mm.base_color(tt) == mm.ground_color(tt), "un arbre abattu disparaît de la mini-carte")
	if not game.get_caves().is_empty():
		var cave: Cave = game.get_caves()[0]
		check(mm.base_color(cave.origin + Vector2i(3, 3)) == MiniMap.COLOR_CAVE, "les grottes en taupe rosé")

## Par-dessus : bâtiments, personnages, cadre de la vue.
func _check_layers() -> void:
	var buildings: Array = game._mini_map_buildings()
	check(buildings.any(func(b: Array) -> bool: return b[1] == TownCenter.FOOTPRINT_TILES and b[2] == MiniMap.COLOR_BUILDING),
		"la Maison commune en bleu")
	var units: Array = game._mini_map_units()
	var own: int = units.filter(func(u: Array) -> bool: return u[1] == MiniMap.COLOR_VILLAGER).size()
	var wild: int = units.filter(func(u: Array) -> bool: return u[1] == MiniMap.COLOR_WILD).size()
	check(own == game._villagers.size() and wild > 0, "les personnages en blanc (%d), les sangliers en rouge (%d)" % [own, wild])
	var view: Rect2 = game.view_rect(0.0)
	var c: Vector2 = mm.world_to_local(view.get_center())
	check(mm.on_map(c) and c.distance_to(mm.world_to_local(game._camera.position)) < 2.0, "le cadre de la vue est centré sur la caméra")

func _click(local: Vector2, button: MouseButton, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = pressed
	e.position = local
	mm._gui_input(e)

## Un clic, puis un glissé : la caméra suit.
func _check_jump() -> void:
	var target := Vector2(70.5, 30.5)
	var p: Vector2 = mm.tile_to_local(target)
	_click(p, MOUSE_BUTTON_LEFT, true)
	await frames(1)
	var want: Vector2 = IsoUtils.tile_to_screen(target.x - 0.5, target.y - 0.5)
	check(game._camera.position.distance_to(want) < 2.0, "un clic sur la mini-carte : la vue s'y rend")
	var drag := InputEventMouseMotion.new()
	drag.position = mm.tile_to_local(Vector2(60.5, 40.5))
	mm._gui_input(drag)
	_click(drag.position, MOUSE_BUTTON_LEFT, false)
	check(game._camera.position.distance_to(IsoUtils.tile_to_screen(60.0, 40.0)) < 2.0, "en glissant, la vue suit")
	await shot("vue", game._camera.position, 1.0)

## Clic droit avec un villageois sélectionné : il y va.
func _check_order() -> void:
	var v: Human = game._villagers[0]
	game._deselect_all()
	v.set_selected(true)
	var tile: Vector2i = game.TC_TILE + Vector2i(0, 14)
	clear_resources_at(game._tile_to_screen(tile.x, tile.y))
	_click(mm.tile_to_local(Vector2(tile) + Vector2(0.5, 0.5)), MOUSE_BUTTON_RIGHT, true)
	await frames(2)
	check(v._moving and Echelle.ground_distance(v._target, game._tile_to_screen(tile.x, tile.y)) < 12.0,
		"clic droit sur la mini-carte : le villageois sélectionné y va")
	v.stop()
	game._deselect_all()

## Au doigt : plus grande, et le doigt posé dessus ne fait pas glisser la vue.
func _check_touch() -> void:
	game._touch_mode = true
	await frames(2)
	check(mm.diamond_width == MiniMap.WIDTH_TOUCH, "au doigt, plus grande : %d pixels de large" % roundi(mm.diamond_width))
	var cam: Node = game._camera
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.index = 0
	touch.position = mm.global_position + mm.tile_to_local(Vector2(48, 48))
	cam._handle_touch(touch)
	check((cam.get("_touch_points") as Dictionary).is_empty(), "un doigt posé sur la mini-carte ne fait pas glisser la vue")
	touch.position = mm.tile_to_local(Vector2(48, 48))
	mm._gui_input(touch)
	check(game._camera.position.distance_to(IsoUtils.tile_to_screen(47.5, 47.5)) < 2.0, "toucher la mini-carte : la vue s'y rend")
	touch.pressed = false
	mm._gui_input(touch)
	game._touch_mode = false
	await frames(2)

## Le bouton « Carte » (et la touche M) la cache et la remontre.
func _check_toggle() -> void:
	mm._toggle.pressed.emit()
	await frames(1)
	check(not mm.is_shown() and not mm.on_map(mm.tile_to_local(Vector2(48, 48))), "le bouton « Carte » la cache")
	check(game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "minicarte_cachee"),
		"le narrateur dit comment la remontrer")
	game.toggle_mini_map()
	check(mm.is_shown(), "la touche M la remontre")
