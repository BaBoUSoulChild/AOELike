extends "res://tests/base_test.gd"

## Grande carte : sol et performances (#130). L'herbe est un seul bloc dessiné
## par un shader ; les recherches de voisinage passent par un index en
## cases ; hors de l'écran, les dessins dorment ; le compteur d'images (F9)
## rappelle le budget.

func wants_sleep() -> bool:
	return true

func wants_ambience() -> bool:
	return true

## Une vraie grande carte : 192 × 192 tuiles (environ 576 m).
func test_map_size() -> Vector2i:
	return Vector2i(192, 192)

func run() -> void:
	game._narrator_box.close()
	_check_ground()
	_check_grid_rules()
	await _check_resource_index()
	await _check_sleep()
	_check_fps_budget()
	_check_fluidity_warning()

func _check_ground() -> void:
	var map: Node2D = game._map_container
	var sprites: int = 0
	for child: Node in map.get_children():
		if child is Sprite2D:
			sprites += 1
	check(game._grass != null and game._grass.get_parent() == map and sprites == 0,
		"192 × 192 tuiles : l'herbe est un seul bloc, plus une image par tuile (%d images)" % sprites)
	var poly: PackedVector2Array = game._grass.polygon
	check(poly.size() == 4 and poly[0].is_equal_approx(IsoUtils.tile_to_screen(-0.5, -0.5))
		and poly[2].is_equal_approx(IsoUtils.tile_to_screen(191.5, 191.5)),
		"le bloc d'herbe couvre toute la carte, d'un coin à l'autre")

## L'index rend les mêmes réponses qu'un parcours de toute la liste.
func _check_grid_rules() -> void:
	var grid := SpatialGrid.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 130
	var holder := Node2D.new()
	add_child(holder)
	var points: Array[Node2D] = []
	for i in 400:
		var p := Node2D.new()
		p.position = IsoUtils.tile_to_screen(rng.randf_range(0.0, 100.0), rng.randf_range(0.0, 100.0))
		holder.add_child(p)
		grid.add(p)
		points.append(p)
	var same: bool = true
	for k in 60:
		var from: Vector2 = IsoUtils.tile_to_screen(rng.randf_range(-10.0, 110.0), rng.randf_range(-10.0, 110.0))
		var radius: float = rng.randf_range(2.0, 30.0)
		var brute: Node2D = null
		var best: float = radius
		for p: Node2D in points:
			var d: float = IsoUtils.screen_to_tile(p.position - from).length()
			if d <= best:
				best = d
				brute = p
		var found: Object = grid.nearest(from, radius)
		if found != brute and not (found != null and brute != null and is_equal_approx(
				IsoUtils.screen_to_tile((found as Node2D).position - from).length(), best)):
			same = false
	check(same, "index en cases : la plus proche est la même qu'en parcourant tout (60 recherches)")
	var view := Rect2(IsoUtils.tile_to_screen(50, 50) - Vector2(480, 270), Vector2(960, 540))
	var missed: int = 0
	var in_rect: Array = grid.in_rect(view)
	for p: Node2D in points:
		if view.has_point(p.position) and not in_rect.has(p):
			missed += 1
	check(missed == 0 and in_rect.size() < points.size() / 2,
		"index en cases : tout ce qui est dans la vue est trouvé, sans tout parcourir (%d sur %d)" % [in_rect.size(), points.size()])
	grid.remove(points[0])
	check(not grid.has(points[0]) and grid.size() == 399, "un objet retiré quitte l'index")
	holder.queue_free()

func _check_resource_index() -> void:
	var index: SpatialGrid = ResourceNode.index
	var all_in: bool = index != null
	for n: ResourceNode in game._resource_nodes:
		if not index.has(n):
			all_in = false
	check(all_in and index.size() >= game._resource_nodes.size(),
		"chaque ressource est rangée dans l'index (%d)" % game._resource_nodes.size())
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, game._town_center.position)
	var before: int = index.size()
	game._resource_nodes.erase(tree)
	tree.queue_free()
	await frames(2)
	check(index.size() == before - 1, "une ressource enlevée quitte l'index")
	# beaucoup d'arbres : la recherche reste rapide
	for x in range(100, 160):
		for y in range(100, 160):
			if (x + y) % 2 == 0 and not game._occupied_tiles.has(Vector2i(x, y)):
				game._add_resource(ResourceNode.Type.WOOD, Vector2i(x, y))
	var from: Vector2 = IsoUtils.tile_to_screen(130.2, 130.4)
	var t0: int = Time.get_ticks_usec()
	var found: ResourceNode = null
	for i in 100:
		found = Human.next_resource(get_tree(), ResourceNode.Type.WOOD, from)
	var per_call: float = float(Time.get_ticks_usec() - t0) / 100.0
	log_line("%d ressources, ressource voisine en %.0f µs" % [game._resource_nodes.size(), per_call])
	check(found != null and IsoUtils.screen_to_tile(found.position - from).length() < 1.0,
		"%d ressources : la voisine est trouvée dans les cases d'à côté" % game._resource_nodes.size())

func _check_sleep() -> void:
	var near: Human = game._villagers[0]
	var far: Human = game._villagers[1]
	cam.position = near.position
	far.position = near.position + Vector2(4000.0, 0.0)
	await frames(3)
	check(near.is_awake() and not far.is_awake(),
		"hors de l'écran, un personnage dort : il vit, mais son dessin n'est plus animé")
	far.move_to(far.position + Vector2(200.0, 0.0))
	var frame_before: int = far._sprite.frame
	var tex_before: Texture2D = far._sprite.texture
	var start: Vector2 = far.position
	await frames(20)
	check(far.position != start and far._sprite.frame == frame_before and far._sprite.texture == tex_before,
		"le dormeur marche quand même (sa tâche continue), sans animation")
	far.stop()
	# le vent ne bouge que les arbres à l'écran : des arbres autour de la vue
	var c: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(cam.position))
	for dx in range(-6, 7, 3):
		for dy in range(-6, 7, 3):
			var t: Vector2i = c + Vector2i(dx, dy)
			if IsoUtils.in_bounds(t, Vector2i(game.MAP_W, game.MAP_H)) and not game._occupied_tiles.has(t):
				game._add_resource(ResourceNode.Type.WOOD, t)
	var amb: Ambience = game._ambience
	amb.start_gust()
	await frames(30)
	var awake: Array[ResourceNode] = amb.awake_trees()
	var view: Rect2 = game.view_rect(Ambience.AWAKE_MARGIN)
	var asleep_still: bool = true
	var moved_any: bool = false
	for n: ResourceNode in game._resource_nodes:
		if n.resource_type != ResourceNode.Type.WOOD:
			continue
		if not view.grow(400.0).has_point(n.position) and absf(n.get_sway()) > 0.0001:
			asleep_still = false
		if awake.has(n) and absf(n.get_sway()) > 0.0001:
			moved_any = true
	check(moved_any and asleep_still and awake.size() < game._resource_nodes.size() / 4,
		"le vent n'anime que les arbres à l'écran (%d sur %d)" % [awake.size(), game._resource_nodes.size()])

func _check_fps_budget() -> void:
	check(game.fps_target() == 60 and game.fps_text(58.4) == "58 images/s (objectif 60)",
		"F9 : le compteur rappelle le budget (60 images/s sur ordinateur, 30 sur mobile)")
	check(game.fps_color(60.0).g > 0.9 and game.fps_color(40.0).r > 0.9 and game.fps_color(12.0).g < 0.5,
		"vert si le budget est tenu, orange au-dessus de 30, rouge en dessous")

func _check_fluidity_warning() -> void:
	game.watch_fluidity(20.0, 10.0)
	check(not game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "fluidite"),
		"10 s sous le budget : le narrateur attend")
	game.watch_fluidity(20.0, 6.0)
	game.watch_fluidity(20.0, 60.0)
	var told: Array = game._narrator.chronicle.filter(func(e: Narrator.Entry) -> bool: return e.event == "fluidite")
	check(told.size() == 1 and (told[0] as Narrator.Entry).text.contains("20 images par seconde"),
		"15 s sous 60 %% du budget : le narrateur explique, une seule fois, comment alléger le jeu")
