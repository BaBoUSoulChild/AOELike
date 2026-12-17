extends "res://tests/base_test.gd"

## La nourriture (#52) : la carcasse se récolte comme le bois et l'or, la
## viande va à la Maison commune, le compteur monte, la carcasse vide disparaît.

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	# le compte part de zéro, sans les réserves du départ (#148)
	game._food = 0
	game._update_resource_label()
	_check_counter()
	await _check_carcass()
	await _check_harvest_cycle()
	await _check_boar_leaves_carcass()

# --- Le compteur ------------------------------------------------------------
func _check_counter() -> void:
	var icon: TextureRect = game._food_value.get_parent().get_child(game._food_value.get_index() - 1)
	check(game._food_value.text == "0" and icon.texture == game.ICON_FOOD and icon.tooltip_text == "Nourriture",
		"le bandeau du haut compte la nourriture, avec son icône (0 au départ)")

# --- Une carcasse posée à la main --------------------------------------------
func _check_carcass() -> void:
	var c: ResourceNode = game.spawn_carcass(_free_spot(tc.position + Vector2(260, 140)), 100, 1, true)
	await frames(1)
	check(c.resource_type == ResourceNode.Type.FOOD and c.quantity == 100 and c.is_in_group(ResourceNode.GROUP)
		and game._resource_nodes.has(c), "une carcasse est une ressource de nourriture (100)")
	check(c._sprite.texture == Boar.textures("carcass")[1] and c._sprite.flip_h,
		"elle est couchée dans la direction voulue (sud-est, retournée)")
	check(c.contains_point(c.position + Vector2(0, -8)) and not c.contains_point(c.position + Vector2(50, 10)),
		"on la vise en cliquant sur son corps, pas à côté")
	c.collect(60)
	check(c._sprite.texture == Boar.textures("carcass_eaten")[1], "sous la moitié, elle est entamée")
	var id: int = c.get_instance_id()
	c.collect(40)
	await frames(1)
	check(not is_instance_id_valid(id) and game._resource_nodes.all(
		func(n: ResourceNode) -> bool: return n.get_instance_id() != id), "vide, elle disparaît")
	var said: bool = game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "carcasse_vide")
	check(said, "le narrateur le raconte")
	game._narrator_box.close()

# --- Récolte, dépôt, carcasse suivante ----------------------------------------
func _check_harvest_cycle() -> void:
	var v: Villager = game._villagers[0]
	# la première dépasse une charge : il fait un aller-retour, puis la finit
	# la seconde est voisine de la première : depuis #102, ils ne passent
	# seuls qu'à une nourriture toute proche. Les deux places sont cherchées
	# ensemble, pour que la carte tirée au hasard n'écarte pas la seconde.
	var spot: Vector2 = _free_spot(tc.position + Vector2(230, 120), Vector2(0, 110))
	var c1: ResourceNode = game.spawn_carcass(spot, 45)
	var c2: ResourceNode = game.spawn_carcass(spot + Vector2(0, 110), 15)
	# les carcasses vides disparaissent : on les suit par leur numéro
	var id1: int = c1.get_instance_id()
	var id2: int = c2.get_instance_id()
	game._deselect_all()
	v.set_selected(true)
	game._handle_right_action(c1.position + Vector2(0, -8))
	await frames(1)
	check(v._target_resource == c1, "clic droit sur la carcasse : le villageois va la récolter")
	var carrying: bool = await wait_until(func() -> bool:
		return v.get_carry_amount() > 0 and v._state == Villager.State.GOING_TO_DEPOT, 12.0)
	check(carrying and v._carry_type == ResourceNode.Type.FOOD and v._sprite.texture == Villager.TEX_CARRY_MEAT,
		"il découpe, puis rapporte la viande à la Maison commune (on le voit porter un jambon)")
	var carried: int = v.get_carry_amount()
	var deposited: bool = await wait_until(func() -> bool: return game._food > 0, 12.0)
	check(deposited and game._food == carried and game._food_value.text == str(carried),
		"à la Maison commune, la nourriture monte au compteur (+%d)" % carried)
	check(game._toasts.find_toast("+%d nourriture déposée" % carried) != null,
		"un toast l'annonce : « +%d nourriture déposée »" % carried)
	var moved_on: bool = await wait_until(func() -> bool:
		return (not is_instance_id_valid(id1) and is_instance_id_valid(id2)
			and v._target_resource == instance_from_id(id2)), 30.0)
	check(moved_on, "la carcasse vide, il passe de lui-même à la voisine")
	var stopped: bool = await wait_until(func() -> bool:
		return not is_instance_id_valid(id2) and v._state == Villager.State.FREE and v.get_carry_amount() == 0, 40.0)
	check(stopped and game._food == 60, "plus de carcasse : il rapporte sa charge, puis attend (%d de nourriture en tout, 60 attendus)" % game._food)
	game._deselect_all()

## Un endroit près de pos, loin de toute autre ressource (un clic sur la
## carcasse ne doit pas tomber sur un arbre) et hors de la Maison commune ; libre
## aussi en pos + pair si on en demande un second, voisin.
func _free_spot(pos: Vector2, pair: Vector2 = Vector2.ZERO) -> Vector2:
	for r in range(0, 600, 40):
		for k in 8:
			var p: Vector2 = pos + Vector2.RIGHT.rotated(k * PI / 4.0) * Vector2(r, r * 0.5)
			if _is_free(p) and (pair == Vector2.ZERO or _is_free(p + pair)):
				return p
	return pos

func _is_free(p: Vector2) -> bool:
	var clear: bool = not tc.contains_point(p) and p.distance_to(tc.position) > 150.0
	for n: ResourceNode in game._resource_nodes:
		clear = clear and n.position.distance_to(p) > 120.0
	return clear

# --- Un sanglier abattu laisse sa carcasse ------------------------------------
func _check_boar_leaves_carcass() -> void:
	var boar: Boar = game.spawn_test_boar()
	boar._pause = 600.0
	await frames(1)
	var pos: Vector2 = boar.position
	boar.take_damage(1000.0, game._villagers[1])
	await frames(1)
	var told: Array = game._narrator.chronicle.filter(func(e: Narrator.Entry) -> bool: return e.event == "sanglier_abattu")
	check(not told.is_empty() and told[0].text.contains("%d de nourriture" % boar.carcass_food()),
		"le narrateur annonce la nourriture de la carcasse (« %d de nourriture »)" % boar.carcass_food())
	var appeared: bool = await wait_until(func() -> bool: return _carcass_at(pos) != null, 2.0)
	var c: ResourceNode = _carcass_at(pos)
	check(appeared and c.quantity == int(UnitStats.class_sheet("sanglier")["nourriture"]),
		"un sanglier abattu laisse une carcasse de %s de nourriture (fiche du sanglier)" % str(UnitStats.class_sheet("sanglier")["nourriture"]))
	await shot("carcasse", pos, 2.5)
	game._narrator_box.close()

## La carcasse posée exactement en pos, ou null.
func _carcass_at(pos: Vector2) -> ResourceNode:
	for n: ResourceNode in game._resource_nodes:
		if is_instance_valid(n) and n.resource_type == ResourceNode.Type.FOOD and n.position == pos:
			return n
	return null
