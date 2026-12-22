extends "res://tests/base_test.gd"

## Le mode Histoire (demande du PO du 22/12) : la ville posée en dur sur sa
## carte, son armée, ses bateaux et ses récolteurs au travail, puis les
## missions jouées l'une après l'autre jusqu'à l'écran de fin.

func wants_mode() -> String:
	return "histoire"

func wants_landscape() -> bool:
	return true

func wants_berries() -> bool:
	return true

func wants_tree_sizes() -> bool:
	return true

func test_seed() -> int:
	return 0  # celle de resources/histoire.cfg

func test_map_size() -> Vector2i:
	return Vector2i(192, 192)

var guide: StoryGuide

func run() -> void:
	guide = game.tutorial as StoryGuide
	check(guide != null and guide.active and guide.visible, "le guide des missions démarre")
	if guide == null:
		return
	_check_town()
	await _shots()
	await _check_life()
	await _check_fishing()
	await _check_gold()
	await _check_save()
	await _check_meteor()
	await _check_metal()
	await _check_research()
	await _check_assault()

func _count(type_id: String) -> int:
	var n: int = 0
	for b: Building in game._buildings:
		if b.type_id == type_id and b.is_own() and b.built and not b.is_ruined():
			n += 1
	return n

func _done(step: String) -> bool:
	return guide.current() != step

func _tile(x: int, y: int) -> Vector2:
	return IsoUtils.tile_to_screen(x, y)

func _center(b: Building) -> Vector2:
	return b.position

func _shots() -> void:
	await wait_until(func() -> bool: return false, 3.0 if shots_dir != "" else 0.0)
	await shot("ville", _tile(112, 135), 0.42)
	await shot("maisons", _tile(112, 125), 0.8)
	await shot("armee", _tile(109, 110), 0.7)
	await shot("port", _tile(112, 162), 0.8)
	await shot("ville_ennemie", _center(game.enemy_camp.producers[0]), 0.8)

# --- La ville ------------------------------------------------------------------------
func _check_town() -> void:
	check(game.map_seed == StoryVillage.seed_value(), "la carte est toujours la même (graine %d)" % game.map_seed)
	var wanted: Dictionary = {}
	for e: Array in StoryVillage.value("batiments", []) + StoryVillage.value("ports", []):
		wanted[str(e[0])] = int(wanted.get(str(e[0]), 0)) + 1
	for id: String in wanted:
		check(_count(id) == int(wanted[id]), "%s : %d sur %d" % [id, _count(id), wanted[id]])
	var seen: Dictionary = {}
	var clash: int = 0
	for b: Building in game._buildings:
		for t: Vector2i in b.tiles:
			clash += 1 if seen.has(t) else 0
			seen[t] = true
	check(clash == 0, "aucun bâtiment n'en chevauche un autre")
	check(game._buildings.all(func(b: Building) -> bool: return b.type_id != "maison" or b.build_material == "pierre"),
		"les maisons sont en pierre")
	for id: String in ["soldat", "archer", "chevalier"]:
		check(game.units_of_class(id).size() >= 10, "au moins 10 %ss (%d)" % [id, game.units_of_class(id).size()])
	check(game.population_used() <= game.pop_capacity(), "tout le monde est logé (%d / %d)" % [game.population_used(), game.pop_capacity()])
	var kinds: Array = game.marine.boats.map(func(b: Boat) -> String: return b.class_id)
	check(kinds.count("barque") == 3 and kinds.has("transport") and kinds.has("guerre"), "trois barques, un transport, un navire de guerre")
	check(game.enemy_camp != null and game.enemy_camp.houses.size() == 4 and game.enemy_camp.compositions.is_empty(),
		"la ville ennemie a ses maisons et n'attaque pas")

func _check_life() -> void:
	var before: Dictionary = {"bois": game._wood, "pierre": game._stone, "or": game._gold, "nourriture": game._food}
	Engine.time_scale = 4.0
	var ok: bool = await wait_until(func() -> bool:
		return game._wood > before["bois"] and game._stone > before["pierre"] and game._gold > before["or"] \
			and game._food > before["nourriture"], 90.0)
	Engine.time_scale = 1.0
	check(ok, "la ville récolte d'elle-même bois, pierre, or et nourriture (%d, %d, %d, %d)" % [game._wood - before["bois"],
		game._stone - before["pierre"], game._gold - before["or"], game._food - before["nourriture"]])
	check(game.marine.boats.filter(func(b: Boat) -> bool: return b is FishingBoat and b.job != FishingBoat.Job.NONE).size() == 2,
		"deux barques pêchent, la troisième attend")

# --- Les missions ----------------------------------------------------------------------
func _check_fishing() -> void:
	check(guide._hold <= 0.0, "la flèche se montre après l'accueil")
	check(guide.current() == "peche" and guide.target() == guide._boat, "mission 1 : la flèche montre la barque")
	var picked: Array[Boat] = [guide._boat]
	game.marine.select(picked)
	var shoal: ResourceNode = guide.target() as ResourceNode
	check(shoal != null and shoal.fish, "la barque choisie, la flèche montre un banc")
	game.marine.order(shoal.position)
	check(await wait_until(func() -> bool: return _done("peche"), 40.0), "la barque jette son filet : mission accomplie")

func _check_gold() -> void:
	check(guide.current() == "or" and guide.target() is Human, "mission 2 : la flèche montre un villageois")
	var v: Human = guide.target()
	game._select_unit(v)
	var rock: ResourceNode = guide.target() as ResourceNode
	check(rock != null and rock.resource_type == ResourceNode.Type.GOLD, "puis un rocher d'or")
	game._do_right_action(rock.position)
	check(await wait_until(func() -> bool: return _done("or"), 3.0), "il part à la mine : mission accomplie")

## L'histoire enregistrée reprend à la même mission.
func _check_save() -> void:
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	check(int(d.get("histoire", -5)) == guide.index and (d["bateaux"] if d.has("bateaux") else d["marine"]["bateaux"]).size() == 5,
		"la sauvegarde garde la mission en cours et les bateaux")
	guide.resume(int(d["histoire"]))

	check(guide.active and guide.current() == "meteorite", "on reprend à la même mission")

func _check_meteor() -> void:
	var people: int = game._villagers.size()
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return _done("meteorite"), 60.0), "mission 3 : les météorites tombent sur la forêt")
	Engine.time_scale = 1.0
	check(game._villagers.size() == people, "personne n'est touché")
	check(cam.position.distance_to(guide._impact()) < 1000.0, "la vue est allée sur la forêt")
	await shot("crateres", guide._impact(), 0.7)
	check(guide._vein() != null, "elles laissent du métal céleste")

func _check_metal() -> void:
	var team: Array[Human] = game.idle_villagers().slice(0, 3)
	check(team.size() == 3, "des volontaires attendent encore")
	game._deselect_all()
	for v: Human in team:
		v.set_selected(true)
	var vein: ResourceNode = guide.target() as ResourceNode
	check(vein != null and vein.resource_type == ResourceNode.Type.METAL, "mission 4 : la flèche montre le métal")
	game._do_right_action(vein.position)
	Engine.time_scale = 4.0
	check(await wait_until(func() -> bool: return _done("metal"), 180.0), "les villageois le rapportent (%d)" % game._metal)
	Engine.time_scale = 1.0

func _check_research() -> void:
	game._deselect_all()
	var lib: Building = guide.target() as Building
	check(lib is Library, "mission 5 : la flèche montre la bibliothèque")
	game._select_building(lib)
	await frames(2)
	check(guide.target() == game._building_panel.get_research_button(), "puis « Recherches… »")
	game.open_research_panel()
	await frames(2)
	var b: Button = guide.target() as Button
	check(b == game.research_panel.get_button("forge_metal") and b.is_visible_in_tree() and not b.disabled, "puis la forge du métal céleste")
	b.pressed.emit()
	Engine.time_scale = 3.0
	var t0: float = game._clock
	check(await wait_until(func() -> bool: return _done("recherche"), 90.0), "elle est découverte en %d s" % roundi(game._clock - t0))
	Engine.time_scale = 1.0
	check(not game.research_panel.visible, "le panneau se ferme")

func _check_assault() -> void:
	check(guide.army_button.visible and guide.target() == guide.army_button, "mission 6 : « Prendre l'armée »")
	guide.army_button.pressed.emit()
	check(game._selected_units.size() >= 30, "toute l'armée est sélectionnée (%d)" % game._selected_units.size())
	var t0: float = game._clock
	Engine.time_scale = 4.0
	for i in 2:
		if game.enemy_camp.finished:
			break
		game.select_army()
		game.order_siege(guide._next_producer())
		if i == 0:
			await wait_until(func() -> bool: return guide._march_last != Vector2.INF and not game.is_gliding(), 20.0)
			check(guide._following and cam.position.distance_to(guide._vanguard()) < 900.0, "la vue accompagne l'armée")
		var left: int = game.enemy_camp.producers_left()
		await wait_until(func() -> bool: return game.enemy_camp.producers_left() < left, 400.0)
	Engine.time_scale = 1.0
	check(game.enemy_camp.finished, "l'armée abat la caserne et l'écurie en %d s, %d combattants debout" % [roundi(game._clock - t0),
		game._villagers.filter(func(h: Human) -> bool: return h.class_id in Forge.WEARERS).size()])
	await wait_until(func() -> bool: return game.game_over, 8.0)
	await get_tree().create_timer(1.0).timeout
	check(game.game_over and game.victory and game.get_end_screen().visible and game.get_end_screen().title_label.text == "Fin de l'histoire",
		"l'écran « Fin de l'histoire »")
	get_tree().paused = false
