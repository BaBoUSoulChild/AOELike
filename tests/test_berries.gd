extends "res://tests/base_test.gd"

## Buissons de baies (#103) : une nourriture sûre, près de la Maison commune. Un
## bosquet visible dès le début, loin des meutes ; on cueille comme on coupe
## du bois ; un buisson cueilli reste là, sans baies.

var tc: TownCenter

func wants_wildlife() -> bool:
	return true

func wants_berries() -> bool:
	return true

func run() -> void:
	tc = game._town_center
	# le compte part de zéro, sans les réserves du départ (#148)
	game._food = 0
	game._update_resource_label()
	_check_grove()
	_check_announce()
	await _check_picking()

## Au départ, un toast et un signal sur la mini-carte disent où sont les baies (#172).
func _check_announce() -> void:
	var at: Vector2 = game.berries_center()
	var where: String = game.direction_text(at - tc.position)
	var toast: ToastStack.Toast = game._toasts.find_toast("Des baies " + where)
	check(at != Vector2.INF and toast != null and toast.world_pos == at,
		"un toast « Des baies %s » : le cliquer mène au bosquet" % where)
	check(game._mini_map.is_pinging() and game._mini_map.ping_world == at, "un signal clignote sur la mini-carte")
	var told: Narrator.Entry = game._narrator.chronicle[0] if not game._narrator.chronicle.is_empty() else null
	check(told != null and told.event == "debut" and told.text.contains("Des baies poussent " + where),
		"le narrateur le dit dans son accueil")
	check(game.direction_text(Vector2(0, -10)) == "au nord" and game.direction_text(Vector2(10, 0)) == "à l'est"
		and game.direction_text(Vector2(-10, 10)) == "au sud-ouest", "nord en haut de l'écran, est à droite")

func _bushes() -> Array[ResourceNode]:
	var out: Array[ResourceNode] = []
	for n: ResourceNode in game._resource_nodes:
		if n.berries:
			out.append(n)
	return out

# --- Le bosquet ----------------------------------------------------------------
func _check_grove() -> void:
	var bushes: Array[ResourceNode] = _bushes()
	check(bushes.size() == game.BERRY_COUNT, "un bosquet de %d buissons de baies (%d)" % [game.BERRY_COUNT, bushes.size()])
	var near_tc: bool = true
	var far_from_packs: bool = true
	var on_screen: bool = true
	var view := Rect2(tc.position - get_viewport().get_visible_rect().size / 2.0, get_viewport().get_visible_rect().size)
	for b: ResourceNode in bushes:
		var d: float = Boar.tile_distance(b.position, tc.position)
		near_tc = near_tc and d <= game.BERRY_MAX_TC_DISTANCE * sqrt(2.0) + 1.5
		for pack: BoarPack in game.get_packs():
			far_from_packs = far_from_packs and pack.tiles_from_den(b.position) >= game.BERRY_DEN_DISTANCE
		on_screen = on_screen and view.has_point(b.position)
	check(near_tc, "près de la Maison commune")
	check(far_from_packs, "loin des meutes (plus de %.0f tuiles de leur arbre)" % game.BERRY_DEN_DISTANCE)
	check(on_screen, "visibles dès le début, sans bouger la caméra")
	var grouped: bool = bushes.all(func(b: ResourceNode) -> bool:
		return bushes.any(func(o: ResourceNode) -> bool:
			return o != b and Boar.tile_distance(o.position, b.position) <= 1.5))
	check(grouped, "serrés : chaque buisson a un voisin à côté de lui")
	var b0: ResourceNode = bushes[0]
	check(b0.resource_type == ResourceNode.Type.FOOD and b0.quantity == ResourceNode.BERRY_FOOD
		and b0._sprite.texture == ResourceNode.TEX_BERRY,
		"un buisson donne %d de nourriture, chargé de baies" % ResourceNode.BERRY_FOOD)
	check(b0.contains_point(b0.position + Vector2(0, -8)) and not b0.contains_point(b0.position + Vector2(0, -60)),
		"on le vise en cliquant dessus, pas au-dessus")

# --- La cueillette -------------------------------------------------------------
func _check_picking() -> void:
	var bushes: Array[ResourceNode] = _bushes()
	var bush: ResourceNode = bushes[0]
	var v: Villager = game._villagers[0]
	# le reste du bosquet est déjà cueilli : il n'y a plus de voisin
	for b: ResourceNode in bushes:
		if b != bush:
			b.collect(b.quantity)
	game._narrator_box.close()
	bush.quantity = 40
	game._deselect_all()
	v.set_selected(true)
	game._handle_right_action(bush.position + Vector2(0, -8))
	await frames(1)
	check(v._target_resource == bush, "clic droit sur le buisson : le villageois va cueillir")
	var bubble: SpeechBubble = game._bubbles.bubble_of(v)
	check(bubble != null and bubble.kind == "ordre_baies", "il répond par une réplique de cueilleur (« %s »)" % (bubble.text() if bubble != null else ""))
	Engine.time_scale = 4.0
	var carrying: bool = await wait_until(func() -> bool:
		return v.get_carry_amount() > 0 and v._state == Villager.State.GOING_TO_DEPOT, 30.0)
	check(carrying and v._sprite.texture == Villager.TEX_CARRY_BERRIES,
		"il cueille, puis rapporte un panier de baies à la Maison commune")
	var done: bool = await wait_until(func() -> bool:
		return bush.is_depleted() and v._state == Villager.State.FREE and not v._moving and v.get_carry_amount() == 0, 60.0)
	Engine.time_scale = 1.0
	check(done and game._food == 40, "le buisson cueilli, tout est déposé (%d de nourriture, 40 attendus), puis il attend" % game._food)
	check(is_instance_valid(bush) and bush._sprite.texture == ResourceNode.TEX_BERRY_EMPTY and not bush.contains_point(bush.position),
		"cueilli, le buisson reste là, sans baies, et n'est plus ciblable")
	check(bush.is_depleted_at(bush.position), "un clic droit dessus répond « Ressource épuisée »")
	check(game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "buisson_vide"),
		"le narrateur l'explique")
	await shot("bosquet", bush.position, 1.5)
