extends "res://tests/base_test.gd"

## La tornade (#75) : elle naît d'un orage (les signes), touche le sol et
## serpente à travers la carte au pas d'un villageois, sans en sortir ; elle
## arrache les arbres et sème leur bois, déjà coupé, en tas le long de son
## passage ; elle abîme les bâtiments (le bois bien plus que la pierre,
## l'entretien compte) et peut les détruire ; elle projette et blesse les
## personnages, moins le chevalier, plus lourd ; pas ceux qui sont à l'abri,
## ni deux fois de suite ; elle se dissipe et dit son bilan ; la sauvegarde
## la garde.

var ap: Apocalypses = null
var center: Vector2 = Vector2.ZERO
var base: Vector2i = Vector2i.ZERO

func wants_weather() -> bool:
	return true

func test_map_size() -> Vector2i:
	return Vector2i(64, 64)

func run() -> void:
	game._narrator_box.close()
	ap = game.build_apocalypses("normale")
	game.weather.running = false
	base = free_site("maison", game.TC_TILE + Vector2i(14, 14))
	center = game._tile_to_screen(base.x, base.y)
	cam.position = center
	_check_catalogue()
	_check_damage_rules()
	await _check_buildings()
	await _check_people()
	await _check_trees()
	await _check_path()
	await _check_signs_and_life()
	_check_save()

## Une tornade à pleine force (sa naissance passée), immobile en ce point.
func _twister(at: Vector2, magnitude: int = 3) -> Tornado:
	var e := Apocalypses.Event.new()
	e.kind = "tornade"
	e.magnitude = magnitude
	e.radius = Apocalypses.num("tornade", "rayon_par_magnitude", 2.0) * magnitude
	e.center = at
	var t: Tornado = game._tornado(e, 0.0)
	t.set_process(false)
	t.age = Tornado.GROW
	return t

func _end(t: Tornado) -> void:
	if is_instance_valid(t) and not t.done:
		t.age = t.life
		t.advance(0.0)

# --- Le catalogue ------------------------------------------------------------------------
func _check_catalogue() -> void:
	check(Apocalypses.KINDS.has("tornade"), "la tornade est une apocalypse en jeu")
	check(Apocalypses.kind_with_article("tornade") == "une tornade" and Apocalypses.kind_with_article("seisme") == "un séisme",
		"« une tornade », « un séisme »")
	check(Apocalypses.alert_text("tornade", "au nord").begins_with("Le ciel s'assombrit au nord"),
		"ses signes : le ciel s'assombrit")
	var e: Apocalypses.Event = ap.make_event("tornade", 0.0)
	check(e.magnitude >= 1 and e.magnitude <= 5, "une force de 1 à 5 (%d)" % e.magnitude)

# --- Les règles des dégâts ------------------------------------------------------------------
func _house(near: Vector2i, material: String) -> Building:
	var t: Vector2i = free_site("maison", near)
	return game.restore_building("maison", t, material, true)

func _check_damage_rules() -> void:
	var wood: Building = _house(base + Vector2i(-10, 6), "bois")
	var stone: Building = _house(base + Vector2i(-10, 6), "pierre")
	var dw: float = game.tornado_damage(wood, 3, 1.0) / wood.health.max_hp
	var ds: float = game.tornado_damage(stone, 3, 1.0) / stone.health.max_hp
	check(is_equal_approx(dw, 0.18), "force 3 : le bois perd 18 %% de ses PV par seconde (%.3f)" % dw)
	check(is_equal_approx(ds, 0.063), "la pierre résiste : 6,3 %% (%.3f)" % ds)
	var v: Human = game._spawn_villager_at(base.x - 14, base.y)
	var k: Human = game._spawn_villager_at(base.x - 14, base.y + 1, "chevalier")
	check(game.tornado_weight(v) == 1.0 and game.tornado_weight(k) == 0.5, "le chevalier, plus lourd, résiste deux fois mieux")
	for b: Building in [wood, stone]:
		b.health.take_damage(10000.0)
	for u: Human in [v, k]:
		u.health.kill(null)

# --- Les bâtiments ------------------------------------------------------------------------
func _check_buildings() -> void:
	var wood: Building = _house(base + Vector2i(8, -8), "bois")
	var stone: Building = _house(base + Vector2i(-8, 8), "pierre")
	var t: Tornado = _twister(wood.position)
	t.tile_pos = IsoUtils.screen_to_tile(wood.position)
	game.tornado_sweep(t, 1.0)
	var lw: float = 1.0 - wood.health.ratio()
	t.tile_pos = IsoUtils.screen_to_tile(stone.position)
	game.tornado_sweep(t, 1.0)
	var ls: float = 1.0 - stone.health.ratio()
	check(lw > 0.15 and ls > 0.05 and lw > ls * 2.5, "sous le tourbillon, le bois souffre bien plus que la pierre (%.2f, %.2f)" % [lw, ls])
	check(int(t.tally["batiments"]) == 2, "le bilan compte les bâtiments touchés")
	# un bâtiment mal entretenu souffre davantage
	var worn: Building = _house(base + Vector2i(-8, -8), "bois")
	worn.upkeep = 0.0
	t.tile_pos = IsoUtils.screen_to_tile(worn.position)
	game.tornado_sweep(t, 1.0)
	check(1.0 - worn.health.ratio() > lw * 2.0, "mal entretenu : bien plus de dégâts (%.2f)" % (1.0 - worn.health.ratio()))
	# assez de dégâts : il s'effondre
	var weak: Building = _house(base + Vector2i(8, 8), "bois")
	weak.health.hp = weak.health.max_hp * 0.1
	t.tile_pos = IsoUtils.screen_to_tile(weak.position)
	game.tornado_sweep(t, 1.0)
	check(weak.is_ruined() and weak.has_collapsed, "un bâtiment affaibli s'effondre")
	check(int(t.tally["detruits"]) >= 1, "le bilan compte les bâtiments détruits")
	# loin du tourbillon, rien
	var far: Building = _house(base + Vector2i(20, 0), "bois")
	t.tile_pos = IsoUtils.screen_to_tile(far.position) + Vector2(Echelle.tiles(t.radius_m) + 4.0, 0.0)
	game.tornado_sweep(t, 1.0)
	check(far.health.ratio() == 1.0, "hors du tourbillon, rien")
	_end(t)
	for b: Building in [wood, stone, worn, far]:
		b.health.take_damage(10000.0)

# --- Les personnages -------------------------------------------------------------------------
func _check_people() -> void:
	park_others([])
	var spot: Vector2i = game._find_free_tile_near(base + Vector2i(0, 4))
	var at: Vector2 = game._tile_to_screen(spot.x, spot.y)
	var v: Human = game._spawn_villager_at(spot.x, spot.y)
	var k: Human = game._spawn_villager_at(spot.x, spot.y, "chevalier")
	await frames(2)
	var t: Tornado = _twister(at + Vector2(6.0, 0.0))
	var hv: float = v.health.hp
	var hk: float = k.health.hp
	game.tornado_sweep(t, 0.1)
	check(v.is_flying() and k.is_flying(), "sous le tourbillon, ils sont projetés")
	check(is_equal_approx(hv - v.health.hp, 12.0), "le villageois est blessé : 4 PV par point de force (%.1f)" % (hv - v.health.hp))
	check(is_equal_approx(hk - k.health.hp, 6.0), "le chevalier, plus lourd, deux fois moins (%.1f)" % (hk - k.health.hp))
	check(int(t.tally["projetes"]) == 2, "le bilan compte les habitants projetés")
	var hv2: float = v.health.hp
	game.tornado_sweep(t, 0.1)
	check(v.health.hp == hv2, "pas deux fois de suite")
	await wait_until(func() -> bool: return not v.is_flying() and not k.is_flying(), 5.0)
	var dv: float = t.distance_m(v.position)
	var dk: float = t.distance_m(k.position)
	check(dv > t.radius_m, "il retombe hors du tourbillon (%.1f m)" % dv)
	check(dk < dv, "le chevalier vole moins loin (%.1f m contre %.1f m)" % [dk, dv])
	check(v.is_stunned(), "sonné un instant à l'atterrissage")
	check(not game.path_grid.is_blocked_at(v.position), "jamais dans un obstacle")
	# à l'abri : rien
	var s: Human = game._spawn_villager_at(spot.x, spot.y)
	await frames(2)
	s._enter_shelter()
	t.tile_pos = IsoUtils.screen_to_tile(s.position)
	t._hit_at.clear()
	var hs: float = s.health.hp
	game.tornado_sweep(t, 0.1)
	check(not s.is_flying() and s.health.hp == hs, "à l'abri, personne ne risque rien")
	s._leave_shelter()
	_end(t)
	for u: Human in [v, k, s]:
		u.health.kill(null)

# --- Les arbres et le bois semé ---------------------------------------------------------------
func _check_trees() -> void:
	var tree: ResourceNode = null
	for n: ResourceNode in game._resource_nodes:
		if is_instance_valid(n) and n.is_tree() and not n.is_depleted() and n.position.distance_to(center) > 600.0:
			tree = n
			break
	check(tree != null, "un arbre pour la tornade")
	var q: int = tree.quantity
	var t: Tornado = _twister(tree.position)
	t.tile_pos = IsoUtils.screen_to_tile(tree.position)
	var before: int = int(t.tally["arbres"])
	game.tornado_sweep(t, 0.1)
	check(tree.is_depleted() and tree.toppled, "l'arbre sous le tourbillon est arraché (souche)")
	check(int(t.tally["arbres"]) > before, "le bilan compte les arbres arrachés")
	check(t.carried + float(t.tally["bois"]) >= q * 0.6 - 0.5, "son bois part avec le tourbillon (60 %%)")
	t.carried += 100.0
	game.tornado_drop(t, true)
	check(t.carried < 1.0 and not t.piles.is_empty(), "il retombe en tas, déjà coupé")
	var ok: bool = true
	for p: ResourceNode in t.piles:
		ok = ok and p.debris and p.resource_type == ResourceNode.Type.WOOD \
			and p.quantity <= int(Apocalypses.num("tornade", "tas", 40.0))
	check(ok, "des tas de bois de %d au plus, à ramasser" % int(Apocalypses.num("tornade", "tas", 40.0)))
	check(int(t.tally["bois"]) >= 100, "le bilan compte le bois semé (%d)" % int(t.tally["bois"]))
	_end(t)

# --- Sa route --------------------------------------------------------------------------------
func _check_path() -> void:
	var t: Tornado = _twister(center)
	var start: Vector2 = t.tile_pos
	for i in 100:
		t._move(0.1)
	var gone: float = Echelle.metres((t.tile_pos - start).length())
	check(gone > 10.0 * t.speed_mps * 0.5 and gone <= 10.0 * t.speed_mps + 0.01,
		"en 10 s, elle avance à peu près au pas d'un villageois, en serpentant (%.1f m)" % gone)
	check(t.speed_mps < float(UnitStats.class_sheet("villageois").get("vitesse", 4.0)), "un peu moins vite qu'un villageois : on lui échappe")
	# près du bord, elle revient vers l'intérieur et ne sort jamais de la carte
	t.tile_pos = Vector2(4.0, game.MAP_H * 0.5)
	t.heading = PI
	var inside: bool = true
	for i in 300:
		t._move(0.1)
		inside = inside and t.tile_pos.x >= 2.0 and t.tile_pos.y >= 2.0 and t.tile_pos.x <= game.MAP_W - 3 \
			and t.tile_pos.y <= game.MAP_H - 3
	check(inside and t.tile_pos.x > 4.0, "au bord de la carte, elle fait demi-tour (%.1f)" % t.tile_pos.x)
	_end(t)

# --- Les signes, la vie, le bilan -------------------------------------------------------------
func _check_signs_and_life() -> void:
	var told: Array = []
	var struck: Array = []
	ap.signs.connect(func(e: Apocalypses.Event) -> void: told.append(e))
	ap.struck.connect(func(e: Apocalypses.Event) -> void: struck.append(e))
	game.weather.set_now(Weather.Kind.CLEAR)
	var e: Apocalypses.Event = ap.trigger("tornade", true, 1, center)
	await frames(2)
	check(not told.is_empty() and told[0] == e, "les signes d'abord")
	check(game.weather.current == Weather.Kind.STORM, "un orage éclate : la tornade en naît")
	ap.elapsed = e.at
	ap.tick()
	check(not struck.is_empty(), "puis le tourbillon touche le sol")
	var ts: Array[Tornado] = game.get_tornadoes()
	check(ts.size() == 1, "une tornade traverse la carte")
	if ts.is_empty():
		return
	var t: Tornado = ts[0]
	check(t.magnitude == 1 and is_equal_approx(t.life, 30.0), "force 1 : 30 s de vie (%.0f)" % t.life)
	check(t.intensity() < 0.5, "elle grandit en touchant le sol")
	var ended: Array = []
	t.finished.connect(func(x: Tornado) -> void: ended.append(x))
	t.age = t.life - 0.2
	await wait_until(func() -> bool: return not ended.is_empty(), 3.0)
	check(not ended.is_empty(), "elle se dissipe au bout de sa vie")
	check(game.get_tornadoes().is_empty(), "plus de tornade")

# --- La sauvegarde -----------------------------------------------------------------------------
func _check_save() -> void:
	var t: Tornado = _twister(center, 4)
	t.age = 12.5
	t.carried = 17.0
	t.tally["arbres"] = 5
	var d: Dictionary = t.to_dict()
	_end(t)
	var r: Tornado = game.restore_tornado(d)
	check(r.magnitude == 4 and is_equal_approx(r.age, 12.5) and r.tile_pos.is_equal_approx(t.tile_pos),
		"une tornade sauvegardée reprend où elle en était")
	check(is_equal_approx(r.carried, 17.0) and int(r.tally["arbres"]) == 5, "avec son bois et son bilan")
	check(game.get_tornadoes().has(r), "et traverse de nouveau la carte")
	_end(r)
