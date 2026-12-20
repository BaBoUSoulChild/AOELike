extends "res://tests/base_test.gd"

## Le séisme (#74) : les dégâts selon la distance, le matériau (le bois
## résiste mieux que la pierre), l'entretien et le renfort ; les
## effondrements qui blessent ; les personnages qui perdent l'équilibre,
## sauf à l'abri ; les arbres qui penchent ; les fissures et les filons
## qu'elles ouvrent ; les répliques ; « Renforcer les fondations » par un
## artisan. La faille (demande du PO du 20/12) : elle reste, personne n'y
## passe, elle engloutit bâtiments, arbres, rochers et personnages, et
## rejette des débris à ramasser ; elle épargne la Maison commune ; les
## vibrations fragilisent ; la sauvegarde la garde.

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
	await _check_fault()
	await _check_farm_swallowed()
	await _check_town_center_spared()
	_check_epicenters()
	await _check_forest()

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
	var upkeep_stone: float = stone.upkeep
	var hp_victim: float = victim.health.hp
	var veins_before: int = _veins()
	var events_before: int = ap.events.size()
	var e: Apocalypses.Event = ap.trigger("seisme", false, 3, center)
	await frames(2)
	check(ap.count == 1 and int(game.tally.get("apocalypses", 0)) == 1, "le séisme frappe, la chronique le compte")
	check(_toast_starts("Séisme de magnitude 3 " + game.where_text(center) + " : "), "un toast dit la magnitude et les dégâts")
	# un bâtiment que la faille a avalé n'existe plus (recette en ligne du 20/12)
	var wood_gone: bool = game.is_gone(wood)
	var stone_gone: bool = game.is_gone(stone)
	check((wood_gone or wood.health.hp < hp_wood) and (stone_gone or stone.health.hp < hp_stone),
		"les bâtiments de la zone sont abîmés")
	if not wood_gone and not stone_gone and not wood.is_ruined() and not stone.is_ruined():
		var lost_wood: float = (hp_wood - wood.health.hp) / wood.health.max_hp
		var lost_stone: float = (hp_stone - stone.health.hp) / stone.health.max_hp
		check(lost_wood < lost_stone + 0.05, "le bois souffre moins que la pierre (%.2f contre %.2f)" % [lost_wood, lost_stone])
	if not stone_gone and not stone.is_ruined():
		check(stone.upkeep < upkeep_stone - 0.01, "les vibrations fragilisent : l'entretien baisse (%.2f)" % stone.upkeep)
	check(game.is_gone(weak) or (weak.has_collapsed and weak.is_ruined()), "un bâtiment mal entretenu s'effondre")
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
	check(cracks != null and cracks.lines.size() >= 2 and cracks.persistent, "le sol se fend : une faille s'ouvre")
	check(game.get_faults().has(cracks) and cracks.width_m >= 2.0 and cracks.width_m <= 3.5,
		"large de %.1f m (2 à 3,5 m selon la magnitude)" % cracks.width_m)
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
		if c is Cracks and (c as Cracks).persistent:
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
	var fine: Cracks = null
	for c: Node in game._map_container.get_children():
		if c is Cracks and not (c as Cracks).persistent:
			fine = c
	check(fine != null and game.get_faults().size() == 1, "la réplique ne fait que des fissures fines, qui s'effacent")
	var fault: Cracks = _cracks()
	await wait_until(func() -> bool: return false, 1.5)
	check(is_instance_valid(fault) and fault.opacity() == 1.0 and not fault.is_processing(), "la faille, elle, reste")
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

# --- La faille ------------------------------------------------------------------------------
func _check_fault() -> void:
	check(is_equal_approx(game.fault_width(5), 3.5) and is_equal_approx(game.fault_width(1), 2.0)
		and game.fault_width(3) > 2.0 and game.fault_width(3) < 3.5, "la faille : de 2 m (magnitude 1) à 3,5 m (magnitude 5)")
	_close_faults()
	# une faille droite, tirée à la main, à travers une maison, un arbre, un
	# rocher et un villageois
	var house: Building = _house(game.TC_TILE + Vector2i(-9, 9), "pierre")
	var ty: int = house.tiles[0].y
	var x0: int = house.tiles[0].x
	var tree_tile: Vector2i = _free_tile_on(ty, x0 + 3, x0 + 7)
	var rock_tile: Vector2i = _free_tile_on(ty, x0 - 7, x0 - 3)
	var tree: ResourceNode = game._add_resource(ResourceNode.Type.WOOD, tree_tile)
	var rock: ResourceNode = game._add_resource(ResourceNode.Type.STONE, rock_tile)
	var tree_wood: int = tree.quantity
	var on_line: Vector2 = game._tile_to_screen(x0 - 1, ty)
	var faller: Human = game._spawn_villager_at(x0 - 1, ty)
	var beside: Human = game._spawn_villager_at(x0 - 1, ty + 3)
	await frames(2)
	park_others([faller, beside])
	faller.position = on_line
	faller.stop()
	beside.stop()
	var a := Vector2(x0 - 9, ty)
	var b := Vector2(x0 + 9, ty)
	var f := Cracks.new()
	f.restore_fault(game._tile_to_screen(x0, ty), [[[a.x, a.y], [b.x, b.y]]], 4, 3.0)
	var stock0: Dictionary = {"bois": game.stock("bois"), "pierre": game.stock("pierre")}
	var house_stone: int = int(house.get_cost().get("pierre", 0))
	var res: Dictionary = game._open_fault(f, ap.rng)
	await frames(2)
	check(game.is_gone(house) and int(res["batiments"]) == 1,
		"une maison sur le chemin de la faille est avalée : pas de ruine posée sur le trou")
	check(not is_instance_valid(tree) or tree.is_queued_for_deletion(), "l'arbre est englouti")
	check(not is_instance_valid(rock) or rock.is_queued_for_deletion(), "le rocher aussi")
	check(faller.is_dead() and int(res["victimes"]) == 1, "celui qui était dans la faille y tombe")
	check(not f.contains(faller.position), "son corps reste au bord")
	check(not beside.is_dead(), "celui qui était à côté est sauf")
	# les débris
	var piles: Array = res["piles"]
	var wood: int = 0
	var stone: int = 0
	var on_edge: bool = true
	for p: ResourceNode in piles:
		check(p.debris and not game.blocks_path(p), "un tas de débris se traverse")
		if p.resource_type == ResourceNode.Type.WOOD:
			wood += p.quantity
		elif p.resource_type == ResourceNode.Type.STONE:
			stone += p.quantity
		on_edge = on_edge and not f.contains(p.position) and f.tile_distance(IsoUtils.screen_to_tile(p.position)) < 4.0
		check(p.quantity <= 60, "60 au plus par tas")
	check(wood >= ceili(tree_wood * 0.6) and wood > 0, "l'arbre englouti laisse du bois à ramasser (%d)" % wood)
	check(stone >= ceili(house_stone * 0.5) + 1, "la maison et le rocher, de la pierre (%d)" % stone)
	check(on_edge, "les tas sont posés au bord de la faille")
	check(game.stock("bois") == stock0["bois"] and game.stock("pierre") == stock0["pierre"], "rien n'entre en réserve sans être ramassé")
	# personne ne passe plus
	var mid: int = x0 + 4
	var from: Vector2 = game._tile_to_screen(mid, ty - 3)
	var to: Vector2 = game._tile_to_screen(mid, ty + 3)
	var path: PackedVector2Array = game.path_grid.find_path(from, to)
	var crosses: bool = false
	var prev: Vector2 = from
	for q: Vector2 in path:
		for k in 8:
			if f.contains(prev.lerp(q, k / 8.0), -0.75):  # le cœur de la faille
				crosses = true
		prev = q
	check(not path.is_empty() and not crosses, "le chemin contourne la faille (%d points)" % path.size())
	check(game.path_grid.is_blocked_at(game._tile_to_screen(mid, ty)), "ses cases sont infranchissables")
	check(not game.can_place("maison", Vector2i(mid, ty - 1)) or not game.can_place("maison", Vector2i(mid - 1, ty)),
		"on ne bâtit plus sur la faille")
	# un tas se ramasse, puis disparaît
	var pile: ResourceNode = piles[0]
	var tile: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(pile.position))
	beside.go_collect(pile, game._town_center.position)
	var q0: int = pile.quantity
	var ref: WeakRef = weakref(pile)
	await wait_until(func() -> bool: return ref.get_ref() == null or (ref.get_ref() as ResourceNode).quantity < q0, 30.0)
	check(not is_instance_valid(pile) or pile.quantity < q0, "un villageois ramasse le tas")
	if is_instance_valid(pile):
		pile.collect(pile.quantity)
	await frames(2)
	check(not is_instance_valid(pile) and not game._occupied_tiles.has(tile), "vide, il disparaît et libère sa tuile")
	# la sauvegarde garde les failles et les tas
	var saved: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	check((saved.get("failles", []) as Array).size() == game.get_faults().size(), "la sauvegarde garde les failles")
	var kept_debris: int = 0
	for r: Variant in saved.get("ressources", []):
		if bool(r.get("debris", false)):
			kept_debris += 1
	var left: int = 0
	for p: ResourceNode in game._resource_nodes:
		if is_instance_valid(p) and p.debris and not p.is_queued_for_deletion():
			left += 1
	check(kept_debris == left and left > 0, "et les tas de débris (%d)" % kept_debris)
	var g := Cracks.new()
	g.restore_fault(Vector2(saved["failles"][-1]["x"], saved["failles"][-1]["y"]), saved["failles"][-1]["lignes"], 4, 3.0)
	check(g.blocked_cells() == f.blocked_cells(), "une faille reprise bloque les mêmes cases")
	g.free()

func _free_tile_on(ty: int, from_x: int, to_x: int) -> Vector2i:
	for x in range(from_x, to_x + 1):
		var t := Vector2i(x, ty)
		if not game._occupied_tiles.has(t) and not game._fault_tiles.has(t):
			return t
	return Vector2i(from_x, ty)

## Une ferme sur le chemin de la faille (recette en ligne du 20/12 : son champ
## restait intact par-dessus le trou) : elle disparaît avec son champ.
func _check_farm_swallowed() -> void:
	_close_faults()
	var t: Vector2i = free_site("ferme", game.TC_TILE + Vector2i(12, -12))
	var farm: Farm = game.restore_building("ferme", t, "bois", true) as Farm
	await frames(2)
	var field: ResourceNode = farm.field
	check(field != null and game._resource_nodes.has(field), "la ferme a son champ")
	var mid: Vector2i = farm.tiles[farm.tiles.size() / 2]
	var f := Cracks.new()
	f.restore_fault(game._tile_to_screen(mid.x, mid.y), [[[mid.x - 8.0, float(mid.y)], [mid.x + 8.0, float(mid.y)]]], 4, 3.0)
	var buildings0: int = game._buildings.size()
	var res: Dictionary = game._open_fault(f, ap.rng)
	var field_in_list: bool = game._resource_nodes.has(field)
	await frames(2)
	check(int(res["batiments"]) == 1 and game.is_gone(farm) and game._buildings.size() == buildings0 - 1,
		"la ferme sur la faille est avalée")
	check((not is_instance_valid(field) or field.is_queued_for_deletion()) and not field_in_list,
		"son champ disparaît avec elle")
	var wood: int = 0
	for p: ResourceNode in res["piles"]:
		if p.resource_type == ResourceNode.Type.WOOD:
			wood += p.quantity
	check(wood >= 30, "elle laisse la moitié de son bois en débris (%d)" % wood)
	_close_faults()

## Un séisme sous la Maison commune : la faille s'arrête devant elle.
func _check_town_center_spared() -> void:
	var tc: Building = game._town_center
	tc.health.hp = tc.health.max_hp
	tc.reinforced = true
	var origin: Vector2 = game.fault_origin(tc.position)
	check(not game._fault_forbidden(IsoUtils.round_tile(IsoUtils.screen_to_tile(origin))),
		"un épicentre sous la Maison commune : la faille part d'à côté")
	var before: int = game.get_faults().size()
	ap.trigger("seisme", false, 5, tc.position)
	await frames(2)
	var f: Cracks = game.get_faults()[-1]
	check(game.get_faults().size() == before + 1, "un séisme de magnitude 5 sous la Maison commune")
	var touched: bool = false
	var mine: Array[Vector2i] = f.tiles()
	for t: Vector2i in tc.tiles:
		touched = touched or mine.has(t)
	check(not tc.is_ruined() and not touched, "la faille s'arrête devant la Maison commune")
	var points: int = 0
	for pts: PackedVector2Array in f.tile_lines:
		points += pts.size()
	check(points >= 2, "mais elle s'ouvre à côté (%d points)" % points)
	await shot("faille", f.position, 0.5)

## L'épicentre tombe rarement sur la Maison commune (décision du PO du 20/12).
func _check_epicenters() -> void:
	var near: int = 0
	var far_ok: bool = true
	var n: int = 2000
	for i in n:
		var d: float = Echelle.metres(ap.epicenter_offset().length())
		if d < 40.0:
			near += 1
		far_ok = far_ok and d <= 120.01
	check(far_ok, "l'épicentre reste à 120 m au plus du village")
	var share: float = float(near) / float(n)
	check(share > 0.06 and share < 0.14, "une fois sur dix seulement à moins de 40 m de la Maison commune (%.1f %%)" % (share * 100.0))

## En forêt, la faille abat aussi les arbres autour : on la voit.
func _check_forest() -> void:
	_close_faults()
	var at: Vector2i = game.TC_TILE + Vector2i(9, -7)
	at = Vector2i(clampi(at.x, 6, game.MAP_W - 7), clampi(at.y, 6, game.MAP_H - 7))
	# une forêt toute neuve à cet endroit
	for n: ResourceNode in game._resource_nodes.duplicate():
		if is_instance_valid(n) and (IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position)) - at).abs().x <= 5 \
				and (IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position)) - at).abs().y <= 5:
			SaveGame._remove_resource(game, n)
	await frames(1)
	var planted: Array[ResourceNode] = []
	for dx in range(-5, 6):
		for dy in range(-5, 6):
			var t: Vector2i = at + Vector2i(dx, dy)
			if game._occupied_tiles.has(t) or game._fault_tiles.has(t):
				continue
			planted.append(game._add_resource(ResourceNode.Type.WOOD, t))
	await frames(2)
	var f := Cracks.new()
	f.restore_fault(game._tile_to_screen(at.x, at.y), [[[at.x - 5.0, at.y], [at.x + 5.0, at.y]]], 2, 2.4)
	var res: Dictionary = game._open_fault(f, ap.rng)
	await frames(2)
	var reach: float = f.half_width_tiles() + Echelle.tiles(8.0)
	var standing_near: int = 0
	var fallen: int = 0
	var far_standing: int = 0
	for n: ResourceNode in planted:
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			fallen += 1
			continue
		var d: float = f.tile_distance(IsoUtils.screen_to_tile(n.position))
		if d <= reach and not n.is_depleted():
			standing_near += 1
		elif n.is_depleted():
			fallen += 1
		elif d > reach:
			far_standing += 1
	check(standing_near == 0 and fallen > 0, "les arbres sur la faille et à 8 m autour tombent (%d)" % fallen)
	check(far_standing > 0, "plus loin, la forêt reste debout (%d)" % far_standing)
	check(int(res["arbres"]) == fallen, "le bilan compte les arbres perdus")
	check(int(res["tas"]) > 0, "leur bois est rejeté en débris")
	check(not _toast_starts("Vous avez abattu"), "sans récit d'abattage")
	await wait_until(func() -> bool: return false, 1.5)  # les arbres ont fini de tomber
	await shot("foret", f.position, 0.5)

## Referme les failles déjà ouvertes (pour le test seulement) : celles des
## séismes tirés au hasard ne doivent pas gêner les vérifications suivantes.
func _close_faults() -> void:
	for f: Cracks in game.get_faults():
		game._unblock(f)
		f.queue_free()
	game._faults.clear()
	game._fault_tiles.clear()
