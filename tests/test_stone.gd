extends "res://tests/base_test.gd"

## La pierre (#70) : les carrières, la récolte, le compteur du bandeau, et le
## choix du matériau des bâtiments (prix, PV, chantier, dessin, réparation).

var tc: TownCenter
var _saved_bubbles: Settings.BubbleMode

func run() -> void:
	tc = game._town_center
	_saved_bubbles = Settings.bubbles
	Settings.bubbles = Settings.BubbleMode.ALL
	game._narrator_box.close()
	cam.position = tc.position
	_check_map_and_bar()
	await _check_harvest()
	_check_depleted()
	_check_costs()
	await _check_menu()
	await _check_stone_house()
	Settings.bubbles = _saved_bubbles

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _quarries() -> Array[ResourceNode]:
	var out: Array[ResourceNode] = []
	for r: ResourceNode in game._resource_nodes:
		if r.resource_type == ResourceNode.Type.STONE:
			out.append(r)
	return out

## Une tuile libre où poser une maison, la plus proche de la Maison commune.
func _free_tile() -> Vector2i:
	for r: int in range(2, 12):
		for dx: int in range(-r, r + 1):
			for dy: int in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t: Vector2i = game.TC_TILE + Vector2i(dx, dy)
				if game.can_place("maison", t):
					return t
	return Vector2i(-1, -1)

# --- Les carrières et le compteur ------------------------------------------------------
func _check_map_and_bar() -> void:
	var quarries: Array[ResourceNode] = _quarries()
	check(quarries.size() == game.STONE_COUNT and quarries.all(func(q: ResourceNode) -> bool:
		return q._sprite.texture == ResourceNode.TEX_STONE),
		"%d carrières de pierre sur la carte, dessinées en granit" % quarries.size())
	var bar: Node = game._wood_value.get_parent()
	var stone_at: int = game._stone_value.get_index()
	check(game._stone_value.text == "0" and stone_at == game._wood_value.get_index() + 2
		and stone_at < game._gold_value.get_index(),
		"le bandeau compte la pierre (0 au départ), avec son icône, entre le bois et l'or")
	check((bar.get_child(stone_at - 1) as TextureRect).texture == game.ICON_STONE, "son icône est celle de la pierre")

# --- La récolte ----------------------------------------------------------------------
func _check_harvest() -> void:
	var v: Villager = game._villagers[0]
	var quarry: ResourceNode = nearest_resource(ResourceNode.Type.STONE, tc.position)
	quarry.quantity = 30
	game._deselect_all()
	v.set_selected(true)
	game._handle_right_action(quarry.position + Vector2(0, 4))
	await frames(1)
	check(v._target_resource == quarry, "clic droit sur une carrière : le villageois va tailler la pierre")
	var bubble: SpeechBubble = game._bubbles.bubble_of(v)
	check(bubble != null and bubble.kind == "ordre_pierre",
		"il répond par une réplique de tailleur (« %s »)" % (bubble.text() if bubble != null else ""))
	Engine.time_scale = 4.0
	var carrying: bool = await wait_until(func() -> bool:
		return v.get_carry_amount() > 0 and v._state == Villager.State.GOING_TO_DEPOT, 40.0)
	check(carrying and v._carry_type == ResourceNode.Type.STONE and v._sprite.texture == Villager.TEX_CARRY_STONE,
		"il taille, puis rapporte des pierres à la Maison commune")
	await shot("porte_pierre", v.position, 1.6)
	var stone0: int = game._stone
	var deposited: bool = await wait_until(func() -> bool: return game._stone > stone0, 40.0)
	Engine.time_scale = 1.0
	check(deposited and game._stone_value.text == str(game._stone)
		and game._toasts.find_toast("+%d pierre déposée" % game._stone) != null,
		"déposée : le compteur de pierre monte (%d), un toast le dit" % game._stone)
	v.stop()

# --- La carrière épuisée ---------------------------------------------------------------
func _check_depleted() -> void:
	var quarry: ResourceNode = nearest_resource(ResourceNode.Type.STONE, tc.position)
	quarry.collect(quarry.quantity)
	check(quarry.is_depleted() and quarry._sprite.texture == ResourceNode.TEX_STONE_EMPTY
		and _told("pierre_epuisee") != null,
		"une carrière épuisée reste vide, et le narrateur l'explique")

# --- Les prix ------------------------------------------------------------------------
func _check_costs() -> void:
	check(BuildingCatalog.cost("maison", "bois") == {"bois": 30}
		and BuildingCatalog.cost("maison", "pierre") == {"bois": 15, "pierre": 25},
		"maison : 30 bois, ou 15 bois et 25 pierre (%s)" % Costs.text(BuildingCatalog.cost("maison", "pierre")))
	check(BuildingCatalog.stone_cost({"bois": 225, "or": 50}) == {"bois": 95, "pierre": 185, "or": 50},
		"la règle : une caserne de 225 bois et 50 or coûte 95 bois, 185 pierre et 50 or en pierre")
	check(is_equal_approx(BuildingCatalog.max_hp("maison", "pierre"), 150.0)
		and is_equal_approx(BuildingCatalog.work("maison", "pierre"), 90.0),
		"en pierre : 150 PV au lieu de 100, 90 de travail au lieu de 60")

# --- Le menu : deux matériaux ----------------------------------------------------------
func _check_menu() -> void:
	game._deselect_all()
	game._villagers[0].set_selected(true)
	game._wood = 200
	game._stone = 0
	await frames(2)
	var wood_b: Button = game._build_menu.get_button("maison", "bois")
	var stone_b: Button = game._build_menu.get_button("maison", "pierre")
	check(wood_b != null and stone_b != null and stone_b.text == "Maison en pierre · 15 bois et 25 pierre",
		"le menu propose la maison en bois et en pierre (« %s »)" % (stone_b.text if stone_b else "?"))
	check(not wood_b.disabled and stone_b.disabled, "sans pierre, la maison en pierre est grisée")
	game._stone = 25
	await frames(2)
	check(not stone_b.disabled, "avec 25 pierre, elle est possible")
	await shot("menu_pierre", tc.position, 1.0)

# --- La maison en pierre -------------------------------------------------------------
func _check_stone_house() -> void:
	game.start_placement("maison", "pierre")
	check(game.help_text().begins_with("Maison en pierre (15 bois et 25 pierre)"),
		"pendant la pose, l'aide rappelle le matériau et le prix (« %s »)" % game.help_text())
	game.cancel_placement()
	var v: Villager = game._villagers[0]
	var site: Building = game.place_building("maison", _free_tile(), [] as Array[Human], "pierre")
	check(site is House and site.build_material == "pierre" and game._wood == 185 and game._stone == 0
		and is_equal_approx(site.work_needed, 90.0) and is_equal_approx(site.health.max_hp, 150.0),
		"posée en pierre : 15 bois et 25 pierre payés, 90 de travail, 150 PV")
	var back: Dictionary = site.cancel_refund()
	check(back == {"bois": 15, "pierre": 25}, "annulée tout de suite, elle rendrait 15 bois et 25 pierre")
	game._deselect_all()
	game._select_building(site)
	await frames(2)
	check(game._building_panel.get_value_text("materiau") == "pierre", "sa fiche affiche son matériau : pierre")
	game._on_build_tick(v, site, site.work_needed)
	await frames(1)
	check(site.built and site.get_texture() == House.TEX_STONE and site.get_places() == 5,
		"terminée : la maison de granit et d'ardoise, avec ses 5 places")
	await shot("maison_pierre", site.position, 1.6)
	var per_hp: Dictionary = site.repair_cost_per_hp()
	check(is_equal_approx(per_hp.get("pierre", 0.0) * 150.0, 12.5) and is_equal_approx(per_hp.get("bois", 0.0) * 150.0, 7.5),
		"la réparer coûte la moitié de ses matériaux : de la pierre et un peu de bois")
	site.take_damage(110.0)
	await frames(1)
	check(site.get_texture() == House.TEX_STONE_BURNING, "en feu, elle a ses propres dessins : l'ardoise percée")
	await shot("maison_pierre_feu", site.position, 1.6)
