extends "res://tests/base_test.gd"

## Ressource suivante (#102), comme dans Age of Empires II : quand sa
## ressource est épuisée, le villageois passe à une voisine du même type,
## dans un rayon court et hors de la zone d'une meute ; sinon il rapporte sa
## charge et attend. Il ne traverse jamais seul la carte.

var tc: TownCenter

func wants_wildlife() -> bool:
	return true

func run() -> void:
	tc = game._town_center
	_check_rule()
	await _check_neighbour_then_stop()

# --- La règle, sans faire marcher personne -----------------------------------
func _check_rule() -> void:
	var tree: SceneTree = get_tree()
	var pack: BoarPack = game.get_packs()[0]
	var den: Vector2 = pack.position
	# une seule meute pendant ce test : selon la carte tirée, l'arbre « hors
	# zone » pouvait tomber dans la zone d'une autre meute, ou près de son arbre
	for other: BoarPack in game.get_packs().slice(1):
		for boar: Boar in other.alive():
			boar.take_damage(10000.0)
		other.den.collect(other.den.quantity)
	var to_tc: Vector2 = (IsoUtils.screen_to_tile(tc.position) - IsoUtils.screen_to_tile(den)).normalized()
	# un arbre hors de la zone de la meute, un autre dedans, à 3,5 tuiles de lui
	var outside: ResourceNode = _gold_at(den, to_tc * 4.5, ResourceNode.Type.WOOD)
	var inside: ResourceNode = _gold_at(den, to_tc * 1.0, ResourceNode.Type.WOOD)
	_keep_only(ResourceNode.Type.WOOD, [outside, inside, pack.den])
	check(Boar.tile_distance(outside.position, inside.position) < Human.NEXT_RESOURCE_TILES
		and BoarPack.guards(tree, inside.position) and not BoarPack.guards(tree, outside.position),
		"un arbre voisin est dans la zone d'alerte d'une meute, l'autre non")
	var from_outside: ResourceNode = Human.next_resource(tree, ResourceNode.Type.WOOD, outside.position + Vector2(10, 0))
	check(from_outside == outside, "il prend l'arbre voisin hors de la zone")
	outside.collect(outside.quantity)
	check(Human.next_resource(tree, ResourceNode.Type.WOOD, outside.position) == null,
		"jamais celui de la zone d'une meute, même tout près : il s'arrête")
	for boar: Boar in pack.alive():
		boar.take_damage(10000.0)
	check(Human.next_resource(tree, ResourceNode.Type.WOOD, outside.position) == inside,
		"la meute abattue, son coin redevient une forêt comme une autre")

# --- En partie : la voisine, puis l'arrêt à la Maison commune ---------------------
func _check_neighbour_then_stop() -> void:
	var v: Villager = game._villagers[0]
	var first: ResourceNode = _nearest_gold()
	# vers l'extérieur, loin de la Maison commune
	var out: Vector2 = (IsoUtils.screen_to_tile(first.position) - IsoUtils.screen_to_tile(tc.position)).normalized()
	var neighbour: ResourceNode = _gold_at(first.position, out * 2.0)
	var far: ResourceNode = _gold_at(first.position, out * 7.0)
	_keep_only(ResourceNode.Type.GOLD, [first, neighbour, far])
	first.quantity = 10
	neighbour.quantity = 10
	var near_tiles: float = Boar.tile_distance(first.position, neighbour.position)
	var far_tiles: float = Boar.tile_distance(neighbour.position, far.position)
	log_line("or : voisin à %.1f tuiles, lointain à %.1f tuiles du voisin" % [near_tiles, far_tiles])
	Engine.time_scale = 4.0
	v.go_collect(first, tc.get_deposit_position())
	var moved: bool = await wait_until(func() -> bool:
		return first.is_depleted() and v._target_resource == neighbour, 60.0)
	check(moved, "son rocher épuisé, il passe au rocher voisin, à %.1f tuiles" % near_tiles)
	var went_far: Array[bool] = [false]
	var stopped: bool = await wait_until(func() -> bool:
		if v._target_resource == far:
			went_far[0] = true
		return neighbour.is_depleted() and v._state == Villager.State.FREE and not v._moving, 90.0)
	check(stopped and not went_far[0] and v.get_carry_amount() == 0,
		"le voisin épuisé, il ne part pas au rocher lointain (%.1f tuiles) : il rapporte son or et attend" % far_tiles)
	check(Echelle.ground_distance(v.position, tc.position) < Echelle.metres(TownCenter.FOOTPRINT_TILES), "il attend à la Maison commune, pas au milieu de la carte")
	Engine.time_scale = 1.0
	check(game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool:
		return e.event == "or_epuise" and e.text.contains("12 m")),
		"le narrateur explique la règle (12 m au plus)")

# --- Outils ---------------------------------------------------------------
## Une ressource du type voulu déplacée à `tiles` (en tuiles) de `from`.
func _gold_at(from: Vector2, tiles: Vector2, type: int = ResourceNode.Type.GOLD) -> ResourceNode:
	var used: Array = _den_trees()
	for n: ResourceNode in game._resource_nodes:
		if int(n.resource_type) == type and not n.is_depleted() and not used.has(n) \
				and not n.has_meta("deplacee") and n.position != from:
			n.set_meta("deplacee", true)
			move_resource(n, IsoUtils.tile_to_screen(IsoUtils.screen_to_tile(from).x + tiles.x,
				IsoUtils.screen_to_tile(from).y + tiles.y))
			return n
	push_error("plus de ressource à déplacer")
	return null

## Épuise toutes les ressources de ce type, sauf celles gardées.
func _keep_only(type: int, keep: Array) -> void:
	for n: ResourceNode in game._resource_nodes.duplicate():
		if int(n.resource_type) == type and not keep.has(n) and not n.is_depleted():
			n.collect(n.quantity)
	game._narrator_box.close()

func _den_trees() -> Array:
	return game.get_packs().map(func(p: BoarPack) -> ResourceNode: return p.den)

func _nearest_gold() -> ResourceNode:
	return nearest_resource(ResourceNode.Type.GOLD, tc.position)
