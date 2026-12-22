extends "res://tests/base_test.gd"

## La digue est un mur (demande du PO, 22/12) : personne ne la traverse, ni
## en marchant, ni pour récolter juste derrière, ni faute de chemin. Une
## ligne ouverte se contourne ; un enclos fermé fait refuser l'ordre ; un
## ennemi bloqué attaque la digue ; en ruine, elle laisse passer.

var grid: PathGrid
var base: Vector2i
var dikes: Array[Dike] = []

func run() -> void:
	game._narrator_box.close()
	grid = game.path_grid
	base = game.TC_TILE + Vector2i(9, -4)
	Engine.time_scale = 4.0
	await _check_line()
	await _check_harvest_behind()
	await _check_build_line()
	await _check_closed()
	await _check_foe()
	Engine.time_scale = 1.0

func _at(dx: float, dy: float) -> Vector2:
	return IsoUtils.tile_to_screen(base.x + dx, base.y + dy)

func _dike(dx: int, dy: int) -> Dike:
	var d := game.restore_building("digue", base + Vector2i(dx, dy), "pierre", true) as Dike
	dikes.append(d)
	return d

func _remove_dikes() -> void:
	for d: Dike in dikes:
		if is_instance_valid(d):
			game._unregister_building(d)
			d.queue_free()
	dikes.clear()

func _ready_villager(dx: float, dy: float) -> Human:
	var v: Human = game._villagers[0]
	park_others([v])
	v.stop()
	v.position = _at(dx, dy)
	return v

func _clear_area() -> void:
	for n: ResourceNode in game._resource_nodes.duplicate():
		var t: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position)) - base
		if absi(t.x) <= 6 and absi(t.y) <= 7:
			game._resource_nodes.erase(n)
			game._occupied_tiles.erase(t + base)
			n.queue_free()

func _on_dike(u: Unit) -> bool:
	return grid.is_wall_at(u.position)

## Attend `cond` ; vrai si l'unité n'a jamais mis le pied sur une digue.
func _walks_clear(u: Unit, cond: Callable, seconds: float) -> Array[bool]:
	var clear: Array[bool] = [true]
	var done: bool = await wait_until(func() -> bool:
		if _on_dike(u):
			clear[0] = false
		return cond.call(), seconds)
	return [done, clear[0]]

func _check_line() -> void:
	_clear_area()
	await frames(2)
	for dy in range(-3, 4):
		_dike(2, dy)
	var v: Human = _ready_villager(0, 0)
	v.order_move(_at(4, 0))
	await wait_until(func() -> bool: return IsoUtils.screen_to_tile(v.position).x > base.x + 1.9, 30.0)
	await shot("digue-contournee", _at(2, 0), 1.2)
	var r: Array[bool] = await _walks_clear(v, func() -> bool: return not v._moving, 60.0)
	check(r[0] and r[1] and v.position.distance_to(_at(4, 0)) < 3.0, "une ligne de digues : il en fait le tour")
	# un groupe envoyé au pied de la digue reste du côté visé
	var group: Array[Human] = []
	group.assign(game._villagers.slice(0, 3))
	for i in group.size():
		group[i].stop()
		group[i].position = _at(-1, i - 1)
	var places: Array[Vector2] = game._arrival_places(_at(1, 0), group, _at(-1, 0))
	check(places.all(func(p: Vector2) -> bool: return IsoUtils.screen_to_tile(p).x < base.x + 1.5),
		"un groupe s'arrête d'un seul côté de la digue")
	v.order_move(dikes[3].position)
	r = await _walks_clear(v, func() -> bool: return not v._moving, 30.0)
	check(r[0] and r[1] and IsoUtils.screen_to_tile(v.position).x < base.x + 1.6, "envoyé sur la digue, il s'arrête à son pied")

## Un arbre collé derrière la digue : il se coupe de l'autre côté.
func _check_harvest_behind() -> void:
	var tree: ResourceNode = game._add_resource(ResourceNode.Type.WOOD, base + Vector2i(3, 0))
	var v: Human = _ready_villager(0, 0)
	v.go_collect(tree, game._town_center.position)
	var r: Array[bool] = await _walks_clear(v, func() -> bool: return v._state == Unit.State.COLLECTING, 60.0)
	check(r[0] and r[1] and IsoUtils.screen_to_tile(v.position).x > base.x + 2.5, "l'arbre derrière la digue : il fait le tour pour le couper")
	v.stop()
	tree.collect(tree.quantity)
	_remove_dikes()

## Trois chantiers en ligne : bâtis l'un après l'autre, sans marcher dessus.
func _check_build_line() -> void:
	var v: Human = _ready_villager(0, 0)
	var who: Array[Human] = [v]
	var clear: bool = true
	var built: bool = true
	for dy in range(-1, 2):
		var site := game.place_building("digue", base + Vector2i(2, dy), who, "pierre") as Dike
		dikes.append(site)
		check(grid.is_blocked_at(site.position), "le chantier bouche déjà le passage (%d)" % dy)
		var r: Array[bool] = await _walks_clear(v, func() -> bool: return site.built, 60.0)
		built = built and r[0]
		clear = clear and r[1]
	check(built and clear, "un villageois bâtit une ligne de digues sans la traverser")
	# posée sous ses pieds, entre deux digues : il en sort par le côté
	v.stop()
	v.position = _at(2, 2) + (_at(2, 1) - _at(2, 2)) * 0.2
	_dike(2, 3)
	var under := game.place_building("digue", base + Vector2i(2, 2), who, "pierre") as Dike
	dikes.append(under)
	check(await wait_until(func() -> bool: return under.built, 60.0) and not _on_dike(v),
		"un chantier sous ses pieds, au milieu de la ligne : il en sort et le bâtit")
	_remove_dikes()

func _ring() -> void:
	for dx in range(-2, 3):
		for dy in range(-2, 3):
			if maxi(absi(dx), absi(dy)) == 2:
				_dike(dx, dy)

func _check_closed() -> void:
	_ring()
	var v: Human = _ready_villager(-5, 0)
	var who: Array[Human] = [v]
	check(not game._handle_move(_at(0, 0), who) and not v._moving, "un enclos fermé : l'ordre est refusé")
	v.order_move(_at(0, 0))
	var r: Array[bool] = await _walks_clear(v, func() -> bool: return not v._moving, 30.0)
	check(r[0] and r[1] and v.position.distance_to(_at(0, 0)) > 100.0, "sans chemin, il s'arrête au pied de la digue")
	var tree: ResourceNode = game._add_resource(ResourceNode.Type.WOOD, base)
	v.go_collect(tree, game._town_center.position)
	r = await _walks_clear(v, func() -> bool: return v.is_idle(), 30.0)
	check(r[0] and r[1], "un arbre enfermé : il renonce, sans traverser")
	tree.collect(tree.quantity)
	# enfermé, il ne sort pas ; une brèche le libère
	v.position = _at(0, 1)
	v.order_move(_at(-5, 0))
	r = await _walks_clear(v, func() -> bool: return not v._moving, 30.0)
	check(r[0] and r[1] and absf(IsoUtils.screen_to_tile(v.position).x - base.x) < 1.6, "enfermé, il ne sort pas")
	var breach: Dike = dikes[2]
	breach.health.kill()
	await frames(2)
	check(breach.is_ruined() and not grid.is_blocked_at(breach.position) and not grid.is_wall_at(breach.position),
		"une digue en ruine laisse passer")
	# (une demande refusée juste avant ne reste pas en cache)
	check(game._handle_move(_at(-5, 0), who), "par la brèche, l'ordre est accepté")
	r = await _walks_clear(v, func() -> bool: return not v._moving, 30.0)
	check(r[0] and r[1] and v.position.distance_to(_at(-5, 0)) < 60.0, "et il sort par là")
	_remove_dikes()
	check(not grid.is_wall_at(_at(-2, 1)) and not grid.is_blocked_at(_at(-2, 1)), "retirée, elle libère le passage")

func _check_foe() -> void:
	_ring()
	var v: Human = _ready_villager(0, 0)
	var foe: Human = game.spawn_foe("pillard", _at(-4, 0))
	foe.attack(v, false)
	var r: Array[bool] = await _walks_clear(foe, func() -> bool: return foe.get_siege_target() is Dike, 30.0)
	check(r[0] and r[1], "un pillard qui ne peut pas passer s'en prend à la digue")
	foe.health.kill()
	_remove_dikes()
