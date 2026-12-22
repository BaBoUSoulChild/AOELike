extends "res://tests/base_test.gd"

## La volée de flèches (#247), commune au navire de guerre et à l'archer : elle
## suit une courbe en cloche, ne blesse qu'à l'arrivée, suit une cible qui
## marche, ne touche pas une cible morte en route, et se range par profondeur
## avec les arbres et les bâtiments.

var layer: Node2D
var shooter: Human

func run() -> void:
	game._narrator_box.close()
	layer = game._units_container
	park_others([])
	shooter = _human("artisan", _at(0.0, 0.0))
	await _check_curve()
	await _check_moving_target()
	await _check_dead_on_the_way()
	await _check_shooter_gone()
	await _check_fire()

func _at(dx: float, dy: float) -> Vector2:
	return IsoUtils.tile_to_screen(game.TC_TILE.x + 8 + dx, game.TC_TILE.y - 6 + dy)

func _human(class_id: String, at: Vector2) -> Human:
	return game._adopt_human(game._make_human(class_id), at)

## Un ennemi qui ne bouge pas.
func _foe(at: Vector2) -> Human:
	var u: Human = game.spawn_foe("pillard", at)
	u.vigilant = false
	u.set_process(false)
	return u

func _simple(target: Node2D, damage: float, seconds: float = 0.6) -> Volley:
	var v: Volley = Volley.make(shooter, target, damage, shooter.position)
	v.from_lift = 25.0
	v.flight_time = seconds
	return v.launch(layer)

func _check_curve() -> void:
	var foe: Human = _foe(_at(5.0, 0.0))
	var hp: float = foe.health.hp
	var v: Volley = _simple(foe, 7.0)
	v.set_process(false)  # on avance la volée à la main, image par image
	var landings: Array[bool] = []
	v.landed.connect(func(_v: Volley, hit: bool) -> void: landings.append(hit))
	check(v.y_sort_enabled and v.get_child_count() == 1 and v.get_child(0) is Volley.Shaft,
		"une flèche part, rangée par profondeur avec les arbres et les bâtiments")
	check(v.lift_at(0.5) > v.lift_at(0.0) + 30.0 and v.lift_at(0.5) > v.lift_at(1.0) + 30.0,
		"elle vole en cloche : %d px de haut au milieu, %d au départ" % [roundi(v.lift_at(0.5)), roundi(v.lift_at(0.0))])
	v._process(0.3)
	var s := v.get_child(0) as Volley.Shaft
	check(s.visible and s.position.is_equal_approx(shooter.position.lerp(foe.position, 0.5))
		and is_equal_approx(s.lift, v.lift_at(0.5)), "à mi-chemin, elle est rangée au-dessus du sol qu'elle survole")
	check(foe.health.hp == hp and not v.has_landed(), "en vol, elle ne blesse personne")
	v._process(0.29)
	check(foe.health.hp == hp and landings.is_empty(), "juste avant l'arrivée, toujours pas")
	v._process(0.02)
	check(is_equal_approx(hp - foe.health.hp, 7.0) and landings == [true], "arrivée : −7 PV")
	v._process(0.2)
	check(is_equal_approx(hp - foe.health.hp, 7.0) and landings.size() == 1, "une seule fois")
	v.set_process(true)
	var gone: bool = await wait_until(func() -> bool: return not is_instance_valid(v), 4.0)
	check(gone, "puis elle disparaît")
	foe.health.kill()

func _check_moving_target() -> void:
	var foe: Human = _foe(_at(5.0, 0.0))
	var hp: float = foe.health.hp
	var v: Volley = _simple(foe, 3.0)
	foe.position = _at(5.0, 2.0)
	await wait_until(func() -> bool: return v.has_landed(), 2.0)
	check(v.to.is_equal_approx(foe.position) and foe.health.hp < hp, "la cible marche : la flèche la suit")
	foe.health.kill()

func _check_dead_on_the_way() -> void:
	var foe: Human = _foe(_at(5.0, 0.0))
	var v: Volley = _simple(foe, 50.0)
	var landings: Array[bool] = []
	v.landed.connect(func(_v: Volley, hit: bool) -> void: landings.append(hit))
	await frames(2)
	foe.health.kill()
	await wait_until(func() -> bool: return v.has_landed(), 2.0)
	check(landings == [false], "la cible est morte en route : elle n'est pas touchée")
	await frames(2)
	var s := v.get_child(0) as Volley.Shaft
	check(s.visible and s.stuck, "la flèche se plante au sol")

func _check_shooter_gone() -> void:
	var foe: Human = _foe(_at(5.0, 0.0))
	var hp: float = foe.health.hp
	var v: Volley = _simple(foe, 4.0)
	game._villagers.erase(shooter)
	shooter.queue_free()
	await wait_until(func() -> bool: return not is_instance_valid(v) or v.has_landed(), 2.0)
	check(is_equal_approx(hp - foe.health.hp, 4.0), "le tireur tombé, sa flèche arrive quand même")
	foe.health.kill()

func _check_fire() -> void:
	var foe: Human = _foe(_at(5.0, 0.0))
	var v: Volley = Volley.make(null, foe, 1.0, _at(0.0, 0.0), 4)
	v.fire = true
	v.launch(layer)
	check(v.get_child_count() == 4 and is_equal_approx(v.flight_time, 0.7), "une volée enflammée de 4 flèches, 0,7 s de vol")
	var gone: bool = await wait_until(func() -> bool: return not is_instance_valid(v), 3.0)
	check(gone, "une flèche enflammée ne reste pas plantée")
	foe.health.kill()
