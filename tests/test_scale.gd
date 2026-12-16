extends "res://tests/base_test.gd"

## L'échelle du monde (#124) : le jeu pense en mètres. Une tuile fait 3 m,
## un humain 1,65 m (50 pixels), et l'on marche aussi vite vers le bas de
## l'écran que vers la droite. Animaux et ressources à leur taille (#127),
## un petit animal reste facile à toucher au doigt.

func run() -> void:
	game.clock.running = false
	game.clock.skip_to(0.3)
	_check_rules()
	_check_sizes()
	await _check_touch_small()
	await _check_walk()

func _check_rules() -> void:
	check(is_equal_approx(Echelle.metres_per_tile(), 3.0) and is_equal_approx(Echelle.pixels_per_metre(), 30.0),
		"une tuile fait 3 m, un mètre 30 pixels de haut (resources/echelle.cfg)")
	check(roundi(Echelle.height_px(1.65)) == 50, "un humain de 1,65 m fait 50 pixels de haut, comme avant")
	check(is_equal_approx(Echelle.metres(4.0), 12.0) and is_equal_approx(Echelle.tiles(9.0), 3.0),
		"4 tuiles font 12 m ; 9 m font 3 tuiles")
	var right: float = Echelle.pixels_per_ground_metre(Vector2.RIGHT)
	var down: float = Echelle.pixels_per_ground_metre(Vector2.DOWN)
	check(absf(right - 30.17) < 0.1 and absf(down - 15.08) < 0.1,
		"au sol, un mètre vaut environ 30 pixels vers la droite et 15 vers le bas (%s, %s)" % [
			SelectionPanel._decimal(right, 1), SelectionPanel._decimal(down, 1)])
	check(is_equal_approx(Echelle.ground_distance(game._tile_to_screen(2, 3), game._tile_to_screen(5, 7)), 15.0),
		"la distance au sol se mesure en tuiles : 3 et 4 tuiles d'écart font 15 m")
	check(game.MAP_W == 32 and game.MAP_H == 32, "les tests jouent sur une carte fixe de 32 × 32 tuiles")
	check(is_equal_approx(Distances.metres("meute", "laisse"), 18.0) and is_equal_approx(BoarPack.LEASH_TILES, 6.0)
		and is_equal_approx(Human.NEXT_RESOURCE_TILES, 4.0) and game.DEN_MIN_TC_DISTANCE == 9,
		"les distances se règlent en mètres (resources/distances.cfg) : la laisse des meutes, 18 m, fait 6 tuiles")
	var v: Dictionary = UnitStats.class_sheet("villageois")
	check(is_equal_approx(float(v.get("vitesse")), 4.0) and int(v.get("vision")) == 12,
		"fiche du villageois en mètres : 4 m/s, vue à 12 m")

## Même vitesse au sol dans toutes les directions : avant #124, on allait
## deux fois plus vite vers le bas de l'écran.
func _check_walk() -> void:
	var v: Human = game._villagers[0]
	var start: Vector2 = game._tile_to_screen(14, 4)
	var d_right: float = await _walk(v, start, start + Vector2(2000.0, 0.0))
	var d_down: float = await _walk(v, start, start + Vector2(0.0, 2000.0))
	var expected: float = v.move_speed
	check(absf(d_right - expected) < expected * 0.15 and absf(d_down - expected) < expected * 0.15,
		"en une seconde, il fait environ %s m vers la droite comme vers le bas (%s m, %s m)" % [
			SelectionPanel._decimal(expected, 1), SelectionPanel._decimal(d_right, 1), SelectionPanel._decimal(d_down, 1)])

## Mètres parcourus au sol en une seconde de marche, de `from` vers `to`.
func _walk(v: Human, from: Vector2, to: Vector2) -> float:
	v.stop()
	v.position = from
	await frames(2)
	v.move_to(to)
	await frames(1)
	var p0: Vector2 = v.position
	await wait_until(func() -> bool: return false, 1.0)
	return Echelle.ground_distance(p0, v.position)

## Hauteur des pixels opaques d'un dessin, en mètres à l'écran.
func _metres(path: String, k: float) -> float:
	var img: Image = (load(path) as Texture2D).get_image()
	var top: int = -1
	var bottom: int = -1
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.8:
				if top < 0:
					top = y
				bottom = y
				break
	return float(bottom - top + 1) * k / Echelle.pixels_per_metre()

func _check_sizes() -> void:
	var u: String = "res://assets/shared/units/"
	var r: String = "res://assets/shared/resources/"
	var sizes: Array = [
		["le lapin", _metres(u + "rabbit_idle.png", Rabbit.SPRITE_SCALE), 0.3],
		["le cerf, bois compris", _metres(u + "deer_idle.png", Deer.SPRITE_SCALE), 1.75],
		["le chevalier à cheval", _metres(u + "knight.png", Knight.SPRITE_SCALE), 2.4],
		["le rocher d'or", _metres(r + "gold_rock.png", ResourceNode.SPRITE_SCALE * ResourceNode.ROCK_SCALE), 2.55],
		["la carrière de pierre", _metres(r + "stone_rock.png", ResourceNode.SPRITE_SCALE * ResourceNode.ROCK_SCALE), 2.55],
		["le buisson de baies", _metres(r + "berry_bush.png", ResourceNode.SPRITE_SCALE * ResourceNode.BUSH_SCALE), 1.2],
	]
	for row: Array in sizes:
		check(absf(row[1] - row[2]) < 0.1, "%s mesure %s m à l'écran" % [row[0], SelectionPanel._decimal(row[1], 2)])
	var rock := ResourceNode.new()
	rock.resource_type = ResourceNode.Type.GOLD
	rock.position = Vector2(-5000, 0)
	game._units_container.add_child(rock)
	var shape: PackedVector2Array = rock.get_hit_shape()
	var width: float = 0.0
	for p: Vector2 in shape:
		width = maxf(width, absf(p.x) * 2.0)
	var outside: bool = true
	for i in ResourceNode.SLOT_COUNT:
		outside = outside and not Geometry2D.is_point_in_polygon(rock._slot(i), shape)
	check(width > 80.0 and outside,
		"la zone de clic du rocher grandit avec lui (%d pixels de large) ; les récolteurs se placent autour, hors du rocher" % roundi(width))
	rock.queue_free()

func _check_touch_small() -> void:
	var bunny := Rabbit.new()
	bunny.position = game._tile_to_screen(20, 4)
	game._units_container.add_child(bunny)
	await frames(1)
	bunny.stop()
	cam.zoom = Vector2(0.5, 0.5)
	cam.position = bunny.position
	await frames(2)
	# à 15 pixels d'écran du lapin : hors de son dessin, dans le carré de 44
	var near: Vector2 = bunny.position + bunny.hit_rect.get_center() + Vector2(30.0, 0.0)
	game._touch_mode = true
	var touched: Unit = game._hostile_unit_at(near)
	game._touch_mode = false
	var clicked: Unit = game._hostile_unit_at(near)
	check(touched == bunny and clicked == null,
		"au doigt, le lapin se touche dans un carré de 44 pixels d'écran ; à la souris, seulement sur son dessin")
	cam.zoom = Vector2.ONE
	bunny.queue_free()

func suite_name() -> String:
	return "test_scale"
