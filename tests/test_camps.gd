extends "res://tests/base_test.gd"

## Camps de récolte (#135) : camp de bûcheron (bois) et camp de mineur (or,
## pierre et métal céleste) ; les récolteurs déposent au dépôt le plus proche qui accepte
## leur charge ; clic droit sur un camp pour y déposer ; conseil du
## narrateur quand les trajets s'allongent.

var tc: TownCenter

func test_map_size() -> Vector2i:
	return Vector2i(48, 48)

func run() -> void:
	game._narrator_box.close()
	tc = game._town_center
	_check_catalog()
	await _check_long_haul()
	var camp: Camp = await _check_lumber_camp()
	await _check_mining_camp()
	await _check_order(camp)
	await _check_ruined(camp)

func _check_catalog() -> void:
	check(BuildingCatalog.buildable().has("camp_bucheron") and BuildingCatalog.buildable().has("camp_mineur"),
		"deux camps au menu de construction")
	check(BuildingCatalog.cost("camp_bucheron") == {"bois": 100} and BuildingCatalog.cost("camp_mineur") == {"bois": 100},
		"chacun coûte 100 bois")
	check(BuildingCatalog.footprint_tiles("camp_bucheron") == 3 and BuildingCatalog.materials("camp_mineur") == ["bois"],
		"emprise de 3 tuiles (9 m), en bois seulement")
	check(BuildingCatalog.depot_types("camp_bucheron") == [ResourceNode.Type.WOOD]
		and BuildingCatalog.depot_types("camp_mineur") == [ResourceNode.Type.GOLD, ResourceNode.Type.STONE, ResourceNode.Type.METAL]
		and BuildingCatalog.depot_text("camp_mineur") == "or, pierre et métal céleste",
		"bûcheron : le bois ; mineur : l'or, la pierre et le métal céleste (%s)" % BuildingCatalog.depot_text("camp_mineur"))
	check(game._build_menu.get_button("camp_bucheron") != null and game._build_menu.get_button("camp_mineur") != null,
		"leurs boutons dans le menu « Construire »")

## Sans camp, un long trajet : le narrateur conseille d'en bâtir un.
func _check_long_haul() -> void:
	var v: Human = game._villagers[0]
	park_others([v])
	var far: Vector2i = game.TC_TILE + Vector2i(22, 10)
	_clear_area(far - Vector2i(2, 2), far + Vector2i(2, 2))
	var tree: ResourceNode = game._add_resource(ResourceNode.Type.WOOD, far)
	v.position = tree.position + Vector2(40.0, 30.0)
	v.go_collect(tree, tc.get_deposit_position())
	v._carry_amount = v.carry_capacity - 1
	v._carry_type = ResourceNode.Type.WOOD
	var told: bool = await wait_until(func() -> bool:
		return game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "depot_loin"), 60.0)
	check(told, "un trajet de %d m sans camp : le narrateur conseille un camp" % roundi(v.last_haul_metres()))
	v.stop()
	game._resource_nodes.erase(tree)
	tree.queue_free()

## Un camp de bûcheron près de la forêt : les bûcherons y déposent.
func _check_lumber_camp() -> Camp:
	var v: Human = game._villagers[0]
	park_others([v])
	var spot: Vector2i = free_site("camp_bucheron", game.TC_TILE + Vector2i(18, 0))
	var camp := game.place_building("camp_bucheron", spot) as Camp
	check(camp != null and camp.get_texture() != null and not camp.is_block(), "un camp de bûcheron, avec son dessin")
	check(not camp.accepts(ResourceNode.Type.WOOD), "un chantier n'accepte rien")
	camp.add_work(null, camp.work_needed, 0.8)
	game._on_building_completed(camp, v)
	await frames(2)
	check(camp.built and camp.accepts(ResourceNode.Type.WOOD) and not camp.accepts(ResourceNode.Type.GOLD)
		and not camp.accepts(ResourceNode.Type.FOOD), "terminé : il accepte le bois, ni l'or ni la nourriture")
	check(game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "camp_bucheron_finie"),
		"le narrateur présente le camp terminé")
	await shot("bucheron", camp.position + Vector2(0.0, -60.0), 1.0)
	# un arbre juste à côté du camp, loin de la Maison commune
	var tile: Vector2i = spot + Vector2i(4, 1)
	_clear_area(tile - Vector2i(1, 1), tile + Vector2i(1, 1))
	var tree: ResourceNode = game._add_resource(ResourceNode.Type.WOOD, tile)
	v.position = tree.position + Vector2(40.0, 30.0)
	v.go_collect(tree, tc.get_deposit_position())
	v._carry_amount = v.carry_capacity - 1
	v._carry_type = ResourceNode.Type.WOOD
	var wood: int = game._wood
	var went: bool = await wait_until(func() -> bool: return v.get_depot_position() == camp.position, 20.0)
	check(went, "chargé, le bûcheron va au camp, plus proche que la Maison commune")
	var dropped: bool = await wait_until(func() -> bool: return game._wood > wood, 30.0)
	check(dropped and Echelle.ground_distance(v.position, camp.position) < Echelle.ground_distance(v.position, tc.position),
		"il y dépose son bois (+%d)" % (game._wood - wood))
	v.stop()
	# avec de la nourriture, il va à la Maison commune
	v.position = camp.position + Vector2(0.0, 120.0)
	v._carry_amount = 5
	v._carry_type = ResourceNode.Type.FOOD
	v._auto_depot = true
	v._head_to_depot()
	check(v.get_depot_position() == tc.position, "la nourriture va toujours à la Maison commune")
	v.stop()
	v._carry_amount = 0
	return camp

## Un camp de mineur : l'or et la pierre.
func _check_mining_camp() -> void:
	var spot: Vector2i = free_site("camp_mineur", game.TC_TILE + Vector2i(4, 22))
	var camp := game.place_building("camp_mineur", spot) as Camp
	camp.add_work(null, camp.work_needed, 0.8)
	await frames(2)
	check(camp.accepts(ResourceNode.Type.GOLD) and camp.accepts(ResourceNode.Type.STONE)
		and camp.accepts(ResourceNode.Type.METAL) and not camp.accepts(ResourceNode.Type.WOOD),
		"le camp de mineur accepte l'or, la pierre et le métal céleste, pas le bois")
	await shot("mineur", camp.position + Vector2(0.0, -60.0), 1.0)
	var near: Vector2 = camp.position + Vector2(160.0, 90.0)
	check(Building.nearest_depot(get_tree(), near, ResourceNode.Type.STONE) == camp
		and Building.nearest_depot(get_tree(), near, ResourceNode.Type.GOLD) == camp
		and Building.nearest_depot(get_tree(), near, ResourceNode.Type.METAL) == camp,
		"près de lui, c'est le dépôt le plus proche pour l'or, la pierre et le métal céleste")
	var bucheron: Building = Building.nearest_depot(get_tree(), near, ResourceNode.Type.WOOD)
	check(bucheron != camp, "mais pas pour le bois")

## Clic droit sur le camp avec un villageois chargé : il y dépose.
func _check_order(camp: Camp) -> void:
	var v: Human = game._villagers[1]
	park_others([v])
	v.position = camp.position + Vector2(-200.0, 120.0)
	v.move_to(v.position)
	v._carry_amount = 8
	v._carry_type = ResourceNode.Type.WOOD
	game._deselect_all()
	v.set_selected(true)
	check(game.tap_order_makes_sense(camp), "au doigt, taper le camp donne l'ordre de dépôt")
	game._handle_right_action(camp.position)
	check(v.get_depot_position() == camp.position and v._state == Villager.State.GOING_TO_DEPOT,
		"clic droit sur le camp : il va y déposer")
	var wood: int = game._wood
	var dropped: bool = await wait_until(func() -> bool: return game._wood >= wood + 8, 30.0)
	check(dropped, "et dépose ses 8 bois")
	# de l'or : le camp de bûcheron n'en veut pas, il y marche simplement
	v._carry_amount = 6
	v._carry_type = ResourceNode.Type.GOLD
	check(not game.tap_order_makes_sense(camp), "avec de l'or, le camp de bûcheron n'est pas un dépôt")
	v._carry_amount = 0
	game._deselect_all()

## Un camp en ruine ne prend plus rien : on repart à la Maison commune.
func _check_ruined(camp: Camp) -> void:
	camp.take_damage(100000.0)
	await frames(2)
	check(camp.is_ruined() and not camp.accepts(ResourceNode.Type.WOOD), "en ruine, il n'accepte plus rien")
	var v: Human = game._villagers[0]
	v.position = camp.position + Vector2(0.0, 120.0)
	v._carry_amount = 5
	v._carry_type = ResourceNode.Type.WOOD
	v._auto_depot = true
	v._head_to_depot()
	check(v.get_depot_position() == tc.position, "les bûcherons repartent vers la Maison commune")
	v.stop()
	v._carry_amount = 0

func _clear_area(lo: Vector2i, hi: Vector2i) -> void:
	for n: ResourceNode in game._resource_nodes.duplicate():
		var t: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position))
		if t.x >= lo.x and t.x <= hi.x and t.y >= lo.y and t.y <= hi.y:
			game._resource_nodes.erase(n)
			game._occupied_tiles.erase(t)
			n.queue_free()
