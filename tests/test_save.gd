extends "res://tests/base_test.gd"

## La sauvegarde (#152) : une partie de Survie en cours (réserves, récolte,
## chantier, maison, file de production, Maison commune blessé, calendrier,
## vague de pillards en marche, meute entamée, gibier) s'enregistre, se
## recharge et se retrouve dans le même état. Une sauvegarde d'une ancienne
## version est ignorée ; l'écran titre propose « Continuer » et demande
## avant d'écraser ; la sauvegarde automatique ; rien pendant le tutoriel ni
## après la fin.

func wants_mode() -> String:
	return "survie"

func wants_wildlife() -> bool:
	return true

func wants_small_game() -> bool:
	return true

func wants_berries() -> bool:
	return true

func run() -> void:
	# le lanceur donne à chaque processus son propre fichier : la partie du
	# joueur (SaveGame.PATH) n'est jamais touchée
	check(SaveGame.path != SaveGame.PATH, "les tests écrivent ailleurs que la partie du joueur (%s)" % SaveGame.path)
	SaveGame.delete()
	await _check_roundtrip()
	await _check_title_screen()
	await _check_autosave_rules()
	SaveGame.delete()

func _setup_state() -> Dictionary:
	var tc: TownCenter = game._town_center
	var vs: Array = game._villagers
	game._wood = 321
	game._food = 123
	game._gold = 45
	game._stone = 67
	game.tally["recrues"] = 4
	# une récolte de bois en cours
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, tc.position)
	tree.collect(20)
	(vs[0] as Human).go_collect(tree, tc.get_deposit_position())
	# un chantier de maison à moitié, une maison terminée
	var site: Building = game.place_building("maison", free_site("maison", game.TC_TILE + Vector2i(5, 5)))
	site.add_work(vs[1], site.work_needed * 0.5, 0.5)
	(vs[1] as Human).go_build(site)
	var house: Building = game.place_building("maison", free_site("maison", game.TC_TILE + Vector2i(-6, 5)))
	house.add_work(null, house.work_needed, 0.8)
	house.health.hp = house.health.max_hp * 0.6
	house._update_damage_state()
	# un rocher d'or vidé (après les maisons : on bâtit sur un gisement vide)
	var gold: ResourceNode = nearest_resource(ResourceNode.Type.GOLD, tc.position)
	gold.collect(gold.quantity)
	# la Maison commune blessé, un villageois dans sa file
	tc.health.hp = tc.health.max_hp * 0.7
	tc.enqueue("villageois")
	# un humain âgé et fatigué
	var v2: Human = vs[2]
	v2.life.age = 3.5
	v2.life.fatigue = 42.0
	v2.health.hp = v2.health.max_hp * 0.5
	# le calendrier avance, la première vague arrive
	game.clock.advance(GameClock.DAY_SECONDS * 0.75)
	game.raids.skip_to_next()
	game.raids.skip_to_next()
	await frames(3)
	var foes: Array[Human] = game.foes()
	if not foes.is_empty():
		foes[0].health.hp = foes[0].health.max_hp * 0.5
	# une meute entamée
	if not game._packs.is_empty() and game._packs[0].alive().size() > 1:
		var boar: Boar = game._packs[0].alive()[0]
		game._packs[0].members.erase(boar)
		boar.queue_free()
	game._narrator.tell("arbre_abattu")
	await frames(5)
	return {"tree": IsoUtils.round_tile(IsoUtils.screen_to_tile(tree.position)), "tree_q": tree.quantity,
		"gold": IsoUtils.round_tile(IsoUtils.screen_to_tile(gold.position)),
		"foes": game.foes().size(), "pack0": game._packs[0].alive().size() if not game._packs.is_empty() else 0}

func _check_roundtrip() -> void:
	var info: Dictionary = await _setup_state()
	var before: Dictionary = SaveGame.capture(game)
	check(SaveGame.write_data(before) and SaveGame.status() == "ok", "la partie s'écrit dans le navigateur (%s)" % SaveGame.path)
	check(SaveGame.summary(SaveGame.read()).begins_with("Survie · Mois 1"), "et se résume : « %s »" % SaveGame.summary(SaveGame.read()))
	# une autre partie démarre et reprend celle-ci
	game.queue_free()
	await frames(2)
	SaveGame.pending = SaveGame.read()
	await start_game()
	await frames(5)
	var after: Dictionary = SaveGame.capture(game)
	# les humains repris se remettent en marche : en passe lente, chaque image
	# avance de beaucoup ; la place tolère le chemin fait depuis la reprise
	var walked: float = 60.0 + 150.0 * absf(float(after["horloge"]) - float(before["horloge"]))
	check(game.map_seed == int(before["graine"]) and game.mode == "survie" and game.difficulty == str(before["difficulte"]),
		"la même carte (graine %d), le même mode et la même difficulté" % game.map_seed)
	check(after["reserves"] == before["reserves"], "les mêmes réserves : %s" % str(after["reserves"]))
	check(int(after["bilan"]["recrues"]) == 4, "le même bilan")
	check(absf(float(after["horloge"]) - float(before["horloge"])) < 5.0 and after["date"] == before["date"],
		"le même calendrier : %s" % after["date"])
	# les humains
	var names_before: Array = before["humains"].map(func(h: Dictionary) -> String: return h["prenom"])
	var names_after: Array = after["humains"].map(func(h: Dictionary) -> String: return h["prenom"])
	names_before.sort()
	names_after.sort()
	check(names_before == names_after and names_after.size() == 3, "les mêmes humains : %s" % ", ".join(names_after))
	var old: Dictionary = {}
	for h: Dictionary in before["humains"]:
		old[h["prenom"]] = h
	var same: bool = true
	var why: String = ""
	for h: Dictionary in after["humains"]:
		var o: Dictionary = old.get(h["prenom"], {})
		var bad: Array[String] = []
		if o.is_empty():
			bad.append("absent")
		else:
			if absf(float(h["pv"]) - float(o["pv"])) > 0.5:
				bad.append("PV")
			if not _same_values(o["fiche"]["valeurs"], h["fiche"]["valeurs"]):
				bad.append("fiche")
			if absf(float(h["vie"]["age"]) - float(o["vie"]["age"])) > 0.01:
				bad.append("âge")
			if absf(float(h["vie"]["fatigue"]) - float(o["vie"]["fatigue"])) > 2.0:
				bad.append("fatigue")
			if SaveGame.to_v2(h["p"]).distance_to(SaveGame.to_v2(o["p"])) > walked:
				bad.append("place (%d px, %d permis)" % [int(SaveGame.to_v2(h["p"]).distance_to(SaveGame.to_v2(o["p"]))), int(walked)])
			if h["fille"] != o["fille"]:
				bad.append("fille")
		if not bad.is_empty():
			same = false
			why = "%s : %s" % [h["prenom"], ", ".join(bad)]
	check(same, "chacun garde sa fiche, ses PV, son âge, sa fatigue et sa place%s" % ("" if same else " (pas %s)" % why))
	var worker: Human = null
	for h: Human in game._villagers:
		if h._state in [Unit.State.GOING_TO_RES, Unit.State.COLLECTING, Unit.State.GOING_TO_DEPOT]:
			worker = h
	check(worker != null and IsoUtils.round_tile(IsoUtils.screen_to_tile(worker._target_resource.position)) == info["tree"],
		"le bûcheron reprend son arbre")
	var builder: bool = game._villagers.any(func(h: Human) -> bool: return h._state in [Unit.State.GOING_TO_BUILD, Unit.State.BUILDING])
	check(builder, "le bâtisseur reprend son chantier")
	# les ressources
	var tree: ResourceNode = null
	var gold: ResourceNode = null
	for child: Node in game._units_container.get_children():
		var n := child as ResourceNode
		if n != null and IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position)) == info["tree"]:
			tree = n
		if n != null and IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position)) == info["gold"]:
			gold = n
	check(tree != null and tree.quantity <= int(info["tree_q"]) and tree.quantity >= int(info["tree_q"]) - 20,
		"l'arbre entamé garde ce qu'il lui reste (%d bois)" % (tree.quantity if tree != null else -1))
	check(gold != null and gold.is_depleted() and not game._resource_nodes.has(gold), "le rocher vidé reste vide")
	check(after["ressources"].size() == before["ressources"].size(), "autant de ressources : %d" % after["ressources"].size())
	# les bâtiments
	check(after["batiments"].size() == 3, "trois bâtiments : la Maison commune, la maison, le chantier")
	var tc_after: Dictionary = after["batiments"].filter(func(b: Dictionary) -> bool: return b["tc"])[0]
	check(absf(float(tc_after["pv"]) - game._town_center.health.max_hp * 0.7) < 1.0 and tc_after["file"] == ["villageois"],
		"la Maison commune garde ses PV (%d) et sa file" % int(tc_after["pv"]))
	var site_ok: bool = false
	var house_ok: bool = false
	for b: Building in game._buildings:
		if b.type_id == "maison" and not b.built and absf(b.progress() - 0.5) < 0.05:
			site_ok = true
		if b.type_id == "maison" and b.built and absf(b.health.ratio() - 0.6) < 0.02:
			house_ok = true
	check(site_ok, "le chantier reprend à mi-travail")
	check(house_ok and game.pop_capacity() == 15, "la maison terminée, blessée, donne ses places (%d)" % game.pop_capacity())
	# les vagues
	check(game.raids.next == int(before["vagues"]["suivante"]) and absf(game.raids.elapsed - float(before["vagues"]["temps"])) < 5.0,
		"le calendrier des vagues reprend (vague %d à venir)" % (game.raids.next + 1))
	check(game.foes().size() == int(info["foes"]) and game.raids.foes_left() == int(info["foes"]),
		"les %d pillards en marche reviennent, comptés dans leur vague" % int(info["foes"]))
	if not game._packs.is_empty():
		check(game._packs[0].alive().size() == int(info["pack0"]), "la meute entamée garde %d sangliers" % int(info["pack0"]))
	check(after["gibier"].size() == before["gibier"].size(), "le gibier : %d bêtes" % after["gibier"].size())
	check(game._narrator._seen.has("arbre_abattu"), "le narrateur n'explique pas deux fois ce qu'il a déjà dit")
	await shot("reprise", game._town_center.position, 0.7)

func _check_title_screen() -> void:
	var menu: Control = (load("res://scenes/main/main.tscn") as PackedScene).instantiate()
	add_child(menu)
	await frames(2)
	check(menu.continue_button.visible and menu.save_info.text.contains("Survie"),
		"écran titre : « Continuer » et la partie en cours (« %s »)" % menu.save_info.text)
	check(menu.continue_button.get_index() < menu._play_button.get_index(), "« Continuer » passe avant « Jouer »")
	menu._on_play_pressed()
	await frames(1)
	check(menu.confirm_dialog.visible and SaveGame.exists(), "« Jouer » demande avant d'écraser la partie en cours")
	menu.confirm_dialog.hide()
	# une sauvegarde d'une ancienne version
	var data: Dictionary = SaveGame.read()
	var keep: Dictionary = data.duplicate(true)
	data["version"] = SaveGame.VERSION - 1
	SaveGame.write_data(data)
	menu.refresh_save()
	check(SaveGame.status() == "ancienne" and not menu.continue_button.visible and menu.save_info.visible
		and menu.save_info.text.contains("ancienne version"), "une sauvegarde d'une ancienne version est ignorée, avec un message")
	SaveGame.write_data(keep)
	menu.refresh_save()
	menu.queue_free()
	await frames(1)

func _check_autosave_rules() -> void:
	SaveGame.delete()
	game.autosave = true
	game._autosave_left = 0.01
	await frames(3)
	check(SaveGame.exists(), "la partie s'enregistre seule toutes les minutes")
	check(is_equal_approx(game.AUTOSAVE_SECONDS, 60.0), "toutes les 60 secondes")
	var real_mode: String = game.mode
	game.mode = "tutoriel"
	check(not SaveGame.save(game), "rien n'est enregistré pendant le tutoriel")
	game.mode = real_mode
	game.end_game(false, "essai")
	await frames(1)
	check(not SaveGame.exists() and not SaveGame.save(game), "la partie finie, la sauvegarde s'efface")
	get_tree().paused = false
	game.autosave = false

func _same_values(a: Dictionary, b: Dictionary) -> bool:
	if a.size() != b.size():
		return false
	for k: Variant in a:
		if not b.has(k) or absf(float(a[k]) - float(b[k])) > 0.001:
			return false
	return true
