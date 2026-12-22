extends "res://tests/base_test.gd"

## La pluie de météorites (#77) : aux signes, des traînées de feu ; puis
## les météorites tombent une à une dans la zone, chacune annoncée par une
## ombre au sol ; l'impact abîme les bâtiments (le bois plus que la pierre)
## et blesse les personnages, moins au bord du souffle, pas ceux qui sont à
## l'abri ; les arbres tout près sont arrachés, ceux d'autour prennent feu
## puis ne laissent qu'une souche ; un cratère reste, puis s'efface ; du
## métal céleste au fond de certains cratères, au moins un gisement par
## pluie ; il se récolte comme l'or et s'ajoute aux réserves ; la
## sauvegarde garde la pluie, les cratères et le métal.

var ap: Apocalypses = null
var center: Vector2 = Vector2.ZERO
var base: Vector2i = Vector2i.ZERO

func test_map_size() -> Vector2i:
	return Vector2i(64, 64)

func run() -> void:
	game._narrator_box.close()
	ap = game.build_apocalypses("normale")
	base = free_site("maison", game.TC_TILE + Vector2i(14, 14))
	center = game._tile_to_screen(base.x, base.y)
	cam.position = center
	_check_catalogue()
	_check_plan()
	_check_buildings()
	await _check_people()
	await _check_trees()
	_check_metal()
	await _check_shower()
	_check_save()

func _shower(at: Vector2, magnitude: int = 3) -> MeteorShower:
	var m := MeteorShower.new()
	m.setup(game, at, magnitude, RandomNumberGenerator.new())
	game._add_shower(m)
	m.set_process(false)
	return m

func _end(m: MeteorShower) -> void:
	if is_instance_valid(m) and not m.done:
		m.done = true
		m.finished.emit(m)

# --- Le catalogue -------------------------------------------------------------------------
func _check_catalogue() -> void:
	check(Apocalypses.KINDS.has("meteores"), "la pluie de météorites est une apocalypse en jeu")
	check(Apocalypses.kind_with_article("meteores") == "une pluie de météorites", "« une pluie de météorites »")
	check(Apocalypses.alert_text("meteores", "au nord").begins_with("Des traînées de feu zèbrent le ciel au nord"),
		"ses signes : des traînées de feu")
	check(Costs.text({"metal": 20, "or": 10}) == "10 or et 20 métal céleste", "le métal céleste dans un prix (%s)" % Costs.text({"metal": 20, "or": 10}))
	check(Costs.partitive("metal") == "du métal céleste", "« du métal céleste »")

# --- La pluie : combien, où, quand -----------------------------------------------------------------
func _check_plan() -> void:
	var m: MeteorShower = _shower(center, 3)
	m.start()
	check(m.impacts.size() == 12, "force 3 : 3 + 3 × 3 = 12 météorites (%d)" % m.impacts.size())
	var inside: bool = true
	var sorted: bool = true
	var prev: float = -1.0
	for hit: Dictionary in m.impacts:
		inside = inside and Echelle.ground_distance(hit["at"], center) <= m.radius_m + 0.5
		sorted = sorted and float(hit["t"]) >= prev
		prev = float(hit["t"])
	check(inside, "toutes dans la zone (%.0f m)" % m.radius_m)
	check(sorted and float(m.impacts[0]["t"]) >= MeteorShower.num("ombre", 2.5) - 0.01,
		"l'ombre de la première a le temps de grandir avant l'impact")
	m.t = float(m.impacts[0]["t"]) - 1.0
	check(not m.shadows().is_empty(), "une seconde avant l'impact, son ombre est au sol")
	m.t = float(m.impacts[0]["t"]) - MeteorShower.num("ombre", 2.5) - 0.5
	var early: int = 0
	for s: Array in m.shadows():
		if (s[0] as Vector2) == m.impacts[0]["at"]:
			early += 1
	check(early == 0, "pas avant")
	_end(m)

# --- Les bâtiments ----------------------------------------------------------------------------
func _house(near: Vector2i, material: String) -> Building:
	var t: Vector2i = free_site("maison", near)
	return game.restore_building("maison", t, material, true)

func _check_buildings() -> void:
	var wood: Building = _house(base + Vector2i(-8, 6), "bois")
	var stone: Building = _house(base + Vector2i(-8, 6), "pierre")
	var dw: float = game.meteor_damage(wood, 3, 0.0) / wood.health.max_hp
	var ds: float = game.meteor_damage(stone, 3, 0.0) / stone.health.max_hp
	var edge: float = game.meteor_damage(wood, 3, 1.0) / wood.health.max_hp
	check(is_equal_approx(dw, 0.3), "force 3, en plein dessus : le bois perd 30 %% de ses PV (%.2f)" % dw)
	check(is_equal_approx(ds, 0.21), "la pierre, 21 %% (%.2f)" % ds)
	check(edge < dw * 0.4, "au bord du souffle, bien moins (%.2f)" % edge)
	var m: MeteorShower = _shower(center, 3)
	game.meteor_impact(m, wood.position)
	check(wood.health.ratio() < 0.75 and int(m.tally["batiments"]) == 1, "un impact sur la maison l'abîme, le bilan le compte")
	var weak: Building = _house(base + Vector2i(8, -8), "bois")
	weak.health.hp = weak.health.max_hp * 0.1
	game.meteor_impact(m, weak.position)
	check(weak.is_ruined() and weak.has_collapsed and int(m.tally["detruits"]) == 1, "une maison affaiblie s'effondre")
	var far: Building = _house(base + Vector2i(20, 0), "bois")
	game.meteor_impact(m, far.position + Vector2(Echelle.pixels_per_ground_metre(Vector2.RIGHT) * (m.blast_m() + 12.0), 0.0))
	check(far.health.ratio() == 1.0, "hors du souffle, rien")
	check(game.get_craters().size() >= 3, "chaque impact laisse un cratère")
	_end(m)
	for b: Building in [wood, stone, weak, far]:
		b.health.take_damage(10000.0)

# --- Les personnages -----------------------------------------------------------------------------
func _check_people() -> void:
	park_others([])
	var spot: Vector2i = game._find_free_tile_near(base + Vector2i(0, 4))
	var at: Vector2 = game._tile_to_screen(spot.x, spot.y)
	var v: Human = game._spawn_villager_at(spot.x, spot.y)
	var s: Human = game._spawn_villager_at(spot.x, spot.y)
	await frames(2)
	s._enter_shelter()
	var m: MeteorShower = _shower(at, 2)
	var hv: float = v.health.hp
	var hs: float = s.health.hp
	game.meteor_impact(m, v.position)
	check(is_equal_approx(hv - v.health.hp, 12.0), "en plein dessus : 6 PV par point de force (%.1f)" % (hv - v.health.hp))
	check(v.is_stunned(), "sonné un instant")
	check(s.health.hp == hs, "à l'abri, personne ne risque rien")
	check(int(m.tally["blesses"]) == 1, "le bilan compte les blessés")
	s._leave_shelter()
	_end(m)
	for u: Human in [v, s]:
		u.health.kill(null)

# --- Les arbres -------------------------------------------------------------------------------------
func _check_trees() -> void:
	var tree: ResourceNode = null
	for n: ResourceNode in game._resource_nodes:
		if is_instance_valid(n) and n.is_tree() and not n.is_depleted() and n.position.distance_to(center) > 500.0:
			tree = n
			break
	check(tree != null, "un arbre pour la météorite")
	var m: MeteorShower = _shower(tree.position, 3)
	game.meteor_impact(m, tree.position)
	check(tree.is_depleted(), "sous l'impact, l'arbre est arraché")
	_end(m)
	var other: ResourceNode = null
	for n: ResourceNode in game._resource_nodes:
		if is_instance_valid(n) and n.is_tree() and not n.is_depleted():
			other = n
			break
	game.set_tree_on_fire(other, 0.3)
	check(game.is_burning(other) and other.get_node_or_null("Feu") != null, "un arbre prend feu : des flammes dans sa cime")
	await wait_until(func() -> bool: return not game.is_burning(other), 3.0)
	check(other.is_depleted() and other.toppled, "il brûle, puis il ne reste qu'une souche")

# --- Le métal céleste ---------------------------------------------------------------------------------
func _check_metal() -> void:
	var spot: Vector2i = game._find_free_tile_near(base + Vector2i(-4, -4))
	var at: Vector2 = game._tile_to_screen(spot.x, spot.y)
	var m: MeteorShower = _shower(at, 1)
	game.meteor_impact(m, at, true)
	check(m.veins.size() == 1, "un gisement de métal céleste au fond du cratère")
	if m.veins.is_empty():
		return
	var vein: ResourceNode = m.veins[0]
	var q: Array = Apocalypses.cfg().get_value("meteores", "metal_quantite", [60, 120])
	check(vein.resource_type == ResourceNode.Type.METAL and vein.quantity >= int(q[0]) and vein.quantity <= int(q[1]),
		"rare : de %d à %d unités (%d)" % [q[0], q[1], vein.quantity])
	check(game.blocks_path(vein), "un rocher : on en fait le tour")
	check(int(m.tally["metal"]) == vein.quantity, "le bilan compte le métal")
	check(not game._metal_icon.visible, "la barre ne montre pas le métal tant qu'on n'en a pas")
	game._on_villager_collected(ResourceNode.Type.METAL, 12)
	check(game.stock("metal") == 12, "déposé, il s'ajoute aux réserves")
	check(game._metal_icon.visible and game._metal_value.text == "12", "et la barre le montre")
	var right: float = game._resource_back.position.x + game._resource_back.get_combined_minimum_size().x
	check(right < game._encyclopedia_button.get_global_rect().position.x,
		"la barre se serre : elle ne passe pas sous « Encyclopédie » (%.0f px)" % right)
	var v: Human = game._villagers[0]
	v.go_collect(vein, game._town_center.get_deposit_position())
	check(v.activity() == "metal", "un villageois l'extrait, sous son icône à lui")
	v.stop()
	_end(m)

# --- Une vraie pluie, du début à la fin ------------------------------------------------------------
func _check_shower() -> void:
	var e: Apocalypses.Event = ap.trigger("meteores", true, 1, center)
	await frames(2)
	var ms: Array[MeteorShower] = game.get_showers()
	check(ms.size() == 1 and not ms[0].started, "aux signes, les traînées de feu, pas encore de météorite")
	if ms.is_empty():
		return
	var m: MeteorShower = ms[0]
	ap.elapsed = e.at
	ap.tick()
	check(m.started and m.impacts.size() == 6, "au choc, la pluie commence : force 1, 6 météorites")
	var ended: Array = []
	m.finished.connect(func(x: MeteorShower) -> void: ended.append(x.tally.duplicate()))
	m.t = float(m.impacts[-1]["t"]) + 0.1
	await wait_until(func() -> bool: return not ended.is_empty(), 3.0)
	var tally: Dictionary = ended[0] if not ended.is_empty() else {}
	check(int(tally.get("impacts", 0)) == 6, "toutes tombent, puis elle finit")
	check(int(tally.get("gisements", 0)) >= 1, "au moins un gisement de métal par pluie")
	check(game.get_showers().is_empty(), "plus de pluie en cours")

# --- La sauvegarde ------------------------------------------------------------------------------------
func _check_save() -> void:
	var m: MeteorShower = _shower(center, 2)
	m.start()
	m.t = 3.0
	m.tally["impacts"] = 2
	var d: Dictionary = m.to_dict()
	_end(m)
	var r: MeteorShower = game.restore_shower(d)
	r.set_process(false)
	check(r.started and r.impacts.size() == m.impacts.size() and is_equal_approx(r.t, 3.0) and int(r.tally["impacts"]) == 2,
		"une pluie sauvegardée reprend où elle en était")
	_end(r)
	var c: Crater = game.get_craters()[0]
	c.age = 20.0
	var cr: Crater = game.restore_crater(c.to_dict())
	check(cr.position == c.position and is_equal_approx(cr.age, 20.0), "un cratère sauvegardé revient")
	c.age = c.life
	cr.age = cr.life
	game._metal = 37
	var data: Dictionary = SaveGame.capture(game)
	check(int((data["reserves"] as Dictionary).get("metal", 0)) == 37, "le métal céleste des réserves est sauvegardé")
	check((data["crateres"] as Array).size() >= 1, "les cratères aussi")
