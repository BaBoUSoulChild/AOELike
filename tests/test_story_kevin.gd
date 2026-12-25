extends "res://tests/base_test.gd"

## Le mode Histoire, chapitre 2 (demande du PO du 23/12) : le retour de
## l'armée, l'arrivée de Kevin et de ses quarante lances, le refus d'Ewen. Les
## scènes de dialogue, leurs gestes, Bao qui grogne puis se cache, l'alarme qui
## laisse Ewen dehors, la sauvegarde et l'écran « À suivre… ».

const RUINS: String = "retour"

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
var hero: Hero
var bao: Puppy

func run() -> void:
	guide = game.tutorial as StoryGuide
	hero = guide.hero()
	await frames(3)
	bao = guide.puppy()
	_check_lines()
	_stand_in_ruins()
	await _check_ruins()
	await _check_square()
	await _check_landing()
	await _check_meeting()
	await _check_offer()
	await _check_end()

## Chaque réplique tient dans la boîte, et celui qui parle a un nom et un visage.
func _check_lines() -> void:
	var long: Array = []
	var nobody: Array = []
	var words: int = 0
	for quest: String in ["retour", "kevin", "digue", "debarquement"]:
		for key: String in guide.texts().get_section_keys(quest):
			if not key.begins_with("scene_"):
				continue
			for line: Array in guide.texts().get_value(quest, key):
				if line[0] == StoryScene.STAGE:
					continue
				words += 1
				if str(line[1]).length() > 60:
					long.append(line[1])
				if not guide.texts().has_section_key("voix", line[0]) or not ResourceLoader.exists(Art.path("ui", StoryScene.PORTRAIT % line[0])):
					nobody.append(line[0])
	check(words >= 40 and long.is_empty(), "%d répliques, aucune de plus de 60 lettres %s" % [words, long])
	check(nobody.is_empty(), "chacun a son nom et son portrait %s" % [nobody])

## L'assaut est gagné : l'armée est dans les ruines, la forge est bâtie.
func _stand_in_ruins() -> void:
	var at: Array = guide.texts().get_value("forge", "chantier")
	var tile := Vector2i(int(at[0]), int(at[1]))
	game.clear_area(tile, Vector2i.ONE * BuildingCatalog.footprint_tiles("forge"))
	game.restore_building("forge", tile, "bois", true)
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		if (node as Unit).faction == Unit.Faction.ENEMY:
			node.queue_free()
	for b: Building in game.enemy_camp.producers:
		b.health.take_damage(99999.0)
	_move_army(game.enemy_camp.producers[0].position + Vector2(-120.0, 360.0))
	guide.index = guide.steps.find(RUINS)
	guide._enter_step()

func _move_army(to: Vector2) -> void:
	var i: int = 0
	for h: Human in game._villagers:
		if h.class_id in Forge.WEARERS and not h.is_aboard():
			h.stop()
			@warning_ignore("integer_division")
			h.position = to if h is Hero else to + Vector2(-60.0 - (i % 8) * 46.0, (i / 8) * 34.0 - 40.0)
			i += 0 if h is Hero else 1
	bao._reappear()

## Des taps jusqu'à cette réplique ou ce geste ; faux si la scène s'arrête avant.
func _play_to(what: String) -> bool:
	var scene: StoryScene = guide.scene
	what = Encyclopedia.french_spacing(what)
	return await wait_until(func() -> bool:
		if not scene.playing:
			return true
		if scene.current_text().contains(what) or scene._gesture == what:
			return true
		if scene._gesture == "":
			scene.tap()
		return false, 40.0) and scene.playing

func _check_ruins() -> void:
	var scene: StoryScene = guide.scene
	check(await wait_until(func() -> bool: return scene.playing, 4.0) and scene.current_name() == "Le narrateur",
		"« Le retour des vainqueurs » : le narrateur ouvre la scène")
	check(guide.modulate.a == 0.0 and game._narrator_box.modulate.a == 0.0, "le reste de l'interface s'efface")
	check(bao.has_stick(), "Bao porte un bâton trop grand pour lui")
	# la carte ne répond plus : un clic sur elle fait avancer le texte
	var picked: int = game._selected_units.size()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(200.0, 200.0)
	await wait_until(func() -> bool: return false, 0.3)
	get_viewport().push_input(click)
	await frames(2)
	check(game._selected_units.size() == picked and scene._text.visible_characters >= scene._text.text.length() - 1,
		"un clic montre toute la réplique, sans toucher à la carte")
	check(await _play_to("grogne_mur"), "Ewen demande à Bao de lâcher son bâton")
	await frames(2)
	check(not bao.has_stick() and bao.mood() == &"growl" and Extra.find(get_tree(), "guide") != null,
		"Bao le lâche, et grogne vers une silhouette derrière le mur")
	check(await wait_until(func() -> bool: return bao.clip() == &"growl", 2.0), "le poil hérissé")
	await shot("ruines", bao.position, 1.1)
	check(await _play_to("Il grogne contre un mur") and scene.current_name() == "Nolwenn", "Nolwenn s'en mêle")
	var her: Human = guide._cast("nolwenn")
	check(her != null and her.class_id == "soldat" and her.first_name == "Nolwenn" and her.is_female(), "une soldate de l'armée")
	# sans toucher à rien, la réplique suivante vient seule
	var at: int = scene.at
	check(await wait_until(func() -> bool: return scene.at > at, 8.0), "la suite vient aussi toute seule")
	check(await wait_until(func() -> bool:
		scene.tap()
		return not scene.playing, 20.0) and guide.modulate.a == 1.0, "la scène finie, l'interface revient")
	check(await wait_until(func() -> bool: return Extra.find(get_tree(), "guide") == null, 8.0), "la silhouette est partie")

func _check_square() -> void:
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() == guide.army_button, 20.0) \
		and guide.army_button.visible, "la flèche montre « Prendre l'armée »")
	# (la marche du retour prend une demi-minute : l'armée est rapprochée)
	_move_army(IsoUtils.tile_to_screen(112.0, 112.0))
	guide.army_button.pressed.emit()
	await frames(3)
	check(guide.target() == guide._flag and game._selected_units.size() >= 30, "puis la bannière de la place")
	game._handle_tap(guide._flag.position)
	await frames(3)
	check(hero._moving and hero._target == guide._flag.position, "Ewen va à son pied, l'armée se range autour")
	var scene: StoryScene = guide.scene
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return scene.playing, 40.0), "arrivé, la ville l'accueille")
	Engine.time_scale = 1.0
	check(scene.current_name() == "Nolwenn" and await _play_to("Alors, mon épée"), "Nolwenn : « Tu es d'ici, maintenant »")
	check(scene.current_name() == "Tanguy" and guide._cast("tanguy").class_id == "artisan", "Tanguy, l'artisan, prend la suite")
	check(await _play_to("La lune"), "la ville plaisante avec Ewen")
	check(await wait_until(func() -> bool: return _crowd() == 0, 12.0), "l'armée regagne son camp : on voit Ewen (%d autour)" % _crowd())
	await shot("place", hero.position, 1.15)
	check(await _play_to("corne") and guide.current() == RUINS, "un long coup de corne coupe la fête")
	check(await _play_to("voiles"), "la vue part vers la mer")
	await wait_until(func() -> bool: return false, 1.2)
	check(guide._herons.ships.size() == 6 and game.view_rect(0.0).has_point(guide._herons.fleet_place()), "six voiles grises")
	await shot("voiles", guide._herons.fleet_place(), 0.6)
	scene.skip()
	check(await wait_until(func() -> bool: return guide.current() == "kevin", 3.0), "« Passer la scène » mène à la quête suivante")

## Les soldats trop près d'Ewen, hors ceux qui lui parlent.
func _crowd() -> int:
	return game._villagers.filter(func(h: Human) -> bool:
		return h.class_id in Forge.WEARERS and h != hero and h != guide._cast("nolwenn") and not h.is_aboard() \
			and Boar.tile_distance(h.position, hero.position) < 2.5).size()

func _check_landing() -> void:
	var button: Button = game.get_alarm_button()
	check(button != null and await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() == button, 20.0),
		"la flèche montre « Alarme »")
	button.pressed.emit()
	await frames(3)
	check(game.alarm_on and not hero.alarmed and not guide._cast("nolwenn").alarmed \
		and guide._cast("soizic").alarmed, "les habitants à l'abri, sauf Ewen et les soldats")
	check(guide._has_hero(), "Ewen est sélectionné")
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and guide.target() == guide._flag, 12.0), "la flèche montre la bannière")
	# la partie enregistrée reprend au début de la quête, les navires aussi
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	check(int(d["histoire"]) == guide.steps.find("kevin"), "la sauvegarde garde la quête")
	check(JSON.stringify(d["humains"]).contains("Nolwenn") and not JSON.stringify(d).contains("corentin"),
		"Nolwenn est enregistrée, les figurants non")
	game._handle_tap(guide._flag.position)
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return guide._herons.has_landed(), 20.0) and guide._herons.column.size() == 43,
		"ils débarquent : quarante lances, Corentin, Kevin et leur guide (%d)" % guide._herons.column.size())
	check(await wait_until(func() -> bool: return guide.in_scene(), 40.0), "Ewen les attend : la scène commence")
	Engine.time_scale = 1.0

func _check_meeting() -> void:
	var herons: HeronLanding = guide._herons
	var units: int = get_tree().get_nodes_in_group(Unit.UNIT_GROUP).size()
	check(units == get_tree().get_nodes_in_group(Unit.UNIT_GROUP).filter(func(u: Node) -> bool: return not u is Extra).size(),
		"les Hérons sont des figurants : rien ne les vise")
	Engine.time_scale = 2.0
	check(await wait_until(func() -> bool: return herons.is_knocking(), 40.0), "Kevin s'arrête et frappe à un mur")
	await shot("mur", herons.kevin.position, 1.2)
	check(await wait_until(func() -> bool: return bao.mood() == &"growl", 20.0) and not bao.is_playing(), "il approche : Bao grogne, sans qu'on lui demande")
	check(await wait_until(func() -> bool: return herons.kevin_in_front(), 20.0), "il se place devant Ewen")
	Engine.time_scale = 1.0
	check(_crowd() == 0, "aucun soldat ne traverse la scène")
	check(Boar.tile_distance(herons.kevin.position, hero.position) < 3.0 and not hero._moving, "face à face")
	check(await _play_to("Bao ! Calme !"), "Ewen demande à Bao de se calmer")
	await shot("rencontre", (herons.kevin.position + hero.position) * 0.5, 1.2)
	check(await _play_to("Non. C'est Corentin.") and guide.scene.current_name() == "Kevin", "Kevin répond au premier degré")

func _check_offer() -> void:
	var herons: HeronLanding = guide._herons
	check(await _play_to("forge"), "Kevin part vers la forge")
	check(await wait_until(func() -> bool: return guide.scene._gesture == "", 15.0), "il y va, Ewen aussi")
	var forge: Forge = guide._the_forge()
	check(Boar.tile_distance(herons.kevin.position, forge.position) < 7.0 and Boar.tile_distance(hero.position, herons.kevin.position) < 3.5,
		"ils parlent devant elle (%.1f, %.1f)" % [Boar.tile_distance(herons.kevin.position, forge.position), Boar.tile_distance(hero.position, herons.kevin.position)])
	check(await wait_until(func() -> bool: return bao.position.distance_to(herons.kevin.position) <= Puppy.STALK + 2.0, 4.0) and bao.mood() == &"growl",
		"Bao l'a suivi, en grognant")
	await shot("forge", herons.kevin.position, 1.1)
	check(await _play_to("Ça fait trois"), "trois excuses dues")
	check(await _play_to("repart"), "Kevin repart")
	check(await wait_until(func() -> bool: return bao.mood() == &"cower", 14.0), "le guide passe : Bao se tait et se cache")
	var guide_man: Extra = herons.guide
	check(await wait_until(func() -> bool: return bao.clip() == &"cower", 3.0) \
		and bao.position.distance_to(guide_man.position) > hero.position.distance_to(guide_man.position), "derrière Ewen")
	await shot("cache", hero.position, 1.2)

func _check_end() -> void:
	guide.scene.skip()
	check(await wait_until(func() -> bool: return guide.current() == "digue", 5.0), "la scène passée, la quête suivante commence")
	check(not game.alarm_on, "l'alerte est levée")
	check(await wait_until(func() -> bool: return guide.in_scene(), 3.0) and guide._herons.leaving, "les Hérons rembarquent pendant qu'on parle de la digue")
	# le premier des deux monte à bord avant l'autre : celui qui n'existe plus
	# n'est plus nommé (le jeu en ligne le lisait encore et se figeait, 25/12)
	var herons: HeronLanding = guide._herons
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return is_instance_valid(herons.guide) != is_instance_valid(herons.kevin), 60.0), "l'un est à bord, l'autre marche encore")
	check(not "Freed" in str([herons.guide, herons.kevin, herons.corentin]), "celui qui est à bord est oublié %s" % str([herons.guide, herons.kevin]))
	check(await wait_until(func() -> bool: return not is_instance_valid(herons) or herons.gone(), 60.0), "tous rembarquent")
	Engine.time_scale = 1.0
	# reprise d'une partie arrivée au bout des quêtes écrites : la ville reste,
	# sans quête, et la suite reprendra à ce numéro
	guide.scene.skip()
	guide.resume(guide.steps.size())
	check(not guide.active and not guide.visible, "la partie reprise continue librement")
