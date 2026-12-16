extends "res://tests/base_test.gd"

## L'échelle du monde (#124) : le jeu pense en mètres. Une tuile fait 3 m,
## un humain 1,65 m (50 pixels), et l'on marche aussi vite vers le bas de
## l'écran que vers la droite.

func run() -> void:
	game.clock.running = false
	game.clock.skip_to(0.3)
	_check_rules()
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

func suite_name() -> String:
	return "test_scale"
