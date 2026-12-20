extends "res://tests/base_test.gd"

## La sorcière de la forêt (#183) : on ne la produit plus ; elle s'installe
## seule au milieu d'une forêt, vient au village amadouer les habitants
## (moins les intelligents) et crier les apocalypses (vraies et fausses) ;
## chassée, ou sa hutte cassée, elle s'installe plus loin.

var ap: Apocalypses = null
var fw: ForestWitch = null

func wants_landscape() -> bool:
	return true

func test_map_size() -> Vector2i:
	return Vector2i(96, 96)

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	_check_sheets()
	ap = game.build_apocalypses("normale")
	fw = game.forest_witch
	check(fw != null and fw.state == ForestWitch.State.ABSENT and fw.absent_left > 0.0,
		"avec les apocalypses, la sorcière viendra (pas tout de suite)")
	check(game.seer_info().is_empty(), "pas encore là : aucune prévision")
	var first: Vector2 = await _check_settle()
	await _check_prophecy()
	await _check_charm()
	_check_false_alarm()
	await _check_chase(first)
	await _check_hut_broken()
	_check_save()
	_check_old_save()

func _toast_starts(prefix: String) -> bool:
	for t: Variant in game._toasts._toasts:
		if str(t.text).begins_with(prefix):
			return true
	return false

func _check_sheets() -> void:
	check(not BuildingCatalog.buildable().has("hutte_sorciere"), "la hutte n'est plus au menu « Construire »")
	check(BuildingCatalog.products("hutte_sorciere").is_empty(), "on n'y produit plus rien")
	check(UnitStats.production_cost("sorciere").is_empty(), "la sorcière ne se produit plus")
	var smart: float = float(UnitStats.class_sheet("sorciere").get("intelligence", 0))
	var others: bool = true
	for id: String in ["villageois", "artisan", "soldat", "chevalier"]:
		others = others and float(UnitStats.class_sheet(id).get("intelligence", 0)) < smart
	check(others, "son intelligence (%d) dépasse celle de tous les habitants" % smart)

func _trees_around(top: Vector2i) -> int:
	var n: int = 0
	for r: ResourceNode in game._resource_nodes:
		if is_instance_valid(r) and r.resource_type == ResourceNode.Type.WOOD and not r.is_depleted() \
				and Vector2(SaveGame.tile_of(r)).distance_to(Vector2(top)) <= 10.0:
			n += 1
	return n

func _check_settle() -> Vector2:
	fw.absent_left = 0.0
	fw.tick(0.1)
	await frames(2)
	check(fw.state == ForestWitch.State.HOME and fw.hut != null and fw.witch != null, "elle s'installe : sa hutte, et elle")
	check(fw.hut.faction == Unit.Faction.WILD and not fw.hut.is_own() and fw.hut.built, "une hutte sauvage, pas au village")
	check(fw.witch.faction == Unit.Faction.WILD and not game._villagers.has(fw.witch), "elle n'est pas du village")
	check(fw.distance >= 60.0, "à 60 m au moins de la Maison commune (%d m)" % roundi(fw.distance))
	check(_trees_around(fw.hut.tiles[0]) >= 12, "au milieu d'une forêt (%d arbres autour)" % _trees_around(fw.hut.tiles[0]))
	check(_toast_starts("Une sorcière s'est installée dans la forêt"), "un toast le dit")
	check(game.seer_info().is_empty(), "chez elle, elle n'annonce rien")
	return fw.hut.position

func _check_prophecy() -> void:
	ap.tick()
	var e: Apocalypses.Event = ap.next_real()
	ap.elapsed = e.at - 300.0
	fw.tick(0.1)
	check(fw.state == ForestWitch.State.VISIT, "une apocalypse approche : elle part la crier au village")
	check(_toast_starts("La sorcière sort de la forêt"), "un toast le dit")
	ap.tick()
	check(not e.forecast_told, "en chemin, rien n'est encore annoncé")
	fw.witch.position = game._town_center.position + Vector2(0.0, 60.0)
	fw.tick(0.1)
	check(fw.is_crying(), "arrivée au village, elle crie")
	ap.tick()
	check(e.forecast_told and e.seer == "La sorcière", "elle annonce l'apocalypse qui vient")
	check(_toast_starts("La sorcière crie à l'apocalypse : " + Apocalypses.kind_with_article(e.kind)), "un toast le dit")
	var info: Dictionary = game.seer_info()
	check(is_equal_approx(float(info.get("avance", 0.0)), 600.0) and is_equal_approx(float(info.get("fausses", 0.0)), 0.4),
		"une journée d'avance, 4 alertes sur 10 fausses")
	ap.events.clear()
	ap.next_at = INF  # plus de séisme pendant la suite du test
	await frames(1)

func _check_charm() -> void:
	var dull: Human = game._villagers[0]
	var smart: Human = game._villagers[1]
	dull.stats.values["intelligence"] = 4.0
	smart.stats.values["intelligence"] = 9.0
	dull.stats.brave = true
	smart.stats.brave = true
	fw.visit_left = 1000.0
	var power: float = fw.witch.stats.get_stat("intelligence")
	var t_dull: float = -1.0
	var t_smart: float = -1.0
	for s: int in 80:
		dull.position = fw.witch.position + Vector2(10.0, 0.0)
		smart.position = fw.witch.position + Vector2(-10.0, 0.0)
		dull.charm = minf(dull.charm, 1.0)
		fw.spread_charm(1.0)
		if t_dull < 0.0 and dull.is_charmed():
			t_dull = float(s + 1)
		if t_smart < 0.0 and smart.is_charmed():
			t_smart = float(s + 1)
	var want: float = 0.5 / (0.05 * (1.0 - 4.0 / power))
	check(t_dull > 0.0 and absf(t_dull - want) <= 2.0, "un villageois (intelligence 4) amadoué en %d s (attendu %d s)" % [t_dull, want])
	check(t_smart > t_dull, "un esprit plus vif résiste plus longtemps (%d s)" % t_smart)
	dull._update_mood_conditions(0.0)
	check(bool(dull.mood.conditions.get("amadoue", false)), "amadoué : son humeur s'en ressent")
	check(dull.mood.feelings().has("amadoue"), "et il le dit")
	check(not dull.is_brave(), "il perd son courage")
	var refused: int = 0
	dull.charm = 1.0
	for i: int in 400:
		if game.refuses(dull):
			refused += 1
	check(absf(float(refused) / 400.0 - 0.5) < 0.1, "il refuse un ordre pénible une fois sur deux (%d / 400)" % refused)
	check(narrated("sorciere_amadoue"), "le narrateur le raconte")
	# loin d'elle, il s'en libère peu à peu
	dull.position = game._town_center.position + Vector2(-400.0, 300.0)
	fw.witch.position = game._town_center.position + Vector2(400.0, -300.0)
	var before: float = dull.charm
	fw.spread_charm(60.0)
	check(dull.charm < before and is_equal_approx(dull.charm, before - 0.24), "loin d'elle, l'emprise retombe (%.2f)" % dull.charm)
	dull.charm = 0.0
	smart.charm = 0.0
	await frames(1)

func narrated(event: String) -> bool:
	return game._narrator._seen.has(event)

func _check_false_alarm() -> void:
	var v: Human = game._villagers[0]
	var e: Apocalypses.Event = ap.make_event("seisme", ap.elapsed + 10.0)
	e.real = false
	var before: float = v.mood.own_value()
	ap.false_alarm.emit(e)
	check(v.mood.has_feeling("fausse_alerte") and v.mood.own_value() < before, "une fausse alerte fâche le village")

func _check_chase(first: Vector2) -> void:
	fw.witch.position = game._town_center.position + Vector2(0.0, 80.0)
	var hunter: Human = game._villagers[2] if game._villagers.size() > 2 else game._villagers[0]
	hunter.charm = 0.0
	hunter.position = fw.witch.position + Vector2(30.0, 0.0)
	check(hunter.attack(fw.witch), "on peut l'attaquer")
	await wait_until(func() -> bool: return fw.state == ForestWitch.State.FLEE, 20.0)
	check(fw.state == ForestWitch.State.FLEE and not fw.witch.is_dead(), "au premier coup, elle s'enfuit, vivante")
	check(_toast_starts("La sorcière s'enfuit"), "un toast le dit")
	var old_hut: WitchHut = fw.hut
	var old_distance: float = fw.distance
	fw.tick(ForestWitch.FLEE_TIME + 0.1)
	await frames(2)
	check(fw.state == ForestWitch.State.ABSENT and fw.witch == null, "puis elle disparaît")
	check(old_hut.is_ruined(), "sa hutte abandonnée tombe en ruine")
	fw.absent_left = 0.0
	fw.tick(0.1)
	await frames(2)
	check(fw.state == ForestWitch.State.HOME and fw.settled_count == 2, "elle se réinstalle")
	check(fw.distance >= old_distance + 40.0, "au moins 40 m plus loin (%d m, puis %d m)" % [roundi(old_distance), roundi(fw.distance)])
	check(fw.hut.position != first, "dans une autre forêt")
	check(_toast_starts("La sorcière s'est réinstallée plus loin"), "un toast le dit")

func _check_hut_broken() -> void:
	fw.hut.take_damage(100000.0)
	await frames(2)
	check(fw.state == ForestWitch.State.FLEE, "sa hutte cassée, elle s'en va")
	check(narrated("sorciere_hutte_cassee"), "le narrateur le raconte")
	fw.tick(ForestWitch.FLEE_TIME + 0.1)
	fw.absent_left = 0.0
	fw.tick(0.1)
	await frames(2)
	check(fw.state == ForestWitch.State.HOME, "et revient plus loin, ou ailleurs si la carte est trop petite")

func _check_save() -> void:
	var d: Dictionary = SaveGame.capture(game)
	var w: Dictionary = d.get("sorciere", {})
	check(w.has("hutte") and w.has("p") and int(w.get("installee", 0)) == 3, "la sauvegarde garde sa hutte et elle")
	var saved_villager: Dictionary = SaveGame._human(game, game._villagers[0])
	game._villagers[0].charm = 0.7
	saved_villager = SaveGame._human(game, game._villagers[0])
	check(is_equal_approx(float(saved_villager.get("emprise", 0.0)), 0.7), "et l'emprise de chacun")
	game._villagers[0].charm = 0.0
	var fw2 := ForestWitch.new()
	var rng := RandomNumberGenerator.new()
	fw2.setup(game, rng)
	add_child(fw2)
	fw2.load_dict(w)
	check(fw2.state == ForestWitch.State.HOME and fw2.hut != null and fw2.hut.tiles[0] == fw.hut.tiles[0]
		and fw2.witch.first_name == fw.witch.first_name, "reprise : la même hutte, la même sorcière")
	fw2.set_process(false)

func _check_old_save() -> void:
	var v: Human = game.restore_human({"classe": "sorciere", "prenom": "Morgane", "fille": true})
	check(v.class_id == "villageois", "une sorcière du village d'une vieille partie redevient villageoise")
