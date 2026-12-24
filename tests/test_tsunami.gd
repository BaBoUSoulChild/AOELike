extends "res://tests/base_test.gd"

## Le tsunami (#76) : il frappe la côte (#73). Aux signes, la mer se retire ;
## la vague envahit la terre, plus loin selon la force et face à son centre
## qu'aux bouts ; les bâtiments sont abîmés (le bois plus que la pierre),
## les personnages emportés vers l'intérieur et blessés, pas ceux qui sont à
## l'abri ; une digue debout arrête l'eau, une vague trop forte la fait céder
## et passe, affaiblie ; l'eau se retire, laisse un sol détrempé qui ralentit,
## du bois flotté et des poissons ; le panneau attend ; la sauvegarde garde
## le tsunami.

func wants_landscape() -> bool:
	return true

func test_map_size() -> Vector2i:
	return Vector2i(128, 128)

func test_seed() -> int:
	return 777

var ap: Apocalypses = null
var coast: Vector2i = Vector2i.ZERO
var inland: Vector2i = Vector2i.ZERO

func run() -> void:
	game._narrator_box.close()
	ap = game.build_apocalypses("normale")
	coast = game.coast_tile_for(game._town_center.position)
	inland = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)][game.plan.sea_side]
	_check_catalogue()
	_check_coast()
	_check_wave()
	await _check_people()
	_check_buildings()
	_check_dikes()
	await _check_ebb()
	await _check_signs_and_struck()
	_check_save()

func _tsunami(force: int, at: Vector2i = coast) -> Tsunami:
	var ts := Tsunami.new()
	ts.setup(game, at, game.plan.sea_side, force)
	game._add_tsunami(ts)
	ts.set_process(false)
	return ts

func _run_wave(ts: Tsunami) -> void:
	ts.start()
	var guard: int = 0
	while ts.phase == Tsunami.Phase.WAVE and guard < 200:
		ts.advance(ts.ring_period())
		guard += 1

func _end(ts: Tsunami) -> void:
	if is_instance_valid(ts):
		ts._set_soggy(false)
		ts.queue_free()

## Jusqu'où l'eau est entrée à cet endroit de la côte (en tuiles depuis le rivage).
func _depth_at(ts: Tsunami, a: int) -> int:
	var best: int = -1
	for k: Vector2i in ts.flooded:
		if ts.along(k) == a:
			best = maxi(best, int(ts.flooded[k]))
	return best

func _check_catalogue() -> void:
	check(Apocalypses.KINDS.has("tsunami"), "le tsunami est une apocalypse en jeu")
	check(Apocalypses.kind_with_article("tsunami") == "un tsunami", "« un tsunami »")
	check(Apocalypses.alert_text("tsunami", "à l'est").begins_with("La mer se retire à l'est"), "ses signes : la mer se retire")
	check(ap.possible_kinds().has("tsunami"), "il peut être tiré au sort : la carte a une mer")

func _check_coast() -> void:
	check(not game.is_water_tile(coast) and game.is_water_tile(coast - inland),
		"la côte face au village : une tuile de terre, la mer juste derrière")
	var ts: Tsunami = _tsunami(3)
	check(is_equal_approx(ts.reach, Echelle.tiles(6.0 + 7.5 * 3)) and is_equal_approx(ts.span, Echelle.tiles(30.0 + 12.0 * 3)),
		"force 3 : l'eau entre de 28,5 m, sur 66 m de côte de chaque côté")
	var dry: bool = not ts.bared.is_empty()
	for k: Vector2i in ts.bared:
		if not game.is_water_tile(k):
			dry = false
	check(dry, "aux signes, la mer se retire : %d tuiles de mer découvertes" % ts.bared.size())
	_end(ts)

func _check_wave() -> void:
	var small: Tsunami = _tsunami(1)
	_run_wave(small)
	var big: Tsunami = _tsunami(5)
	_run_wave(big)
	check(small.phase == Tsunami.Phase.STAY and big.phase == Tsunami.Phase.STAY, "la vague s'arrête, l'eau reste")
	var land: bool = true
	for k: Vector2i in big.flooded:
		if game.is_water_tile(k):
			land = false
	check(land, "la vague n'inonde que la terre")
	var a0: int = big.along(coast)
	var d_small: int = _depth_at(small, a0)
	var d_big: int = _depth_at(big, a0)
	check(d_big > d_small and d_small >= 1, "plus loin selon la force : %d tuiles à la force 1, %d à la force 5" % [d_small, d_big])
	check(float(d_big) <= big.reach + 0.01, "jamais au-delà de sa portée")
	var side_a: int = a0 + roundi(big.span * 0.8)
	var d_side: int = _depth_at(big, side_a)
	check(d_side < d_big, "moins loin vers les bouts de la côte (%d tuiles contre %d)" % [d_side, d_big])
	check(big.flooded.size() > small.flooded.size() * 3, "bien plus de terre inondée à la force 5 (%d contre %d tuiles)" % [
		big.flooded.size(), small.flooded.size()])
	check(game._cataclysm_lasting().get("texte", "").contains("tsunami"), "le panneau attend que l'eau se retire")
	_end(small)
	_end(big)

func _free_near(t: Vector2i) -> Vector2i:
	clear_resources_at(game._tile_to_screen(t.x, t.y))
	return t

func _check_people() -> void:
	park_others([])
	var spot: Vector2i = _free_near(coast + inland)
	var v: Human = game._spawn_villager_at(spot.x, spot.y)
	var s: Human = game._spawn_villager_at(spot.x, spot.y)
	await frames(2)
	s._enter_shelter()
	var hv: float = v.health.hp
	var hs: float = s.health.hp
	var before: int = game.plan.edge_distance(IsoUtils.round_tile(IsoUtils.screen_to_tile(v.position)), game.plan.sea_side)
	var ts: Tsunami = _tsunami(3)
	_run_wave(ts)
	await wait_until(func() -> bool: return not v.is_flying(), 3.0)
	var after: int = game.plan.edge_distance(IsoUtils.round_tile(IsoUtils.screen_to_tile(v.position)), game.plan.sea_side)
	check(hv - v.health.hp >= 8.0 * 3 * 0.5 and int(ts.tally["emportes"]) >= 1,
		"attrapé par la vague : blessé (%.0f PV), le bilan le compte" % (hv - v.health.hp))
	check(after > before and not game.is_water_at(v.position), "emporté vers l'intérieur des terres (%d → %d tuiles du bord)" % [before, after])
	check(s.health.hp == hs, "à l'abri, personne ne risque rien")
	s._leave_shelter()
	_end(ts)
	for u: Human in [v, s]:
		u.health.kill(null)

func _check_buildings() -> void:
	var wood: Building = game.restore_building("maison", free_site("maison", coast + inland * 2), "bois", true)
	var stone: Building = game.restore_building("maison", free_site("maison", coast + inland * 2), "pierre", true)
	var dw: float = game.tsunami_damage(wood, 3, 1.0) / wood.health.max_hp
	var ds: float = game.tsunami_damage(stone, 3, 1.0) / stone.health.max_hp
	check(is_equal_approx(dw, 0.45) and is_equal_approx(ds, 0.225),
		"force 3, au rivage : le bois perd 45 %% de ses PV, la pierre deux fois moins (%.2f, %.2f)" % [dw, ds])
	var ts: Tsunami = _tsunami(3)
	_run_wave(ts)
	var hit: int = 0
	for b: Building in [wood, stone]:
		if b.health.ratio() < 1.0 or b.is_ruined():
			hit += 1
	check(hit == 2 and int(ts.tally["batiments"]) >= 2, "les maisons près du rivage sont touchées")
	check(stone.is_ruined() or wood.is_ruined() or stone.health.ratio() > wood.health.ratio(), "la pierre résiste mieux que le bois")
	_end(ts)
	for b: Building in [wood, stone]:
		if is_instance_valid(b):
			b.health.take_damage(100000.0)

## Une digue sur toute la côte frappée, à `gap` tuiles du rivage.
func _dike_line(ts: Tsunami, gap: int) -> Array[Dike]:
	var out: Array[Dike] = []
	var a0: int = ts.along(coast)
	for a in range(a0 - ceili(ts.span) - 2, a0 + ceili(ts.span) + 3):
		var t: Vector2i = game.coast_tile_for(game._tile_to_screen(a, coast.y) if game.plan.sea_side % 2 == 1 \
			else game._tile_to_screen(coast.x, a)) + inland * gap
		if game.is_water_tile(t) or game.dike_at(t) != null:
			continue
		clear_resources_at(game._tile_to_screen(t.x, t.y))
		var d := game.restore_building("digue", t, "pierre", true) as Dike
		if d != null:
			out.append(d)
	return out

func _check_dikes() -> void:
	check(BuildingCatalog.cost("digue", "pierre") == {"pierre": 30} and BuildingCatalog.max_hp("digue", "pierre") == 200.0,
		"la digue : 30 pierre, 200 PV (décision du 13/12)")
	var free: Tsunami = _tsunami(4)
	_run_wave(free)
	var open_tiles: int = free.flooded.size()
	_end(free)
	var probe: Tsunami = _tsunami(2)
	var line: Array[Dike] = _dike_line(probe, 2)
	check(line.size() > 20 and line[1].links != 0, "une ligne de digues : chacune se dessine vers ses voisines (%d digues)" % line.size())
	check(not line[0].is_walkable() and game.path_grid.is_blocked_at(line[0].position), "on ne franchit pas une digue debout")
	_run_wave(probe)
	var beyond: int = 0
	for k: Vector2i in probe.flooded:
		if int(probe.flooded[k]) > 3:
			beyond += 1
	check(int(probe.tally["digues_tenues"]) > 10 and beyond < probe.flooded.size() / 5,
		"force 2 : les digues tiennent, l'eau s'arrête devant (%d tuiles au-delà sur %d)" % [beyond, probe.flooded.size()])
	var standing: bool = true
	for d: Dike in line:
		if d.is_ruined():
			standing = false
	check(standing, "elles sont abîmées, mais debout")
	_end(probe)
	var strong: Tsunami = _tsunami(4)
	_run_wave(strong)
	check(int(strong.tally["digues_cedees"]) > 0, "force 4 : les digues cèdent (%d brèches)" % int(strong.tally["digues_cedees"]))
	check(line.all(func(d: Dike) -> bool: return game.path_grid.is_wall_at(d.position) != d.is_ruined()),
		"une brèche laisse passer, une digue debout non")
	check(strong.flooded.size() < open_tiles, "l'eau passe les brèches, affaiblie (%d tuiles contre %d sans digue)" % [
		strong.flooded.size(), open_tiles])
	_end(strong)
	for d: Dike in line:
		if is_instance_valid(d):
			game._unregister_building(d)
			d.queue_free()

func _check_ebb() -> void:
	var ts: Tsunami = _tsunami(3)
	var finished: Array[bool] = [false]
	ts.finished.connect(func(_t: Tsunami) -> void: finished[0] = true)
	_run_wave(ts)
	var wet: Vector2i = ts.rings[1][0]
	ts.advance(Tsunami.num("reste", 6.0) + 0.01)
	check(ts.phase == Tsunami.Phase.EBB, "l'eau reste un moment, puis se retire")
	check(is_equal_approx(Trails.speed_at(game._tile_to_screen(wet.x, wet.y)), Tsunami.num("detrempe_vitesse", 0.6)) or Trails.speed_at(game._tile_to_screen(wet.x, wet.y)) < 0.7,
		"le sol détrempé ralentit la marche (×%.2f)" % Trails.speed_at(game._tile_to_screen(wet.x, wet.y)))
	check(int(ts.tally["bois"]) > 0 and int(ts.tally["poissons"]) > 0, "la mer laisse du bois flotté et des poissons (%d bois, %d nourriture)" % [
		int(ts.tally["bois"]), int(ts.tally["poissons"])])
	var fish: ResourceNode = null
	for n: ResourceNode in game._resource_nodes:
		if is_instance_valid(n) and n.debris and n.resource_type == ResourceNode.Type.FOOD and not n.shells:
			fish = n
	check(fish != null and fish._sprite.texture != null, "un tas de poissons échoués, dessiné, sur la plage")
	ts.advance(Tsunami.num("retrait", 6.0) + 0.01)
	check(finished[0] and ts.phase == Tsunami.Phase.MUD, "l'eau s'est retirée : le bilan")
	check(game._cataclysm_lasting().is_empty(), "le panneau ne l'attend plus")
	ts.advance(Tsunami.num("detrempe", 90.0) + 0.01)
	await frames(2)
	check(Trails.speed_at(game._tile_to_screen(wet.x, wet.y)) >= 1.0, "la boue a séché : on marche comme avant")

func _check_signs_and_struck() -> void:
	var e: Apocalypses.Event = ap.make_event("tsunami", ap.elapsed, 3)
	e.center = game._town_center.position
	game._on_apocalypse_signs(e)
	var ts: Tsunami = game._tsunami_of.get(e.get_instance_id(), null)
	check(ts != null and ts.phase == Tsunami.Phase.SIGNS and e.center == game._tile_to_screen(coast.x, coast.y),
		"aux signes, la mer se retire face au village")
	game._on_apocalypse_struck(e)
	check(ts.phase == Tsunami.Phase.WAVE, "puis la vague arrive")
	ts.set_process(false)
	_end(ts)

func _check_save() -> void:
	var ts: Tsunami = _tsunami(3)
	_run_wave(ts)
	var d: Dictionary = ts.to_dict()
	_end(ts)
	var back: Tsunami = game.restore_tsunami(d)
	back.set_process(false)
	check(back.flooded.size() == ts.flooded.size() and back.phase == Tsunami.Phase.STAY and back.magnitude == 3,
		"la sauvegarde garde le tsunami là où il en était")
	_end(back)
