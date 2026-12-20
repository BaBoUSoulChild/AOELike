extends "res://tests/base_test.gd"

## Recette du sprint 4 (#30) : caméra de départ, sélection par le corps,
## dépôt à la Maison commune, boucle de récolte, déplacement de groupe.

var deposits: Dictionary = {}  # villageois -> nombre de dépôts

func run() -> void:
	var tc: TownCenter = game._town_center
	var vs: Array = game._villagers
	for v: Villager in vs:
		deposits[v] = 0
		v.collected.connect(func(_t: int, _a: int) -> void: deposits[v] += 1)

	# --- Caméra de départ -------------------------------------------------
	check(cam.position.distance_to(tc.position) < 1.0, "caméra de départ centrée sur la Maison commune")
	await shot("depart", cam.position, cam.zoom.x)

	# --- Sélection par le corps -------------------------------------------
	var v0: Villager = vs[0]
	var v1: Villager = vs[1]
	var v2: Villager = vs[2]
	clear_resources_over([v0, v1, v2])
	game._deselect_all()
	game._handle_select(v0.position + Vector2(0, -35))
	check(v0.is_selected and game._selected_units.size() == 1, "clic sur le torse sélectionne le villageois")
	game._handle_select(v0.position + Vector2(10, -45))
	check(v0.is_selected, "clic sur la tête sélectionne le villageois")
	game._handle_select(v0.position + Vector2(40, -30))
	check(game._selected_units.is_empty(), "clic à côté ne sélectionne rien")
	var saved1: Vector2 = v1.position
	v1.position = v0.position + Vector2(4, 20)
	game._handle_select(v0.position + Vector2(0, -25))
	check(v1.is_selected and not v0.is_selected, "deux villageois superposés : celui de devant est choisi")
	v1.position = saved1
	game._deselect_all()
	game._handle_select(v2.position + Vector2(0, -30))
	game.fold_panels()  # fiche fermée (20/12)
	game._handle_tap(v2.position + Vector2(0, -30))
	check(game._selected_units.is_empty(), "tap sur le corps d'un villageois sélectionné le désélectionne")

	# --- Or : dépôt à la Maison commune, personne ne reste bloqué --------------
	Engine.time_scale = 4.0
	var gold_rock: ResourceNode = nearest_resource(ResourceNode.Type.GOLD, tc.position)
	_neighbour_of(gold_rock)  # depuis #102, ils ne passent qu'à une voisine
	var gold_start: int = game._gold
	var rock_total: int = gold_rock.quantity
	v2.position = tc.position  # le pire cas : en plein milieu du dépôt
	v2.move_to(tc.position)
	for v: Villager in [v0, v1]:
		v.go_collect(gold_rock, tc.get_deposit_position())
	log_line("or : rocher à %s, %d d'or, distance TC %.0f px" % [gold_rock.position, rock_total, gold_rock.position.distance_to(tc.position)])
	var t: float = 0.0
	var depot_time: Dictionary = {v0: 0.0, v1: 0.0}
	var max_depot_time: float = 0.0
	while t < 120.0 and (game._gold - gold_start < rock_total or not gold_rock.is_depleted()):
		await get_tree().process_frame
		var dt: float = get_process_delta_time()
		t += dt
		for v: Villager in [v0, v1]:
			if v._state == Villager.State.GOING_TO_DEPOT:
				depot_time[v] += dt
				max_depot_time = maxf(max_depot_time, depot_time[v])
			else:
				depot_time[v] = 0.0
	log_line("or : t=%.1fs de jeu, or +%d, dépôts v0=%d v1=%d, plus long trajet vers le dépôt %.1fs" % [t, game._gold - gold_start, deposits[v0], deposits[v1], max_depot_time])
	check(gold_rock.is_depleted(), "le rocher d'or est épuisé")
	check(game._gold - gold_start >= rock_total, "tout l'or du rocher est compté (%d/%d)" % [game._gold - gold_start, rock_total])
	check(max_depot_time < 20.0, "aucun villageois bloqué en route vers le dépôt")
	await frames(5)
	var next_ok: bool = true
	for v: Villager in [v0, v1]:
		if not (is_instance_valid(v._target_resource) and v._target_resource != gold_rock
				and int(v._target_resource.resource_type) == ResourceNode.Type.GOLD):
			next_ok = false
	check(next_ok, "après épuisement, les deux mineurs passent au rocher d'or voisin")
	check(v2.position.distance_to(tc.position) < 1.0, "le villageois planté au TC n'a pas bougé (pas de collision)")

	# --- Boucle de récolte sur le bois ------------------------------------
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, tc.position)
	_neighbour_of(tree)
	var tree_total: int = tree.quantity
	var dep_start: int = deposits[v2]
	v2.go_collect(tree, tc.get_deposit_position())
	log_line("bois : arbre à %s, %d bois, distance TC %.0f px" % [tree.position, tree_total, tree.position.distance_to(tc.position)])
	t = 0.0
	var switched_to: ResourceNode = null
	while t < 150.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		if tree.is_depleted() and switched_to == null and is_instance_valid(v2._target_resource) and v2._target_resource != tree:
			switched_to = v2._target_resource
		if switched_to != null and deposits[v2] - dep_start >= 3:
			break
	log_line("bois : t=%.1fs, dépôts=%d, état=%s" % [t, deposits[v2] - dep_start, state_name(v2)])
	check(deposits[v2] - dep_start >= 2, "le villageois retourne récolter seul après un dépôt")
	check(tree.is_depleted(), "l'arbre est récolté jusqu'au bout sans nouvel ordre")
	check(switched_to != null and int(switched_to.resource_type) == ResourceNode.Type.WOOD, "puis il passe à l'arbre voisin")
	await shot("boucle_bois", v2.position, 1.0)

	# --- Ordre de déplacement : interrompt la récolte, groupe précis ------
	Engine.time_scale = 1.0
	game._deselect_all()
	for v: Villager in [v0, v1, v2]:
		v.set_selected(true)
	var dest_tile := Vector2i(12, 12)
	game._handle_move(IsoUtils.tile_to_screen(dest_tile.x, dest_tile.y))
	Engine.time_scale = 4.0
	t = 0.0
	while t < 60.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		if v0._state == Villager.State.FREE and not v0._moving and not v1._moving and not v2._moving:
			break
	var base: Vector2 = IsoUtils.tile_to_screen(dest_tile.x, dest_tile.y)
	var exact: bool = true
	for i in 3:
		var v: Villager = game._selected_units[i]
		var want: Vector2 = base + game.GROUP_OFFSETS[i]
		if v.position.distance_to(want) > 1.0 or v._state != Villager.State.FREE:
			log_line("groupe : %s à %s (visé %s) état=%s" % [v.name, v.position, want, state_name(v)])
			exact = false
	check(exact, "déplacement de groupe : chacun arrive à sa place et arrête de récolter")
	Engine.time_scale = 1.0
	await shot("groupe", base, 2.0)

## Une autre ressource du même type, posée à 2 tuiles de res, vers
## l'extérieur (#102 : la suivante doit être à moins de
## Human.NEXT_RESOURCE_TILES).
func _neighbour_of(res: ResourceNode) -> void:
	var out: Vector2 = (IsoUtils.screen_to_tile(res.position) - IsoUtils.screen_to_tile(game._town_center.position)).normalized()
	var to: Vector2 = IsoUtils.screen_to_tile(res.position) + out * 2.0
	for n: ResourceNode in game._resource_nodes:
		if n != res and n.resource_type == res.resource_type and not n.is_depleted() \
				and Boar.tile_distance(n.position, res.position) > Human.NEXT_RESOURCE_TILES:
			n.position = IsoUtils.tile_to_screen(to.x, to.y)
			return
