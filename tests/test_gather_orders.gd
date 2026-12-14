extends "res://tests/base_test.gd"

## Ordres de récolte (#34) : un ordre valide est toujours suivi, la ressource
## suivante est cherchée sur toute la carte, une souche ou une mine vide ne
## donne pas d'ordre, et la charge portée n'est jamais perdue.

var tc: TownCenter
var v0: Villager
var v1: Villager
var v2: Villager

func run() -> void:
	tc = game._town_center
	v0 = game._villagers[0]
	v1 = game._villagers[1]
	v2 = game._villagers[2]
	Engine.time_scale = 4.0
	_check_tap_in_front_or_behind()
	await _check_depleted_then_collect()
	await _check_load_kept()
	await _check_far_resource()
	Engine.time_scale = 1.0

# --- Tap au doigt : le villageois sélectionné ne bloque plus l'ordre ------
func _check_tap_in_front_or_behind() -> void:
	var tree: ResourceNode = _free_resource(ResourceNode.Type.WOOD)
	var saved: Vector2 = v2.position
	_select_only(v2)
	v2.position = tree.position + Vector2(0, 24)  # devant l'arbre
	game._handle_tap(tree.position + Vector2(0, -20))
	check(game._selected_units.is_empty(), "tap sur un villageois sélectionné dessiné devant l'arbre : désélection")
	_select_only(v2)
	v2.position = tree.position + Vector2(0, -14)  # derrière l'arbre
	game._handle_tap(tree.position + Vector2(0, -30))
	check(v2.is_selected and v2._target_resource == tree,
		"tap sur un arbre qui cache le villageois sélectionné : ordre de récolte")
	v2.position = saved
	v2.move_to(saved)
	game._deselect_all()

# --- Souche / mine vide, puis vrai ordre de récolte -----------------------
func _check_depleted_then_collect() -> void:
	var rock: ResourceNode = _free_resource(ResourceNode.Type.GOLD)
	rock.collect(rock.quantity)
	_select_only(v0)
	v0.move_to(v0.position)
	await frames(2)
	var before: Vector2 = v0.position
	game._handle_right_action(rock.position)
	await frames(2)
	var toast: ToastStack.Toast = game._toasts.find_toast(game.MSG_DEPLETED)
	check(toast != null and toast.category == ToastStack.Category.REFUSAL,
		"clic droit sur une mine vide : toast de refus « Ressource épuisée »")
	check(not v0._moving and v0._state == Villager.State.FREE and v0.position.distance_to(before) < 1.0,
		"clic droit sur une mine vide : l'ordre est ignoré, le villageois ne bouge pas")

	# le cas de #32 : villageois posé sur la mine vide, puis ordre sur un arbre
	game._handle_move(rock.position)
	var arrived: bool = await wait_until(func() -> bool: return not v0._moving, 30.0)
	check(arrived, "le villageois rejoint la mine vide par un simple déplacement")
	var tree: ResourceNode = _free_resource(ResourceNode.Type.WOOD)
	game._handle_right_action(tree.position)
	check(v0._target_resource == tree and v0._state == Villager.State.GOING_TO_RES,
		"ordre de récolte sur un arbre depuis la mine vide : accepté")
	var collecting: bool = await wait_until(func() -> bool: return v0._state == Villager.State.COLLECTING and v0._target_resource == tree, 60.0)
	var got_wood: bool = await wait_until(func() -> bool: return v0.get_carry_amount() > 0, 10.0)
	check(collecting and got_wood, "le villageois arrive à l'arbre et récolte")
	v0.move_to(v0.position)
	game._deselect_all()

# --- La charge n'est jamais perdue ----------------------------------------
func _check_load_kept() -> void:
	var tree: ResourceNode = _free_resource(ResourceNode.Type.WOOD)
	_select_only(v1)
	v1.move_to(v1.position)
	await frames(1)
	game._handle_right_action(tree.position)
	await wait_until(func() -> bool: return v1.get_carry_amount() >= 20, 60.0)
	var load: int = v1.get_carry_amount()
	game._handle_move(tree.position + Vector2(-256, 0))
	check(load >= 20 and v1.get_carry_amount() == load, "ordre de déplacement : il garde sa charge (%d bois)" % load)
	await wait_until(func() -> bool: return not v1._moving, 30.0)
	check(v1.get_carry_amount() == load, "arrivé à destination, il la porte toujours")

	var other_tree: ResourceNode = _free_resource(ResourceNode.Type.WOOD, tree)
	game._handle_right_action(other_tree.position)
	check(v1.get_carry_amount() == load and v1._state == Villager.State.GOING_TO_RES,
		"nouvel ordre sur du bois : il garde sa charge et va la compléter")
	v1.move_to(v1.position)

	var wood_before: int = game._wood
	game._handle_right_action(tc.position + Vector2(0, -60))
	check(v1._state == Villager.State.GOING_TO_DEPOT, "clic droit sur le Town Center : il va déposer sa charge")
	var deposited: bool = await wait_until(func() -> bool: return v1.get_carry_amount() == 0, 60.0)
	await frames(2)
	check(deposited and game._wood == wood_before + load, "la charge est comptée au dépôt (+%d bois)" % (game._wood - wood_before))
	check(v1._state == Villager.State.FREE and v1._target_resource == null, "après ce dépôt, il attend un ordre")

	# charge de bois, ordre sur de l'or : comme dans Age of Empires II, il va
	# directement à l'or et jette son bois quand il commence à miner
	game._handle_right_action(tree.position)
	await wait_until(func() -> bool: return v1.get_carry_amount() >= 10, 60.0)
	load = v1.get_carry_amount()
	var rock: ResourceNode = _free_resource(ResourceNode.Type.GOLD)
	wood_before = game._wood
	game._handle_right_action(rock.position + Vector2(-20, 12))
	check(v1._state == Villager.State.GOING_TO_RES and v1._target_resource == rock and v1.get_carry_amount() == load,
		"bois porté, ordre sur de l'or : il va directement à l'or, son bois sur le dos")
	var started: bool = await wait_until(func() -> bool: return v1._state == Villager.State.COLLECTING, 90.0)
	check(started and v1.get_carry_amount() == 0, "en commençant à miner, il jette son bois")
	var mining: bool = await wait_until(func() -> bool: return v1.get_carry_amount() > 0 and v1._carry_type == ResourceNode.Type.GOLD, 30.0)
	check(mining and game._wood == wood_before, "il mine l'or ; le bois jeté n'est pas compté (+%d bois)" % (game._wood - wood_before))
	v1.move_to(v1.position)
	game._deselect_all()

# --- Après épuisement, la ressource suivante où qu'elle soit --------------
func _check_far_resource() -> void:
	var near: ResourceNode = nearest_resource(ResourceNode.Type.GOLD, tc.position)
	var far: ResourceNode = near
	for n: ResourceNode in game._resource_nodes.duplicate():
		if n.resource_type == ResourceNode.Type.GOLD and n.position.distance_to(near.position) > far.position.distance_to(near.position):
			far = n
	for n: ResourceNode in game._resource_nodes.duplicate():
		if n.resource_type == ResourceNode.Type.GOLD and n != near and n != far:
			n.collect(n.quantity)
	# assez d'or au loin pour que les deux mineurs s'y retrouvent, même s'ils
	# arrivent l'un après l'autre
	far.quantity = 1000
	var tiles: float = far.position.distance_to(near.position) / 64.0
	log_line("or : rocher proche %s, rocher restant %s (%.0f tuiles d'écart)" % [near.position, far.position, tiles])
	for v: Villager in [v0, v1]:
		v.go_collect(near, tc.get_deposit_position())
	var idle: Dictionary = {v0: 0.0, v1: 0.0}
	# chacun doit y miner à un moment ; pas forcément en même temps : avec
	# leurs vitesses propres (fiche, #62), l'un peut miner pendant que
	# l'autre fait l'aller-retour au dépôt
	var mined_far: Dictionary = {v0: false, v1: false}
	var worst: float = 0.0
	var t: float = 0.0
	var done: bool = false
	while t < 240.0 and not done:
		await get_tree().process_frame
		var dt: float = get_process_delta_time()
		t += dt
		for v: Villager in [v0, v1]:
			idle[v] = idle[v] + dt if (v._state == Villager.State.FREE and not v._moving) else 0.0
			worst = maxf(worst, idle[v])
			if v._target_resource == far and v._state == Villager.State.COLLECTING:
				mined_far[v] = true
		done = mined_far[v0] and mined_far[v1]
	check(near.is_depleted(), "le rocher proche est épuisé")
	check(done, "les deux mineurs partent seuls au rocher restant, à %.0f tuiles, et le minent" % tiles)
	check(worst < 0.5, "aucun mineur ne s'arrête en chemin (arrêt le plus long %.1f s)" % worst)
	await shot("rocher_lointain", far.position, 1.0)

# --- Outils ---------------------------------------------------------------
func _select_only(v: Villager) -> void:
	game._deselect_all()
	v.set_selected(true)

## Ressource du type donné dont la tuile n'est couverte par aucun autre objet.
func _free_resource(type: int, except: ResourceNode = null) -> ResourceNode:
	for n: ResourceNode in game._resource_nodes:
		if int(n.resource_type) != type or n.is_depleted() or n == except:
			continue
		var clear: bool = not tc.contains_point(n.position)
		for o: ResourceNode in game._resource_nodes:
			if o != n and (o.contains_point(n.position) or n.contains_point(o.position)):
				clear = false
		if clear:
			return n
	push_error("aucune ressource dégagée trouvée")
	return null
