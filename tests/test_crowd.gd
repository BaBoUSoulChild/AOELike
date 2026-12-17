extends "res://tests/base_test.gd"

## Personnages superposés (#63) : ils se répartissent d'eux-mêmes et chacun
## se sélectionne d'un seul clic ; clics répétés, double-clic et appui long
## aident quand il reste une pile.

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	while game._villagers.size() < 10:
		var tile: Vector2i = game.TC_TILE + Vector2i(3, 3)
		game._spawn_villager_at(tile.x, tile.y)
	await frames(1)
	Engine.time_scale = 4.0
	await _check_same_tree()
	await _check_same_deposit()
	await _check_group_of_ten()
	Engine.time_scale = 1.0
	await _check_click_cycle()
	await _check_double_click()
	await _check_long_press()

# --- 6 villageois sur le même arbre ---------------------------------------
func _check_same_tree() -> void:
	var tree: ResourceNode = _free_tree()
	# assez de bois pour qu'ils y restent pendant tout le contrôle
	tree.quantity = 1000
	var six: Array = game._villagers.slice(0, 6)
	for v: Villager in six:
		v.go_collect(tree, tc.get_deposit_position())
	var all_working: bool = await wait_until(func() -> bool:
		return six.all(func(v: Villager) -> bool: return v._state == Villager.State.COLLECTING), 60.0)
	await _wait_game(1.0)
	if not all_working:
		log_line("DBG tree %s tile %s" % [tree.position, IsoUtils.screen_to_tile(tree.position)])
		for v: Villager in six:
			log_line("DBG v %s state %s target %s moving %s dest %s" % [v.position, v._state, v._target_resource == tree, v._moving, v._move_target if "_move_target" in v else "?"])
	check(all_working, "6 villageois sur le même arbre : tous récoltent")
	check(_spread_ok(six), "ils se répartissent autour de l'arbre (aucun à moins d'un corps d'un autre)")
	check(_each_clickable(six), "chacun se sélectionne d'un seul clic")
	await shot("six_sur_un_arbre", tree.position, 2.0)
	for v: Villager in six:
		v.move_to(v.position)

# --- 6 villageois qui déposent en même temps ------------------------------
func _check_same_deposit() -> void:
	var six: Array = game._villagers.slice(0, 6)
	var start: Vector2 = tc.position + Vector2(0, 260)
	for v: Villager in six:
		v.position = start
		v._carry_amount = 10
		v._carry_type = ResourceNode.Type.WOOD
		v.deposit_at(tc.get_deposit_position())
	var done: bool = await wait_until(func() -> bool:
		return six.all(func(v: Villager) -> bool: return v.get_carry_amount() == 0 and v._state == Villager.State.FREE), 30.0)
	await wait_until(func() -> bool: return _spread_ok(six), 10.0)
	check(done, "6 villageois déposent en même temps : personne ne reste bloqué")
	check(_spread_ok(six), "après quelques secondes, chacun a sa place au bord de la Maison commune")
	check(_each_clickable(six), "chacun se sélectionne d'un seul clic")
	var on_building: bool = false
	for v: Villager in six:
		var d: Vector2 = v.position - tc.position
		var core: Vector2 = TownCenter.FOOTPRINT_HALF + Villager.BODY_HALF * 0.5
		on_building = on_building or absf(d.x) / core.x + absf(d.y) / core.y < 1.0
	check(not on_building, "en s'écartant, aucun ne monte sur le bâtiment")
	await shot("six_au_depot", tc.position + Vector2(0, 20), 2.0)

# --- Un groupe de 10 envoyé au même point ---------------------------------
func _check_group_of_ten() -> void:
	var tile: Vector2i = game.TC_TILE + Vector2i(5, 0)
	var point: Vector2 = IsoUtils.tile_to_screen(tile.x, tile.y)
	# un villageois déjà arrêté sur place, hors du groupe
	var idle: Villager = game._villagers[9]
	idle.position = point
	idle.move_to(point)
	await frames(2)
	var group: Array = game._villagers.slice(0, 9)
	game._deselect_all()
	for v: Villager in group:
		v.set_selected(true)
	game._handle_move(point)
	var avoided: bool = true
	for v: Villager in group:
		if Villager._diamond_norm(v._target - idle.position, Villager.PERSONAL_SPACE) < 1.0:
			avoided = false
	check(avoided, "ordre de groupe : les places d'arrivée évitent le villageois déjà arrêté")
	await wait_until(func() -> bool: return group.all(func(v: Villager) -> bool: return not v._moving), 30.0)
	await _wait_game(1.0)
	var ten: Array = game._villagers.slice(0, 10)
	check(_spread_ok(ten), "groupe de 10 au même point : chacun a sa place")
	check(_each_clickable(ten), "chacun se sélectionne d'un seul clic")
	game._deselect_all()
	await shot("groupe_de_dix", point, 1.5)

# --- Clics répétés sur une pile ------------------------------------------
func _check_click_cycle() -> void:
	var trio: Array = game._villagers.slice(0, 3)
	var spot: Vector2 = tc.position + Vector2(0, 400)
	for v: Villager in trio:
		v.position = spot
		v.move_to(spot)
	game._deselect_all()
	var seen: Dictionary = {}
	var click: Vector2 = spot + Vector2(0, -30)
	for i in 3:
		game._handle_select(click)
		if game._selected_units.size() == 1:
			seen[game._selected_units[0]] = true
	game._handle_select(click)
	var wrapped: bool = game._selected_units.size() == 1 and seen.has(game._selected_units[0])
	check(seen.size() == 3 and wrapped, "pile de 3 : chaque clic au même endroit sélectionne le suivant, puis on reboucle")
	game._handle_select(click + Vector2(40, 0))

# --- Double-clic : la même classe, à l'écran seulement ------------------
func _check_double_click() -> void:
	var v: Villager = game._villagers[0]
	cam.position = v.position
	cam.zoom = Vector2.ONE
	# un soldat à côté (autre classe) et un villageois loin, hors de la vue
	var near_tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(v.position)) + Vector2i(1, 1)
	var soldier: Human = game._spawn_villager_at(near_tile.x, near_tile.y, "soldat")
	var far: Human = game._spawn_villager_at(game.MAP_W - 3, game.MAP_H - 3)
	await frames(3)  # la transformation de l'écran suit la caméra avec un temps de retard
	var canvas: Transform2D = game.get_viewport().get_canvas_transform()
	var visible: Rect2 = game.get_viewport().get_visible_rect()
	var expected: int = 0
	for o: Human in game._villagers:
		if o is Villager and visible.has_point(canvas * o.position):
			expected += 1
	var screen: Vector2 = canvas * (v.position + Vector2(0, -30))
	game._deselect_all()
	game._handle_select(game._screen_to_world(screen))
	var first: int = game._selected_units.size()
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.position = screen
	down.pressed = true
	down.double_click = true
	game._unhandled_input(down)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.position = screen
	up.pressed = false
	game._unhandled_input(up)
	check(first == 1 and expected > 1 and game._selected_units.size() == expected,
		"double-clic sur un villageois : les %d villageois visibles sont sélectionnés" % expected)
	check(not soldier.is_selected and visible.has_point(canvas * soldier.position),
		"le soldat à l'écran n'est pas pris : une autre classe")
	check(not far.is_selected and not visible.has_point(canvas * far.position),
		"le villageois à l'autre bout de la carte n'est pas pris")
	# double-clic sur le soldat : lui seul
	game._deselect_all()
	var sdown := InputEventMouseButton.new()
	sdown.button_index = MOUSE_BUTTON_LEFT
	sdown.position = canvas * (soldier.position + Vector2(0, -30))
	sdown.pressed = true
	sdown.double_click = true
	game._unhandled_input(sdown)
	var sup := sdown.duplicate() as InputEventMouseButton
	sup.pressed = false
	sup.double_click = false
	game._unhandled_input(sup)
	check(game._selected_units.size() == 1 and game._selected_units[0] == soldier,
		"double-clic sur le soldat : les soldats à l'écran seulement (%d)" % game._selected_units.size())
	game._deselect_all()
	for h: Human in [soldier, far]:
		game._villagers.erase(h)
		h.queue_free()

# --- Appui long au doigt : toute la pile ---------------------------------
func _check_long_press() -> void:
	var trio: Array = game._villagers.slice(3, 6)
	var spot: Vector2 = tc.position + Vector2(-300, 600)
	for v: Villager in trio:
		v.position = spot
		v.move_to(spot)
	cam.position = spot
	await frames(3)
	var screen: Vector2 = game.get_viewport().get_canvas_transform() * (spot + Vector2(0, -30))
	game._deselect_all()
	var down := InputEventScreenTouch.new()
	down.position = screen
	down.pressed = true
	game._unhandled_input(down)
	# temps de jeu figé pendant l'appui : la pile ne s'écarte pas sous le doigt
	Engine.time_scale = 0.0
	await get_tree().create_timer(0.6, true, false, true).timeout
	Engine.time_scale = 1.0
	var up := InputEventScreenTouch.new()
	up.position = screen
	up.pressed = false
	game._unhandled_input(up)
	var all_three: bool = trio.all(func(v: Villager) -> bool: return v.is_selected)
	check(all_three and game._selected_units.size() == 3 and game.is_multi_selecting(),
		"appui long sur une pile : toute la pile est sélectionnée, le mode Multi-sélection s'ouvre (#121)")
	game.end_multi_select(false)

# --- Outils ---------------------------------------------------------------
## Aucun villageois à moins d'un corps d'un autre (petite tolérance).
func _spread_ok(units: Array) -> bool:
	for i in units.size():
		for j in range(i + 1, units.size()):
			var d: Vector2 = (units[i] as Villager).position - (units[j] as Villager).position
			if Villager._diamond_norm(d, Villager.PERSONAL_SPACE) < 0.9:
				return false
	return true

## Chaque villageois a au moins un point de son corps où un clic le
## sélectionne, lui seul.
func _each_clickable(units: Array) -> bool:
	var ok: bool = true
	for v: Villager in units:
		var found: bool = false
		var r: Rect2 = Villager.HIT_RECT
		var y: float = r.position.y + 2.0
		while y < r.end.y and not found:
			var x: float = r.position.x + 2.0
			while x < r.end.x and not found:
				var p: Vector2 = v.position + Vector2(x, y)
				game._last_select_pos = Vector2.INF
				game._handle_select(p)
				found = game._selected_units.size() == 1 and game._selected_units[0] == v
				x += 4.0
			y += 4.0
		if not found:
			ok = false
			log_line("villageois à %s impossible à sélectionner" % v.position)
	game._deselect_all()
	return ok

## Laisse passer ce temps de jeu : la même durée quelle que soit la vitesse
## de la machine (une attente en nombre d'images dépendrait d'elle).
func _wait_game(seconds: float) -> void:
	await wait_until(func() -> bool: return false, seconds)

func _free_tree() -> ResourceNode:
	for n: ResourceNode in game._resource_nodes:
		if n.resource_type == ResourceNode.Type.WOOD and n.position.distance_to(tc.position) > 300.0:
			# ses voisins (rocher, autre arbre) prendraient la place des
			# villageois tout autour : on les enlève
			for o: ResourceNode in game._resource_nodes.duplicate():
				if o != n and o.position.distance_to(n.position) < 200.0:
					game._resource_nodes.erase(o)
					o.queue_free()
			return n
	return null
