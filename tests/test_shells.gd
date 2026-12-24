extends "res://tests/base_test.gd"

## Les coquillages (#286) : quand le tsunami se retire, quelques tas restent
## sur les tuiles libres du rivage, avec leur dessin ; un villageois les
## ramasse à la main comme de la nourriture ; le bilan les compte ; la
## sauvegarde les garde (et les poissons aussi), et une ancienne sauvegarde se
## charge toujours.

func wants_landscape() -> bool:
	return true

func test_map_size() -> Vector2i:
	return Vector2i(128, 128)

func test_seed() -> int:
	return 777

var coast: Vector2i = Vector2i.ZERO

func run() -> void:
	game._narrator_box.close()
	coast = game.coast_tile_for(game._town_center.position)
	_check_settings()
	await _check_beach()
	await _check_pick_up()
	await _check_save()

func _piles(shells: bool) -> Array[ResourceNode]:
	var out: Array[ResourceNode] = []
	for n: ResourceNode in game._resource_nodes:
		if is_instance_valid(n) and not n.is_queued_for_deletion() and n.is_beached() and n.shells == shells:
			out.append(n)
	return out

func _tiles(piles: Array[ResourceNode]) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for n: ResourceNode in piles:
		out.append(SaveGame.tile_of(n))
	out.sort()
	return out

func _check_settings() -> void:
	check(is_equal_approx(Tsunami.num("coquillages", 0.0), 1.0) and is_equal_approx(Tsunami.num("coquillages_par_magnitude", 0.0), 0.5)
		and int(Tsunami.num("coquillages_quantite", 0.0)) == 20, "réglages : 1 tas, plus 1 pour 2 points de force, de 20 nourriture")
	check(Encyclopedia.unknown_values("tsunami").is_empty() and int(Encyclopedia.values().get("tsunami.coquillages_quantite")) == 20,
		"l'encyclopédie lit ces réglages")

func _check_beach() -> void:
	check(_piles(true).is_empty(), "pas de coquillages avant le tsunami")
	var ts := Tsunami.new()
	ts.setup(game, coast, game.plan.sea_side, 3)
	game._add_tsunami(ts)
	ts.set_process(false)
	ts.start()
	var guard: int = 0
	while ts.phase == Tsunami.Phase.WAVE and guard < 200:
		ts.advance(ts.ring_period())
		guard += 1
	check(_piles(true).is_empty(), "ni tant que l'eau est là")
	ts.advance(Tsunami.num("reste", 6.0) + 0.01)
	var shells: Array[ResourceNode] = _piles(true)
	var fish: Array[ResourceNode] = _piles(false)
	check(shells.size() == 2 and fish.size() == 2, "force 3 : 2 tas de coquillages, 2 de poissons (%d, %d)" % [shells.size(), fish.size()])
	check(shells.all(func(n: ResourceNode) -> bool: return n.quantity == 20) and int(ts.tally["coquillages"]) == 40
		and int(ts.tally["poissons"]) == 80, "20 de nourriture chacun ; le bilan les compte à part (40)")
	check(shells.all(func(n: ResourceNode) -> bool:
		var k: Vector2i = SaveGame.tile_of(n)
		return ts.flooded.has(k) and int(ts.flooded[k]) < 3 and not game.is_water_tile(k)), "sur la terre, au bord du rivage")
	check(shells[0]._sprite.texture == ResourceNode.TEX_SHELLS and fish[0]._sprite.texture != ResourceNode.TEX_SHELLS
		and ResourceNode.TEX_SHELLS.get_size() == fish[0]._sprite.texture.get_size(), "leur dessin n'est pas celui des poissons, à la même taille")
	check(LodLayer.icon_for(shells[0]) != null, "de loin, une icône de nourriture les montre")
	ts.advance(Tsunami.num("retrait", 6.0) + 0.01)
	check(game._toasts.find_toast("À ramasser sur la plage : 120 bois flotté, 80 nourriture de poissons et 40 de coquillages") != null,
		"un toast fait le compte")
	game._narrator_box.close()
	ts._set_soggy(false)
	ts.queue_free()
	await frames(2)
	await shot("plage", shells[0].position, 1.0)

func _check_pick_up() -> void:
	var pile: ResourceNode = _piles(true)[0]
	var tile: Vector2i = SaveGame.tile_of(pile)
	var v: Villager = nearest_villager(pile.position)
	park_others([v])
	v.position = pile.position + Vector2(60.0, 30.0)
	v._carry_amount = 0
	v.go_collect(pile, game._town_center.get_deposit_position())
	check(v.activity() == "poisson" and v._food_clip() == UnitAnimations.GATHER, "il les ramasse à la main ; son icône : la mer")
	check(game._occupied_tiles.has(tile), "le tas occupe sa tuile")
	await _check_words(pile, v)
	await wait_until(func() -> bool: return v._carry_amount > 0, 15.0)
	check(v._carry_amount > 0 and v._carry_type == ResourceNode.Type.FOOD and v._carry_look == Shoal.CARRY_FISH,
		"il rapporte de la nourriture, dans le panier du pêcheur")
	if is_instance_valid(pile) and not pile.is_depleted():
		pile.collect(pile.quantity)
	await frames(2)
	check(not is_instance_valid(pile) and not game._occupied_tiles.has(tile), "ramassé, le tas disparaît et libère sa tuile")

## L'ordre se dit avec les mots de la plage, pas ceux de la chasse.
func _check_words(pile: ResourceNode, v: Villager) -> void:
	check(game.task_words(pile.position, "recolter") == "ramasser les coquillages"
		and game.task_words(_piles(false)[0].position, "recolter") == "ramasser les poissons",
		"hors de son métier, la question parle de coquillages ou de poissons, pas de gibier")
	game._deselect_all()
	v.set_selected(true)
	game._camera.position = v.position
	await frames(2)
	game._bubbles.clear()
	v._target_resource = null
	game._handle_right_action(pile.position)
	var bubble: SpeechBubble = game._bubbles.bubble_of(v)
	check(v._target_resource == pile and bubble != null and bubble.kind == "ordre_plage", "il répond qu'il va à la plage (« %s »)" % (
		bubble.text() if bubble != null else ""))
	game._deselect_all()

func nearest_villager(from: Vector2) -> Villager:
	var best: Villager = null
	for h: Human in game._villagers:
		var v := h as Villager
		if v != null and not v.is_dead() and (best == null
				or v.position.distance_to(from) < best.position.distance_to(from)):
			best = v
	return best

func _check_save() -> void:
	var left: ResourceNode = _piles(true)[0]
	left.quantity = 13
	var shells: Array[Vector2i] = _tiles(_piles(true))
	var fish: Array[Vector2i] = _tiles(_piles(false))
	var data: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	# une sauvegarde d'avant #286 : sans la clé, ni les tas de nourriture
	var old: Dictionary = data.duplicate(true)
	old["ressources"] = (old["ressources"] as Array).filter(func(e: Dictionary) -> bool:
		return not (bool(e["debris"]) and int(e["type"]) == ResourceNode.Type.FOOD))
	for e: Dictionary in old["ressources"]:
		e.erase("coquillages")
	await _reload(data)
	check(shells.size() == 1 and _tiles(_piles(true)) == shells and _piles(true)[0].quantity == 13
		and _piles(true)[0]._sprite.texture == ResourceNode.TEX_SHELLS, "la sauvegarde garde le tas entamé et son dessin")
	check(fish.size() == 2 and _tiles(_piles(false)) == fish, "et les tas de poissons")
	await _reload(old)
	check(_piles(true).is_empty() and _piles(false).is_empty() and game._resource_nodes.size() > 50,
		"une ancienne sauvegarde se charge, sans coquillages")

func _reload(data: Dictionary) -> void:
	game.queue_free()
	await frames(2)
	SaveGame.pending = data
	await start_game()
	await frames(2)
