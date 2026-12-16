extends "res://tests/base_test.gd"

## Sélection au travers (#141) : un bâtiment ou un arbre devenu transparent
## pour montrer un des siens (#128) ne cache plus rien au clic. Un tap sur
## un personnage vu au travers le sélectionne ; taper le bâtiment à côté le
## sélectionne toujours ; opaque, il cache ce qui est derrière lui.

var tc: TownCenter
var camp: Camp
var v: Human
var other: Human

func test_map_size() -> Vector2i:
	return Vector2i(48, 48)

func run() -> void:
	game._narrator_box.close()
	game._touch_mode = true
	cam.zoom = Vector2.ONE
	tc = game._town_center
	v = game._villagers[0]
	other = game._villagers[1]
	park_others([v, other])
	await _check_camp()
	await _check_town_center()
	await _check_tree()

## Un camp de bûcheron terminé, à l'écart du Town Center et des arbres.
func _build_camp() -> void:
	var spot: Vector2i = free_site("camp_bucheron", game.TC_TILE + Vector2i(14, 0))
	camp = game.place_building("camp_bucheron", spot) as Camp
	camp.add_work(null, camp.work_needed, 0.8)
	game._on_building_completed(camp, v)
	game._narrator_box.close()
	clear_resources_at(camp.position + Vector2(0.0, -camp.get_footprint_half().y - 40.0))
	clear_resources_at(camp.position + Vector2(0.0, -camp.get_footprint_half().y - 10.0))

## Place le villageois juste derrière ce point du bâtiment (plus haut à
## l'écran, donc dessiné derrière), immobile.
func _put_behind(b: Building) -> Vector2:
	v.position = b.position + Vector2(0.0, -b.get_footprint_half().y * 0.6)
	v.move_to(v.position)
	return v.position + Vector2(0.0, -22.0)

func _check_camp() -> void:
	_build_camp()
	other.position = camp.position + Vector2(0.0, camp.get_footprint_half().y + 120.0)
	other.move_to(other.position)
	cam.position = camp.position
	var tap: Vector2 = _put_behind(camp)
	check(camp.contains_point(tap) and camp.position.y > v.position.y,
		"le villageois se tient derrière le camp, le point visé est sur le camp")
	var faded: bool = await wait_until(func() -> bool: return game.is_see_through(camp._sprite), 2.0)
	check(faded, "le camp devient transparent devant lui")
	await shot("derriere_le_camp", camp.position + Vector2(0.0, -40.0), 1.0)
	# au doigt, rien de sélectionné
	game._deselect_all()
	game._select_building(null)
	game._handle_tap(tap)
	check(game._selected_units == [v], "au doigt, sans sélection : le tap prend le villageois vu au travers du camp")
	# au doigt, un autre est sélectionné
	game._select_unit(other)
	game._handle_tap(tap)
	check(game._selected_units == [v], "au doigt, un autre sélectionné : le tap prend le villageois derrière le camp")
	# à la souris
	game._deselect_all()
	game._handle_select(tap)
	check(game._selected_units == [v], "à la souris : le clic prend le villageois derrière le camp")
	# à côté de lui, sur le camp : le camp
	game._deselect_all()
	game._handle_tap(camp.position + Vector2(0.0, camp.get_footprint_half().y * 0.5))
	check(game._selected_units.is_empty() and game._selected_building == camp,
		"un tap sur le camp, à côté des personnages : le camp est sélectionné")
	game._select_building(null)
	# le villageois s'en va : le camp redevient opaque et cache de nouveau
	v.position = camp.position + Vector2(0.0, camp.get_footprint_half().y + 60.0)
	v.move_to(v.position)
	var back: bool = await wait_until(func() -> bool: return not game.is_see_through(camp._sprite), 2.0)
	check(back and game._cover_y(tap) == camp.position.y, "opaque, le camp cache de nouveau ce qui est derrière lui")

func _check_town_center() -> void:
	cam.position = tc.position
	var tap: Vector2 = _put_behind(tc)
	clear_resources_over([v])
	var faded: bool = await wait_until(func() -> bool: return game.is_see_through(tc._sprite), 2.0)
	check(faded, "derrière le Town Center : il devient transparent")
	game._deselect_all()
	game._select_building(null)
	game._handle_tap(tap)
	check(game._selected_units == [v], "un tap sur le villageois vu au travers du Town Center le sélectionne")
	game._deselect_all()

func _check_tree() -> void:
	var t := ResourceNode.new()
	t.resource_type = ResourceNode.Type.WOOD
	t.position = game._tile_to_screen(40, 40)
	clear_resources_at(t.position + Vector2(0.0, -30.0))
	for n: ResourceNode in game._resource_nodes.duplicate():
		if n.position.distance_to(t.position) < 250.0:
			game._resource_nodes.erase(n)
			n.queue_free()
	game._units_container.add_child(t)
	game._resource_nodes.append(t)
	move_resource(t, t.position)
	await frames(1)
	v.position = t.position + Vector2(0.0, -30.0)
	v.move_to(v.position)
	var tap: Vector2 = v.position + Vector2(0.0, -22.0)
	cam.position = t.position
	var faded: bool = await wait_until(func() -> bool: return game.is_see_through(t._sprite), 2.0)
	check(faded and t.contains_point(tap), "un villageois derrière un arbre : l'arbre devient transparent")
	game._deselect_all()
	game._select_unit(other)
	game._handle_tap(tap)
	check(game._selected_units == [v], "un tap sur lui, au travers de l'arbre, le sélectionne au lieu d'y envoyer l'autre")
	check(other._state != Unit.State.GOING_TO_RES, "l'autre ne part pas couper l'arbre")
	game._deselect_all()

func suite_name() -> String:
	return "test_pick_behind"
