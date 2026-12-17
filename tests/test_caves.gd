extends "res://tests/base_test.gd"

## Grottes (#133) : une colline de 10 × 8 tuiles avec une entrée ; posées
## par la génération loin du village, entourées de pierre, toujours
## joignables ; repaire d'une meute ; abri pour 20 humains, refusé tant
## qu'une meute y vit ; fiche avec « Faire sortir ».

var cave: Cave

func test_map_size() -> Vector2i:
	return Vector2i(48, 48)

func run() -> void:
	game._narrator_box.close()
	_check_plan()
	_check_game_cave()
	await _check_den()
	await _check_shelter()
	await _check_full()
	await _check_release()
	await _check_clicks()

## La génération : nombre, distance au village, espacement, pierre autour,
## entrée joignable, même graine même grottes.
func _check_plan() -> void:
	var g := MapGen.new()
	g.generate(192, 192, 777)
	var want: int = roundi(Carte.num("grottes", "nombre", 1.0) * 192.0 * 192.0 / 10000.0)
	check(g.caves.size() == want, "%d grottes sur une carte de 192 × 192 tuiles (%d voulues)" % [g.caves.size(), want])
	var reach: PackedByteArray = g.reach_from_tc()
	var far_ok: bool = true
	var spaced_ok: bool = true
	var body_ok: bool = true
	var front_ok: bool = true
	var stone_ok: bool = true
	for i in g.caves.size():
		var top: Vector2i = g.caves[i]
		var centre: Vector2 = Vector2(top) + Vector2(Cave.SIZE) / 2.0
		far_ok = far_ok and centre.distance_to(Vector2(g.tc_tile)) >= Carte.num("grottes", "distance_min", 30.0)
		for j in range(i + 1, g.caves.size()):
			spaced_ok = spaced_ok and centre.distance_to(Vector2(g.caves[j]) + Vector2(Cave.SIZE) / 2.0) \
				>= Carte.num("grottes", "espacement", 40.0)
		for dy in Cave.SIZE.y:
			for dx in Cave.SIZE.x:
				body_ok = body_ok and g.thing_at(top + Vector2i(dx, dy)) == MapGen.Thing.CAVE
		for f: Vector2i in g.cave_front(top):
			front_ok = front_ok and g.walkable(f) and reach[g.index(f)] == 1
		var stones: int = 0
		for dy in range(-1, Cave.SIZE.y + 1):
			for dx in range(-1, Cave.SIZE.x + 1):
				if g.thing_at(top + Vector2i(dx, dy)) == MapGen.Thing.STONE:
					stones += 1
		stone_ok = stone_ok and stones >= Carte.whole("grottes", "pierre_min", 6)
	check(far_ok, "loin de la Maison commune (plus de %d tuiles)" % Carte.whole("grottes", "distance_min", 30))
	check(spaced_ok, "éloignées les unes des autres")
	check(body_ok, "chaque grotte occupe toute son emprise de 10 × 8 tuiles")
	check(stone_ok, "des rochers de pierre autour de chaque grotte")
	check(front_ok, "l'entrée de chaque grotte est dégagée et joignable depuis le village")
	var again := MapGen.new()
	again.generate(192, 192, 777)
	check(again.caves == g.caves, "la même graine donne les mêmes grottes")

## Une grotte dans la partie : emprise prise et bouchée.
func _check_game_cave() -> void:
	var top := Vector2i(16, 4)
	_clear_area(top - Vector2i(2, 2), top + Cave.SIZE + Vector2i(2, 6))
	cave = game.add_cave(top)
	check(game.get_caves().has(cave) and cave.tiles().size() == 80, "une grotte posée : 80 tuiles")
	var blocked: bool = true
	for t: Vector2i in cave.tiles():
		blocked = blocked and game._occupied_tiles.has(t) and game.path_grid.is_blocked_at(game._tile_to_screen(t.x, t.y))
	check(blocked, "on la contourne : elle bouche toute son emprise")
	check(not game.can_place("maison", top + Vector2i(3, 3)), "on ne bâtit pas sur une grotte")
	check(not game.path_grid.is_blocked_at(cave.entrance()), "son entrée reste libre")

## Une meute y vit : elle tourne devant l'entrée ; la grotte refuse les humains.
func _check_den() -> void:
	var pack: BoarPack = game.add_cave_pack(cave, 2)
	check(cave.is_den() and pack.cave == cave and pack.den == null, "une meute vit dans la grotte")
	var near: bool = pack.members.all(func(b: Boar) -> bool:
		return Boar.tile_distance(b.position, cave.lair()) <= Boar.WANDER_TILES + 0.5)
	check(near, "ses sangliers tournent devant l'entrée")
	var v: Human = game._villagers[0]
	game._deselect_all()
	v.set_selected(true)
	var going: Array[Human] = game.order_shelter(cave)
	check(going.is_empty() and v.get_cave_target() == null, "repaire : les humains n'y entrent pas")
	check(game._toasts.find_toast(game.MSG_CAVE_DEN) != null, "un toast : « %s »" % game.MSG_CAVE_DEN)
	check(game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "grotte_repaire"),
		"le narrateur explique qu'il faut chasser la meute")
	for b: Boar in pack.members:
		b.take_damage(10000.0)
	await frames(2)
	check(not cave.is_den() and cave.can_shelter(), "la meute morte, la grotte est libre")
	await wait_until(func() -> bool:
		return game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "grotte_libre"), 2.0)
	check(game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "grotte_libre"),
		"le narrateur annonce la grotte libérée")

## Deux villageois vont s'abriter : invisibles, hors d'atteinte, hors de la sélection.
func _check_shelter() -> void:
	var a: Human = game._villagers[0]
	var b: Human = game._villagers[1]
	park_others([a, b])
	game._deselect_all()
	for v: Human in [a, b]:
		v.position = cave.entrance() + Vector2(-60.0, 50.0)
		v.move_to(v.position)
		v.set_selected(true)
	await frames(2)
	var going: Array[Human] = game.order_shelter(cave)
	check(going.size() == 2 and a.get_cave_target() == cave, "l'ordre : ils marchent vers l'entrée")
	var inside: bool = await wait_until(func() -> bool: return a.is_in_cave() and b.is_in_cave(), 30.0)
	check(inside and cave.sheltered_count() == 2, "arrivés, ils entrent (%d à l'abri)" % cave.sheltered_count())
	check(not a.visible and not a.is_targetable() and a.is_sheltered(), "à l'abri : invisibles, on ne peut plus les viser")
	check(not game._selected_units.has(a), "ils quittent la sélection")
	check(game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "grotte_abri"),
		"le narrateur explique l'abri")

## Pleine : plus de place, l'ordre est refusé.
func _check_full() -> void:
	var c: Human = game._villagers[2] if game._villagers.size() > 2 else null
	if c == null:
		check(false, "un troisième villageois pour l'essai")
		return
	var keep: Array[Human] = cave.occupants.duplicate()
	while cave.occupants.size() < Cave.CAPACITY:
		cave.occupants.append(keep[0])
	check(not cave.has_room() and not cave.can_shelter(), "%d places au plus" % Cave.CAPACITY)
	game._deselect_all()
	c.set_selected(true)
	var going: Array[Human] = game.order_shelter(cave)
	check(going.is_empty() and game._toasts.find_toast(game.MSG_CAVE_FULL % Cave.CAPACITY) != null,
		"pleine : l'ordre est refusé")
	cave.occupants.assign(keep)
	game._deselect_all()

## La fiche de la grotte et « Faire sortir ».
func _check_release() -> void:
	game.select_cave(cave)
	await frames(1)
	var panel: CavePanel = game._cave_panel
	check(panel.visible and panel.get_shelter_text() == "2 / %d personnes" % Cave.CAPACITY and panel.get_home_text() == "personne",
		"la fiche : %s, habitants : %s" % [panel.get_shelter_text(), panel.get_home_text()])
	await shot("fiche", cave.position, 0.6)
	panel.get_release_button().pressed.emit()
	await frames(2)
	var a: Human = game._villagers[0]
	check(cave.sheltered_count() == 0 and a.visible and not a.is_sheltered() and not a.is_in_cave(),
		"« Faire sortir » : tout le monde ressort")
	check(Echelle.ground_distance(a.position, cave.entrance()) < 6.0, "devant l'entrée")
	check(panel.get_release_button().disabled, "le bouton se grise quand la grotte est vide")
	game._deselect_all()
	await frames(1)
	check(not panel.visible, "la sélection perdue, la fiche se ferme")

## Au clic : la grotte se sélectionne ; clic droit avec des villageois : abri.
func _check_clicks() -> void:
	var on_cave: Vector2 = cave.position + Vector2(0.0, -60.0)
	game._handle_select(on_cave)
	check(game.get_selected_cave() == cave and cave.is_selected, "un clic sur la grotte la sélectionne")
	var a: Human = game._villagers[0]
	game._handle_select(a.position)
	check(game.get_selected_cave() == null and game._selected_units.has(a), "un clic sur un villageois la désélectionne")
	game._handle_right_action(on_cave)
	check(a.get_cave_target() == cave, "clic droit sur la grotte : il va s'y abriter")
	a.stop()
	game._deselect_all()

## Vide une zone de tuiles de ses ressources.
func _clear_area(lo: Vector2i, hi: Vector2i) -> void:
	for n: ResourceNode in game._resource_nodes.duplicate():
		var t: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position))
		if t.x >= lo.x and t.x <= hi.x and t.y >= lo.y and t.y <= hi.y:
			game._resource_nodes.erase(n)
			game._occupied_tiles.erase(t)
			n.queue_free()
