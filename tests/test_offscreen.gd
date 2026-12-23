extends "res://tests/base_test.gd"

## La fluidité d'une grande ville (22/12) : les raccourcis ne changent rien à
## ce qu'on voit. Le calcul « qui cache qui » rend la même réponse que le
## calcul complet, et tout arbre visible à l'écran est bien dessiné.

func wants_mode() -> String:
	return "histoire"

func wants_landscape() -> bool:
	return true

func wants_tree_sizes() -> bool:
	return true

func test_map_size() -> Vector2i:
	return Vector2i(192, 192)

func run() -> void:
	await frames(3)
	test_same_covers()
	await test_visible_trees_are_drawn()
	await test_newcomers()

## Le test du moteur se trompe parfois (un point sur deux millions) : il voit
## dans la silhouette un point qui est hors du rectangle qui la contient.
func _in_shape(p: Vector2, shape: PackedVector2Array) -> bool:
	var around := Rect2(shape[0], Vector2.ZERO)
	for corner: Vector2 in shape:
		around = around.expand(corner)
	return around.has_point(p) and Geometry2D.is_point_in_polygon(p, shape)

## Le calcul complet, sans aucun raccourci : chaque personnage contre chaque
## arbre et chaque bâtiment.
func _slow_covers() -> Dictionary:
	var out: Dictionary = {}
	for h: Human in game._villagers + game._foes:
		if not is_instance_valid(h) or h.is_dead() or not h.visible:
			continue
		for n: ResourceNode in game.resources_in(Rect2(h.position + game.COVER_ZONE.position, game.COVER_ZONE.size)):
			if not n.is_tree() or n.is_depleted() or n._sprite == null or n.position.y <= h.position.y:
				continue
			for probe: Vector2 in game.SEE_THROUGH_PROBES:
				if _in_shape(h.position + probe - n.position, n.get_hit_shape()):
					out[n._sprite] = true
		for b: Building in get_tree().get_nodes_in_group(Building.GROUP):
			if not b.built or b.is_walkable() or b._sprite == null or b.position.y <= h.position.y \
					or (h.is_in_ruin() and h.shelter_building() == b):
				continue
			for probe: Vector2 in game.SEE_THROUGH_PROBES:
				if b.contains_point(h.position + probe):
					out[b._sprite] = true
	return out

func test_same_covers() -> void:
	game.set_process(false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2212
	var trees: Array = game._resource_nodes.filter(func(n: ResourceNode) -> bool: return n.is_tree())
	var houses: Array = get_tree().get_nodes_in_group(Building.GROUP)
	var home: Dictionary = {}
	for h: Human in game._villagers:
		home[h] = h.position
	var same: bool = true
	var found: int = 0
	for turn in 12:
		# chacun derrière un arbre ou un bâtiment au hasard, jusqu'au bord du dessin
		for h: Human in home:
			var near: Node2D = (trees if rng.randf() < 0.5 else houses).pick_random()
			h.position = near.position + Vector2(rng.randf_range(-340.0, 340.0), rng.randf_range(-640.0, 60.0))
		if turn == 6:
			for k in 40:
				(trees[rng.randi() % trees.size()] as ResourceNode).collect(100000)
		var fast: Dictionary = game.find_covers()
		var slow: Dictionary = _slow_covers()
		found += slow.size()
		same = same and fast.size() == slow.size() and fast.has_all(slow.keys())
	for h: Human in home:
		h.position = home[h]
	check(found > 60, "des dessins cachent des personnages dans l'essai (%d)" % found)
	check(same, "le calcul rapide trouve les mêmes dessins que le calcul complet")
	game.set_process(true)

## Le dessin d'une ressource, dans le monde.
func _drawn_rect(n: ResourceNode) -> Rect2:
	return n._sprite.get_global_transform() * n._sprite.get_rect()

func test_visible_trees_are_drawn() -> void:
	var culler: OffscreenCuller = game._culler
	check(culler.draws(Vector2(-1.0e6, 0.0)), "sans mise en sommeil, tout est dessiné")
	game.sleep_offscreen = true
	var start: Vector2 = game._camera.position
	var zoom: Vector2 = game._camera.zoom
	var missing: int = 0
	var seen: int = 0
	var skipped: int = 0
	for z: float in [game._camera.zoom_min, 0.45, 1.0, 2.5]:
		for tile: Vector2i in [Vector2i(96, 96), Vector2i(0, 0), Vector2i(191, 100), Vector2i(60, 150)]:
			game._camera.zoom = Vector2(z, z)
			game._camera.position = IsoUtils.tile_to_screen(tile.x, tile.y)
			culler.update(game.view_rect())
			var view: Rect2 = game.view_rect()
			for n: ResourceNode in game._resource_nodes:
				if not is_instance_valid(n) or n._sprite == null:
					continue
				var drawn: bool = culler.draws(n.position)
				if view.intersects(_drawn_rect(n)):
					seen += 1
					missing += 0 if drawn else 1
				elif not drawn:
					skipped += 1
	check(seen > 100 and missing == 0, "tout ce qui touche l'écran est dessiné (%d vus, %d manquants)" % [seen, missing])
	check(skipped > 10000, "le moteur ignore le reste (%d)" % skipped)
	var hidden: int = game._resource_nodes.filter(func(n: Variant) -> bool: return is_instance_valid(n) and not n.visible).size()
	check(hidden == 0, "pour le jeu, aucun arbre n'est caché")
	game._camera.zoom = zoom
	game._camera.position = start
	await frames(2)

## Un arbre apparu ou déplacé prend l'état de sa nouvelle place.
func test_newcomers() -> void:
	var grid := SpatialGrid.new()
	var culler := OffscreenCuller.new(grid)
	var view := Rect2(0.0, 0.0, 800.0, 600.0)
	culler.update(view)
	check(culler.draws(Vector2(400.0, 300.0)) and not culler.draws(Vector2(9000.0, 300.0)), "dessiné à l'écran, ignoré au loin")
	var n := Node2D.new()
	add_child(n)
	var before: int = grid.version
	n.position = Vector2(9000.0, 300.0)
	grid.add(n)
	culler.update(view)
	check(culler._late.is_empty() and grid.version > before, "l'arrivée est prise en compte")
	n.free()
	culler.update(view)
	culler.update(Rect2())
	check(culler.draws(Vector2(9000.0, 300.0)), "la mise en sommeil coupée, tout revient")
	game.sleep_offscreen = false
	await frames(1)
