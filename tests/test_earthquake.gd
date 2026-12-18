extends "res://tests/base_test.gd"

## Le séisme (#74) : les dégâts selon la distance, le matériau (le bois
## résiste mieux que la pierre), l'entretien et le renfort ; les
## effondrements qui blessent ; les personnages qui perdent l'équilibre,
## sauf à l'abri ; les arbres qui penchent ; les fissures et les filons
## qu'elles ouvrent ; les répliques ; « Renforcer les fondations » par un
## artisan.

var ap: Apocalypses = null
var center: Vector2 = Vector2.ZERO

func run() -> void:
	game._narrator_box.close()
	ap = game.build_apocalypses("normale")
	var spot: Vector2i = free_site("maison", game.TC_TILE + Vector2i(0, 10))
	center = game._tile_to_screen(spot.x, spot.y)
	cam.position = center
	_check_damage_rules()
	await _check_quake()
	await _check_aftershock()
	await _check_reinforce()

func _event(magnitude: int, at: Vector2) -> Apocalypses.Event:
	var e := Apocalypses.Event.new()
	e.kind = "seisme"
	e.magnitude = magnitude
	e.radius = Apocalypses.num("seisme", "rayon_par_magnitude", 24.0) * magnitude
	e.center = at
	return e

func _house(near: Vector2i, material: String) -> Building:
	var t: Vector2i = free_site("maison", near)
	return game.restore_building("maison", t, material, true)

# --- Les règles des dégâts ------------------------------------------------------------------
func _check_damage_rules() -> void:
	var wood: Building = _house(game.TC_TILE + Vector2i(-8, 8), "bois")
	var stone: Building = _house(game.TC_TILE + Vector2i(-8, 8), "pierre")
	var e: Apocalypses.Event = _event(4, wood.position)
	var dw: float = _damage(e, wood) / wood.health.max_hp
	var e2: Apocalypses.Event = _event(4, stone.position)
	var ds: float = _damage(e2, stone) / stone.health.max_hp
	check(is_equal_approx(ds, 0.4), "à l'épicentre, magnitude 4 : la pierre perd 40 %% de ses PV (%.2f)" % ds)
	check(is_equal_approx(dw, 0.24), "le bois, souple, seulement 24 %% (%.2f)" % dw)
	var far: Apocalypses.Event = _event(4, wood.position + Vector2(Echelle.pixels_per_ground_metre(Vector2.RIGHT) * 48.0, 0.0))
	var dhalf: float = _damage(far, wood) / wood.health.max_hp
	check(dhalf > 0.0 and dhalf < dw * 0.6, "plus loin de l'épicentre, moins de dégâts (%.2f)" % dhalf)
	var out: Apocalypses.Event = _event(1, wood.position + Vector2(Echelle.pixels_per_ground_metre(Vector2.RIGHT) * 60.0, 0.0))
	check(_damage(out, wood) == 0.0, "hors de la zone, rien")
	wood.reinforced = true
	check(is_equal_approx(_damage(e, wood) / wood.health.max_hp, 0.12), "fondations renforcées : deux fois moins")
	wood.reinforced = false
	wood.upkeep = 0.0
	check(_damage(e, wood) / wood.health.max_hp > dw * 2.5, "mal entretenu : jusqu'à trois fois plus")
	wood.upkeep = 1.0
	for b: Building in [wood, stone]:
		b.health.take_damage(10000.0)

func _damage(e: Apocalypses.Event, b: Building) -> float:
	return game.quake_damage(e, b)

# --- Le choc --------------------------------------------------------------------------------
func _check_quake() -> void:
	var base: Vector2i = Vector2i(IsoUtils.screen_to_tile(center).floor())
	var wood: Building = _house(base + Vector2i(3, -3), "bois")
	var stone: Building = _house(base + Vector2i(-3, 3), "pierre")
	var weak: Building = _house(base + Vector2i(4, 4), "pierre")
	weak.upkeep = 0.0
	weak.health.hp = weak.health.max_hp * 0.3
	var near_weak: Vector2i = game._find_free_tile_near(Vector2i(IsoUtils.screen_to_tile(weak.position).floor()) + Vector2i(2, 0))
	var victim: Human = game._spawn_villager_at(near_weak.x, near_weak.y)
	var walker: Human = game._spawn_villager_at(base.x + 1, base.y + 1)
	var hidden: Human = game._spawn_villager_at(base.x - 1, base.y + 1)
	await frames(2)
	park_others([victim, walker, hidden])
	victim.position = weak.position + Vector2(0.0, weak.get_footprint_half().y + 10.0)
	victim.stop()
	hidden._enter_shelter()
	walker.move_to(walker.position + Vector2(300.0, 0.0))
	await frames(2)
	var hp_wood: float = wood.health.hp
	var hp_stone: float = stone.health.hp
	var hp_victim: float = victim.health.hp
	var veins_before: int = _veins()
	var events_before: int = ap.events.size()
	var e: Apocalypses.Event = ap.trigger("seisme", false, 3, center)
	await frames(2)
	check(ap.count == 1 and int(game.tally.get("apocalypses", 0)) == 1, "le séisme frappe, la chronique le compte")
	check(_toast_starts("Séisme de magnitude 3 " + game.where_text(center) + " : "), "un toast dit la magnitude et les dégâts")
	check(wood.health.hp < hp_wood and stone.health.hp < hp_stone, "les bâtiments de la zone sont abîmés")
	var lost_wood: float = (hp_wood - wood.health.hp) / wood.health.max_hp
	var lost_stone: float = (hp_stone - stone.health.hp) / stone.health.max_hp
	check(lost_wood < lost_stone + 0.05, "le bois souffre moins que la pierre (%.2f contre %.2f)" % [lost_wood, lost_stone])
	check(weak.has_collapsed and weak.is_ruined(), "un bâtiment mal entretenu s'effondre")
	check(victim.health.hp < hp_victim, "et blesse celui qui était tout près")
	var at: Vector2 = walker.position
	check(walker.is_stunned() and not hidden.is_stunned(), "les personnages perdent l'équilibre, pas ceux qui sont à l'abri")
	await wait_until(func() -> bool: return false, 0.5)
	check(walker.position.distance_to(at) < 1.0, "immobile tant qu'il vacille")
	await wait_until(func() -> bool: return not walker.is_stunned(), 6.0)
	await wait_until(func() -> bool: return walker.position.distance_to(at) > 5.0, 2.0)
	check(not walker.is_stunned() and walker.position.distance_to(at) > 5.0, "puis il reprend sa marche")
	hidden._leave_shelter()
	var cracks: Cracks = _cracks()
	check(cracks != null and cracks.lines.size() >= 2, "le sol se fend")
	check(_veins() - veins_before == roundi(0.5 * 3), "des filons s'ouvrent le long des fissures (%d)" % (_veins() - veins_before))
	var knocked: int = 0
	for n: ResourceNode in game._resource_nodes:
		if is_instance_valid(n) and n.knocked:
			knocked += 1
			check(n.cut_stage() == 2 and n.quantity == n.initial_quantity(), "un arbre penché garde son bois")
	log_line("arbres penchés : %d" % knocked)
	var shocks: int = ap.events.size() - events_before
	var after: Array[Apocalypses.Event] = []
	for x: Apocalypses.Event in ap.events:
		if x.aftershock:
			after.append(x)
	check(after.size() >= 1 and after.size() <= 2 and shocks == after.size(), "une ou deux répliques suivent (%d)" % after.size())
	check(after[0].magnitude == 1 and after[0].at - ap.elapsed >= 59.0 and after[0].at - ap.elapsed <= 181.0,
		"plus faibles, dans les trois minutes")
	check((cam as IsoCamera).is_shaking(), "l'écran tremble")
	await shot("seisme", center, 0.6)
	check(e.magnitude == 3, "magnitude 3")

func _toast_starts(prefix: String) -> bool:
	for t: Variant in game._toasts._toasts:
		if str(t.text).begins_with(prefix):
			return true
	return false

func _veins() -> int:
	var n: int = 0
	for r: ResourceNode in game._resource_nodes:
		if is_instance_valid(r) and not r.is_depleted() \
				and (r.resource_type == ResourceNode.Type.GOLD or r.resource_type == ResourceNode.Type.STONE):
			n += 1
	return n

func _cracks() -> Cracks:
	for c: Node in game._map_container.get_children():
		if c is Cracks:
			return c
	return null

# --- La réplique ----------------------------------------------------------------------------
func _check_aftershock() -> void:
	var first: Apocalypses.Event = null
	for x: Apocalypses.Event in ap.events:
		if x.aftershock:
			first = x
			break
	var before: int = ap.events.size()
	ap.elapsed = first.at
	ap.tick()
	await frames(2)
	check(_toast_starts("Réplique"), "la réplique frappe")
	check(ap.count == 1 and ap.events.size() == before - 1, "sans compter pour un nouveau séisme, ni en amener d'autres")
	for x: Apocalypses.Event in ap.events.duplicate():
		if x.aftershock:
			ap.events.erase(x)

# --- Le renfort -----------------------------------------------------------------------------
func _check_reinforce() -> void:
	var house: Building = _house(game.TC_TILE + Vector2i(6, -6), "pierre")
	check(Building.reinforce_cost(house.get_cost()) == {"bois": 10, "pierre": 10},
		"le renfort d'une maison : 10 bois et 10 pierre (le minimum)")
	check(Building.reinforce_cost({"bois": 300, "or": 200}) == {"bois": 50, "pierre": 50},
		"celui de l'hôpital : 20 %% de son prix, moitié bois, moitié pierre")
	game._select_building(house)
	game._layout_left_panels()
	await frames(1)
	check(not game._building_panel._reinforce.visible, "sans artisan, pas de bouton")
	check(not game.reinforce_foundations(house) and _toast_starts("Il faut un artisan"), "et l'ordre est refusé")
	var t: Vector2i = game._find_free_tile_near(Vector2i(IsoUtils.screen_to_tile(house.position).floor()) + Vector2i(3, 0))
	var artisan: Human = game._spawn_villager_at(t.x, t.y, "artisan")
	await frames(2)
	park_others([artisan])
	game._add_stock("bois", 50)
	game._add_stock("pierre", 50)
	game._layout_left_panels()
	await frames(1)
	var button: Button = game._building_panel._reinforce
	check(button.visible and button.text == "Renforcer contre les séismes (10 bois et 10 pierre)",
		"la fiche propose « %s »" % button.text)
	var wood0: int = game.stock("bois")
	button.pressed.emit()
	check(house.is_reinforcing() and game.stock("bois") == wood0 - 10, "payé, l'artisan s'y met")
	await wait_until(func() -> bool: return house.reinforced, 60.0)
	check(house.reinforced and not house.is_reworking(), "les fondations sont renforcées")
	check(_toast_starts("Fondations renforcées"), "un toast le dit")
	game._layout_left_panels()
	await frames(1)
	check(not button.visible and game._building_panel.get_value_text("fondations").contains("renforcées"),
		"la fiche l'indique, le bouton disparaît (« %s »)" % game._building_panel.get_value_text("fondations"))
	var saved: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	var kept: bool = false
	for b: Variant in saved.get("batiments", []):
		if bool(b.get("renfort", false)):
			kept = true
	check(kept, "la sauvegarde garde le renfort")
