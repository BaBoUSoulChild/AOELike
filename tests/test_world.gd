extends "res://tests/base_test.gd"

## Le monde ouvert du mode Histoire (décision 113, #270) : Ewen voyage de sa
## ville à Port-Héron et retour ; chaque lieu est retrouvé comme il l'a laissé,
## ce qu'il a appris le suit, et la partie reprend là où il est.

func wants_mode() -> String:
	return "histoire"

func wants_landscape() -> bool:
	return true

func wants_berries() -> bool:
	return true

func wants_tree_sizes() -> bool:
	return true

func wants_autosave() -> bool:
	return true

func test_seed() -> int:
	return 0  # celle du lieu

func test_map_size() -> Vector2i:
	return Vector2i(192, 192)

var guide: StoryGuide:
	get: return game.tutorial as StoryGuide

func run() -> void:
	check(StoryWorld.here == "ville" and game.enemy_camp != null and guide.active, "l'histoire commence dans la ville d'Ewen")
	check(not game.can_travel() and not game.world_button.visible, "pas de voyage pendant une quête")
	await _check_free()
	await _check_map()
	await _check_first_trip()
	await _check_way_back()
	await _check_resume()
	await _check_rules()
	SaveGame.delete()

## Le chapitre fini : « À suivre… », puis la ville est libre.
func _check_free() -> void:
	guide.index = guide.steps.size() - 1
	guide.next()
	await frames(2)
	check(game.game_over and game.get_end_screen().continue_button.visible, "« À suivre… » propose de continuer librement")
	game.get_end_screen().continue_button.pressed.emit()
	await frames(3)
	check(not game.game_over and not get_tree().paused and not game.get_end_screen().visible, "la partie continue derrière")
	check(guide.saved_index() == guide.steps.size(), "et la quête suivante est attendue (%d)" % guide.saved_index())
	check(game.can_travel() and game.world_button.visible, "le bouton « Carte du monde » s'affiche")
	await shot("bouton", guide.hero().position, 1.0)

func _check_map() -> void:
	var map: WorldMap = game.world_map
	game.world_button.pressed.emit()
	await frames(3)
	check(map.visible and get_tree().paused, "la carte s'ouvre, le jeu est en pause")
	check(map.chosen == "port_heron" and map.travel_button.visible, "Port-Héron est proposé")
	for i in 9:
		map.take("artisan", 1)
	map.take("soldat", 1)
	check(int(map.party.get("artisan", 0)) == 2, "pas plus d'artisans qu'il n'y en a (%d)" % int(map.party.get("artisan", 0)))
	for i in 9:
		map.take("chevalier", 1)
	check(map.party_size() == StoryWorld.party_max(), "sept compagnons au plus (%d)" % map.party_size())
	for i in 9:
		map.take("chevalier", -1)
	check(map.party_size() == 3, "on peut en retirer")
	await _picture("carte")
	map.choose("ville")
	check(not map.travel_button.visible, "on ne voyage pas là où l'on est")
	map.close()
	await frames(2)
	check(not get_tree().paused and not map.visible, "refermée, le jeu repart")

func _picture(what: String) -> void:
	if shots_dir != "":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/test_world_%s.png" % [shots_dir, what])

## Part vers ce lieu avec ceux-là, comme par la carte, et attend l'arrivée.
func _travel(to: String, wanted: Dictionary) -> void:
	var gone: Array = [false]
	game.leave_scene = func() -> void: gone[0] = true
	var map: WorldMap = game.world_map
	game.open_world_map()
	map.choose(to)
	for class_id: String in wanted:
		for i in int(wanted[class_id]):
			map.take(class_id, 1)
	map.travel_button.pressed.emit()
	await wait_until(func() -> bool: return map._sail > 0.5, 5.0)
	if to == "port_heron":
		await _picture("traversee")
	check(await wait_until(func() -> bool: return gone[0], 6.0), "le navire va jusqu'à %s" % StoryWorld.name_of(to))
	await _reopen()

func _reopen() -> void:
	game.queue_free()
	await frames(3)
	await start_game()
	await frames(5)

func _names() -> Array:
	var out: Array = game._villagers.map(func(h: Human) -> String: return h.first_name)
	out.sort()
	return out

var _town: Dictionary = {}
var _left: int = 0

func _check_first_trip() -> void:
	# la ville garde ses traces : une réserve, une maison abîmée
	game._wood = 777
	var house: Building = game._buildings.filter(func(b: Building) -> bool: return b.type_id == "maison")[3]
	house.health.hp = house.health.max_hp * 0.4
	guide.hero().wear(true, false)
	_left = game._villagers.size()
	_town = {"maison": house.tiles[0], "batiments": game._buildings.size(), "arbres": game._resource_nodes.size(), "date": game.clock.elapsed}
	await _travel("port_heron", {"artisan": 2, "soldat": 1})
	check(StoryWorld.here == "port_heron" and game.MAP_W == 128 and game.enemy_camp == null, "Port-Héron : sa propre carte, sans ville ennemie")
	check(game._buildings.filter(func(b: Building) -> bool: return b.type_id == "maison").size() == 11, "onze maisons")
	check(game._resource_nodes.all(func(r: ResourceNode) -> bool: return r.resource_type != ResourceNode.Type.STONE), "pas une pierre")
	check(game._mud != null, "de la vase au bord de l'eau")
	check(get_tree().get_nodes_in_group(Extra.GROUP).size() == 4, "quatre guetteurs")
	var heroes: Array = game._villagers.filter(func(h: Human) -> bool: return h is Hero)
	check(heroes.size() == 1 and (heroes[0] as Hero).sky_weapon, "Ewen est là, son épée au côté")
	check(game._villagers.filter(func(h: Human) -> bool: return h.class_id == "soldat" and not h is Hero).size() == 1 \
		and game._villagers.filter(func(h: Human) -> bool: return h.class_id == "artisan").size() == 3, "avec un soldat et deux artisans, plus celui du village")
	check(guide.puppy() != null and guide.puppy().position.distance_to(guide.hero().position) < 200.0, "et Bao")
	check(game._villagers.all(func(h: Human) -> bool: return not game.is_water_at(h.outside_position()) or h.is_aboard()), "personne n'a débarqué dans l'eau")
	check(game._wood != 777, "le bois de la ville est resté en ville (%d)" % game._wood)
	check(absf(game.clock.elapsed - float(_town["date"])) < 60.0, "le calendrier continue")
	check(SaveGame.exists() and str(SaveGame.read().get("lieu", "")) == "port_heron", "la partie est enregistrée ici")
	check(SaveGame.summary(SaveGame.read()).contains("Port-Héron"), "l'écran titre le dit : « %s »" % SaveGame.summary(SaveGame.read()))
	check(guide.saved_index() == guide.steps.size() and game.can_travel(), "l'histoire n'a pas bougé, et l'on peut repartir")
	await shot("port_heron", game._town_center.position + Vector2(0.0, 260.0), 0.45)
	await shot("arrivee", guide.hero().position, 0.9)

func _check_way_back() -> void:
	game._wood = 111
	await _travel("ville", {"artisan": 1, "soldat": 1})
	check(StoryWorld.here == "ville" and game.MAP_W == 192 and game.enemy_camp != null, "retour dans la ville d'Ewen")
	check(game._wood == 777, "ses réserves n'ont pas bougé")
	check(game._villagers.size() == _left - 1, "tout le monde est là, sauf l'artisan resté à Port-Héron (%d sur %d)" % [game._villagers.size(), _left])
	var houses: Array = game._buildings.filter(func(b: Building) -> bool: return b.tiles.has(_town["maison"]))
	check(houses.size() == 1 and absf((houses[0] as Building).health.ratio() - 0.4) < 0.02, "la maison abîmée l'est toujours")
	check(game._buildings.size() == int(_town["batiments"]) , "autant de bâtiments (%d)" % game._buildings.size())
	check(game._villagers.filter(func(h: Human) -> bool: return h is Hero).size() == 1, "un seul Ewen")
	check(int(SaveGame.read_place("port_heron")["reserves"]["bois"]) == 111, "Port-Héron attend, avec ses réserves")
	check(SaveGame.read_place("port_heron")["humains"].all(func(e: Dictionary) -> bool: return not e.has("heros")), "et sans Ewen")

func _check_resume() -> void:
	# « Continuer » : la partie reprend là où est Ewen, et sait où est le reste
	game.save_now()
	var names: Array = _names()
	SaveGame.pending = SaveGame.read()
	await _reopen()
	check(StoryWorld.here == "ville" and _names() == names, "« Continuer » rouvre le bon lieu, avec les mêmes habitants")
	check(guide.saved_index() == guide.steps.size() and not guide.active, "la suite de l'histoire est toujours attendue")
	# une partie d'avant le monde ouvert, reprise puis enregistrée après « À suivre… »
	var old: Dictionary = SaveGame.capture(game)
	old.erase("lieu")
	old["histoire"] = -1
	old["deja_dit"].append("histoire_kevin")
	SaveGame.pending = old
	await _reopen()
	check(guide.active and guide.current() == "digue", "une partie finie avant cette version reprend à la quête suivante")
	check(await wait_until(func() -> bool: return guide.in_scene(), 3.0), "et sa scène s'ouvre")
	guide.active = false

func _check_rules() -> void:
	game.sound_alarm()
	check(not game.can_travel(), "pas de départ pendant une alerte")
	game.end_alarm()
	SaveGame.delete()
	check(SaveGame.read_place("port_heron").is_empty() and SaveGame.read_place("ville").is_empty(),
		"une nouvelle partie efface aussi les autres lieux")
