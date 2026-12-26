extends "res://tests/base_test.gd"

## Le camp ennemi (#80), mode Conquête : le camp posé à l'autre bout de la
## carte (caserne, écurie, palissade avec ses portes, gardes à leur poste),
## ses bâtiments aux couleurs de l'ennemi et leur fiche, les attaques qui en
## sortent sans économie, un bâtiment détruit qui ne forme plus sa classe,
## la relève et la laisse des gardes, l'ordre d'attaquer un bâtiment ennemi,
## la sauvegarde, la place réservée sur la grande carte, et la victoire
## quand la caserne et l'écurie sont détruites.

func wants_mode() -> String:
	return "conquete"

## Une carte un peu plus grande que celle des autres tests : le camp y tient
## loin du village.
func test_map_size() -> Vector2i:
	return Vector2i(48, 48)

var camp: EnemyCamp
var barracks: Building
var stable: Building

func run() -> void:
	SaveGame.delete()
	game._narrator_box.close()
	camp = game.enemy_camp
	check(camp != null and game.has_goal(), "le mode Conquête pose un camp ennemi et donne un but")
	if camp == null:
		return
	barracks = camp.producers[0]
	stable = camp.producers[1]
	_check_layout()
	await _check_panel()
	await _check_attacks()
	await _check_guards()
	await _check_siege_order()
	await _check_save()
	_check_plan()
	_check_texts()
	await _check_victory()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _plain(text: String) -> String:
	return text.replace(Encyclopedia.NBSP, " ").replace("\u00a0", " ")

# --- Le camp sur la carte ----------------------------------------------------------
func _check_layout() -> void:
	var map := Vector2i(game.MAP_W, game.MAP_H)
	check(camp.top == EnemyCamp.site_for(game.TC_TILE, map), "le camp est posé vers le coin le plus éloigné (%s)" % str(camp.top))
	var d: float = Vector2(Vector2(camp.top) + Vector2(EnemyCamp.SIZE) / 2.0 - Vector2(game.TC_TILE)).length()
	check(d > 25.0, "loin de la Maison commune : %d tuiles" % roundi(d))
	var tc_tiles: Array[Vector2i] = game._town_center.tiles
	var overlap: bool = false
	for t: Vector2i in tc_tiles:
		overlap = overlap or camp.contains_tile(t)
	check(not overlap, "le camp ne touche pas le village")
	check(barracks.type_id == "caserne" and stable.type_id == "ecurie", "une caserne et une écurie")
	check(barracks.faction == Unit.Faction.ENEMY and stable.faction == Unit.Faction.ENEMY and not barracks.is_own(),
		"elles sont au camp ennemi")
	check(barracks.built and not barracks.is_ruined() and barracks.health.hp == BuildingCatalog.max_hp("caserne"),
		"terminées, avec tous leurs PV (%d)" % roundi(barracks.health.hp))
	check(barracks.display_name() == "Caserne ennemie" and stable.display_name() == "Écurie ennemie"
		and barracks.the_name() == "la caserne ennemie", "« Caserne ennemie », « Écurie ennemie »")
	check(barracks.get_texture() == Barracks.TEX_ENEMY[0] and stable.get_texture() == Stable.TEX_ENEMY[0],
		"dessinées aux couleurs des pillards")
	check(not barracks.wears and not stable.wears, "sans usure : le camp n'a pas d'économie")
	# la palissade et ses portes
	var ring: Array[Vector2i] = EnemyCamp.ring_tiles(camp.sides)
	var perimeter: int = 2 * (EnemyCamp.SIZE.x + EnemyCamp.SIZE.y) - 4
	check(camp.palisade.size() == ring.size() and ring.size() == perimeter - 6,
		"une palissade de %d pieux, deux portes de trois tuiles" % camp.palisade.size())
	var all_enemy: bool = true
	for p: Building in camp.palisade:
		all_enemy = all_enemy and p is Palisade and p.faction == Unit.Faction.ENEMY and not p.is_walkable()
	check(all_enemy, "chaque pieu est au camp ennemi et bouche le passage")
	var gates: int = 0
	for x in EnemyCamp.SIZE.x:
		for y in EnemyCamp.SIZE.y:
			var edge: bool = x == 0 or y == 0 or x == EnemyCamp.SIZE.x - 1 or y == EnemyCamp.SIZE.y - 1
			if edge and not ring.has(Vector2i(x, y)) and not game._occupied_tiles.has(camp.top + Vector2i(x, y)):
				gates += 1
	check(gates == 6, "les portes sont libres (%d tuiles)" % gates)
	var corner: Palisade = null
	for p: Building in camp.palisade:
		if p.tiles[0] == camp.top:
			corner = p as Palisade
	check(corner != null and corner.links == 1 | 4, "un pieu se dessine vers ses voisins (coin : %d)" % (corner.links if corner else -1))
	var toward: Array[Vector2i] = EnemyCamp.gate_sides(camp.top, game.TC_TILE)
	check(camp.sides == toward and toward.size() == 2, "les portes regardent le village : %s" % str(camp.sides))
	# on y entre par une porte
	var inside: Vector2 = game._tile_to_screen(camp.top.x + 8, camp.top.y + 10)
	var path: PackedVector2Array = game.path_grid.find_path(game._town_center.position + Vector2(0, 200), inside)
	check(not path.is_empty(), "un chemin mène du village au cœur du camp (%d points)" % path.size())
	# les gardes
	check(camp.guards.size() == int(EnemyCamp.value("facile", "gardes", 3)) and camp.guards.size() == 3,
		"%d gardes en Facile" % camp.guards.size())
	var posted: bool = true
	for g: Human in camp.guards:
		posted = posted and g.faction == Unit.Faction.ENEMY and g.class_id == "pillard" and g.vigilant \
			and Echelle.ground_distance(g.position, camp.guards[g]) < 3.0
	check(posted, "des pillards vigilants, chacun à son poste")
	check(camp.palisade.all(func(p: Building) -> bool: return game.wall_at(p.tiles[0]) == null),
		"la palissade du camp n'est pas un mur du village (#193)")
	var red: bool = false
	for e: Array in game._mini_map_buildings():
		if e[0] == barracks.tiles[0] or (barracks.tiles.has(e[0]) and e[2] == Factions.color_of(Unit.Faction.ENEMY)):
			red = e[2] == Factions.color_of(Unit.Faction.ENEMY)
	check(red, "la mini-carte montre le camp en rouge")

# --- La fiche d'un bâtiment ennemi ------------------------------------------------
func _check_panel() -> void:
	game._select_building(barracks)
	await frames(3)
	var panel: BuildingPanel = game._building_panel
	check(panel.visible and panel.get_title() == "Caserne ennemie", "la fiche s'ouvre : « %s »" % panel.get_title())
	check(panel.get_value_text("camp") == "Les pillards" and panel.get_value_text("forme") == "pillards",
		"elle dit son camp et ce qu'elle forme : %s, %s" % [panel.get_value_text("camp"), panel.get_value_text("forme")])
	check(":" in panel.get_value_text("sortie"), "et quand part la prochaine attaque (%s)" % panel.get_value_text("sortie"))
	check(not (panel._labels["entretien"] as Label).visible and not panel.get_maintain_button().visible
		and not panel.get_rework_button().visible, "ni entretien, ni fondations : ce n'est pas au joueur")
	check(not game.get_product_button("soldat").visible, "pas de bouton pour y produire un soldat")
	check("l'attaquer" in game.help_text(), "l'aide dit comment l'attaquer")
	game._select_building(stable)
	await frames(2)
	check(panel.get_value_text("forme") == "chevaliers", "l'écurie forme des chevaliers")
	game._select_building(null)
	check("Conquête : 2 bâtiments à abattre" in _plain(game.goal_text()),
		"l'objectif : « %s »" % _plain(game.goal_text()))
	# les archers (#248) ne viennent pas en Facile : la fiche ne les annonce que là où ils viennent
	var kept: Array[Dictionary] = camp.compositions
	camp.compositions = EnemyCamp.attacks_of("normale")
	check(camp.forms_text(barracks) == "pillards et archers", "en Normale, sa caserne forme aussi des archers")
	camp.compositions = kept

# --- Les attaques -----------------------------------------------------------------
func _check_attacks() -> void:
	check(camp.time_of(0) == float(EnemyCamp.value("facile", "premiere", 600.0)) and camp.interval == 300.0,
		"Facile : la première attaque après 10 minutes, puis toutes les 5 minutes")
	check(camp.composition(99) == camp.compositions[-1], "après la dernière, la dernière composition revient")
	var foes_before: int = game.foes().size()
	camp.skip_to_next()
	await frames(2)
	check(camp._warned == 0 and camp.next == 0, "l'attaque est d'abord annoncée")
	check(_told("camp_prepare") != null, "le narrateur l'annonce : « %s »" % (_told("camp_prepare").text if _told("camp_prepare") else ""))
	camp.skip_to_next()
	await frames(2)
	check(camp.next == 1 and camp.is_attack_alive(0), "puis elle sort du camp")
	var group: Array = camp._alive.get(0, [])
	check(group.size() == 1 and game.foes().size() == foes_before + 1, "Facile : 1 pillard pour la première")
	if not group.is_empty():
		var u: Human = group[0]
		check(u.faction == Unit.Faction.ENEMY and u.is_raiding(), "il marche sur la Maison commune")
		check(Echelle.ground_distance(u.position, barracks.position) < 30.0, "il sort de la caserne")
	check(_told("camp_attaque") != null, "le narrateur raconte la sortie")
	check("attaque dans" in _plain(game.goal_text()) and "\nattaque dans" in game.goal_text() and "1 assaillant" in _plain(game.goal_text()),
		"l'objectif compte les ennemis : « %s »" % _plain(game.goal_text()))
	var fear: float = Trade.panic
	check(fear > 0.1 and game.is_at_war(), "elle fait peur au marché (%.2f)" % fear)
	for u: Human in group.duplicate():
		u.health.kill()
	await frames(2)
	check(Trade.panic < fear and not game.is_at_war(), "repoussée, il respire (%.2f)" % Trade.panic)
	check(camp.repelled_count == 1 and not camp.is_attack_alive(0), "l'attaque repoussée est comptée")
	check(_told("camp_attaque_repoussee") != null, "et racontée")
	# une attaque avec des chevaliers, puis sans écurie
	camp.next = 3
	camp._warned = 2
	camp.elapsed = camp.time_of(3) - EnemyCamp.warning() - 1.0
	check(camp.ready_composition(3) == {"pillard": 3, "chevalier": 1}, "la 4e attaque : 3 pillards et 1 chevalier")
	stable.health.kill()
	await frames(2)
	check(stable.is_ruined() and camp.producers_left() == 1 and not game.game_over, "l'écurie tombe : la partie continue")
	check(camp.ready_composition(3) == {"pillard": 3}, "sans écurie, plus de chevalier")
	check(_told("camp_batiment_detruit") != null and "chevaliers" in _told("camp_batiment_detruit").text,
		"le narrateur le dit : « %s »" % (_told("camp_batiment_detruit").text if _told("camp_batiment_detruit") else ""))
	camp.skip_to_next()
	camp.skip_to_next()
	await frames(2)
	var classes: Array[String] = []
	for u: Human in camp._alive.get(3, []):
		classes.append(u.class_id)
	check(classes.size() == 3 and not classes.has("chevalier"), "il sort 3 pillards, aucun chevalier : %s" % str(classes))
	for u: Human in (camp._alive.get(3, []) as Array).duplicate():
		u.health.kill()
	await frames(2)

# --- Les gardes -------------------------------------------------------------------
func _check_guards() -> void:
	var g: Human = camp.guards.keys()[0]
	var post: Vector2 = camp.guards[g]
	# loin de son poste, il y retourne
	g.position = post + Vector2(400.0, 0.0)
	g.stop()
	camp.watch_guards()
	check(g._moving, "un garde loin de son poste y retourne")
	var back: bool = await wait_until(func() -> bool: return Echelle.ground_distance(g.position, post) < 3.0, 20.0)
	check(back, "et l'atteint")
	# il tombe : la caserne le remplace
	g.health.kill()
	await frames(2)
	check(camp.guards.size() == 2 and camp.relief_left > EnemyCamp.num("releve", 90.0) - 5.0,
		"un garde tombé : la relève part dans %d s" % roundi(camp.relief_left))
	camp.relief_left = 0.01
	await frames(3)
	check(camp.guards.size() == 3, "la caserne envoie un nouveau garde")
	var fresh: Human = null
	for k: Human in camp.guards:
		if camp.guards[k] == post:
			fresh = k
	check(fresh != null, "au poste resté vide")

# --- Attaquer un bâtiment ennemi ---------------------------------------------------
func _check_siege_order() -> void:
	var t: Vector2i = game.spawn_tile(barracks)
	var s: Human = game._spawn_villager_at(t.x, t.y, "soldat")
	game._selected_units.clear()
	game._selected_units.append(s)
	game._do_right_action(barracks.position)
	await frames(2)
	check(s.get_siege_target() == barracks, "clic droit sur la caserne ennemie : le soldat l'attaque")
	var hp: float = barracks.health.hp
	await wait_until(func() -> bool: return barracks.health.hp < hp, 15.0)
	check(barracks.health.hp < hp, "et la frappe (%d PV)" % roundi(barracks.health.hp))
	check(game._building_alerts.is_empty(), "sans alerte « attaqué » pour un bâtiment ennemi")
	check(game.tap_order_makes_sense(barracks), "au doigt, le tap l'attaque aussi")
	s.stop()
	game._selected_units.clear()
	# une brèche dans la palissade laisse passer
	var post: Building = camp.palisade[5]
	post.health.kill()
	await frames(2)
	check(post.is_ruined() and post.is_walkable() and not game.path_grid.is_blocked_at(post.position),
		"un pieu abattu ouvre une brèche")

# --- La sauvegarde ----------------------------------------------------------------
func _check_save() -> void:
	barracks.health.hp = 300.0
	var before: Dictionary = SaveGame.capture(game)
	var own_only: bool = true
	for e: Dictionary in before["batiments"]:
		own_only = own_only and not str(e["id"]) in ["caserne", "ecurie", "palissade"]
	check(before.has("camp") and own_only, "le camp se garde à part")
	var c: Dictionary = before["camp"]
	check((c["pv"] as Array).size() == 2 + camp.palisade.size() and float(c["pv"][1]) == 0.0 and float(c["pv"][7]) == 0.0,
		"avec les PV de chaque bâtiment (l'écurie et un pieu tombés)")
	check(SaveGame.write_data(before), "la partie s'écrit")
	check(SaveGame.summary(SaveGame.read()).begins_with("Conquête"), "et se résume : « %s »" % SaveGame.summary(SaveGame.read()))
	game.queue_free()
	await frames(2)
	SaveGame.pending = SaveGame.read()
	await start_game()
	await frames(5)
	camp = game.enemy_camp
	barracks = camp.producers[0]
	stable = camp.producers[1]
	check(game.mode == "conquete" and camp != null, "la partie reprend en Conquête")
	check(roundi(barracks.health.hp) == 300 and stable.is_ruined() and camp.palisade[5].is_ruined(),
		"la caserne blessée, l'écurie et le pieu en ruine")
	check(camp.next == int(c["suivante"]) and absf(camp.elapsed - float(c["temps"])) < 3.0 and camp.repelled_count == 2
		and camp.launched_count == 2, "le calendrier des attaques reprend où il était (%d sorties, %d repoussées)" \
		% [camp.launched_count, camp.repelled_count])
	check(camp.guards.size() == (c["gardes"] as Array).size(), "les gardes reprennent leur poste")
	check(not game.game_over, "la partie n'est pas finie")
	SaveGame.delete()

# --- La grande carte --------------------------------------------------------------
func _check_plan() -> void:
	var plan := MapGen.new()
	plan.generate(96, 96, 4242, TownCenter.FOOTPRINT_TILES, EnemyCamp.SIZE)
	check(plan.camp_top == EnemyCamp.site_for(plan.tc_tile, Vector2i(96, 96)), "le plan réserve la place du camp")
	var clear: bool = true
	for dy in EnemyCamp.SIZE.y:
		for dx in EnemyCamp.SIZE.x:
			clear = clear and plan.thing_at(plan.camp_top + Vector2i(dx, dy)) == MapGen.Thing.RESERVED
	check(clear, "rien n'y pousse")
	var reach: PackedByteArray = plan.reach_from_tc()
	check(reach[plan.index(plan.camp_top + Vector2i(8, 6))] == 1, "et on la rejoint depuis le village")
	var other := MapGen.new()
	other.generate(96, 96, 4242, TownCenter.FOOTPRINT_TILES)
	check(other.camp_top == Vector2i(-1, -1) and other.tc_tile == plan.tc_tile, "sans Conquête, pas de place réservée")

# --- Les textes -------------------------------------------------------------------
func _check_texts() -> void:
	check(GameModes.ids().has("conquete") and GameModes.name_of("conquete") == "Conquête", "le mode « Conquête » à l'écran titre")
	check(Settings.MODES.has("conquete"), "il se garde dans les réglages")
	check(Encyclopedia.has_article("camp-ennemi") and Encyclopedia.article_ids().has("camp-ennemi"), "l'article « Le camp ennemi »")
	for ev: String in ["objectif_conquete", "camp_prepare", "camp_attaque", "camp_attaque_repoussee", "camp_batiment_detruit"]:
		check(Recits.value("narrateur." + ev, "premiere", "") != "", "le narrateur a un texte pour « %s »" % ev)
	check(Recits.value("bulles.ordre_assaut", "courageux", []) != [], "une réplique pour l'assaut d'un bâtiment")

# --- La victoire ------------------------------------------------------------------
func _check_victory() -> void:
	game._announce_camp()
	await frames(2)
	check(_told("objectif_conquete") != null and "m du village" in _told("objectif_conquete").text,
		"le narrateur présente le camp et sa direction")
	barracks.health.kill()
	await frames(3)
	check(game.game_over and game.victory, "la caserne et l'écurie détruites : victoire")
	check(game.get_end_screen().visible and "écurie ennemies sont détruites" in _plain(game.get_end_screen().reason_label.text),
		"l'écran de fin le dit")
	var lines: String = "\n".join(game.summary_lines())
	check("Mode : Conquête (facile)" in lines and "Camp ennemi : 2 bâtiments sur 2 détruits" in lines,
		"le bilan : %s" % lines.replace("\n", " | "))
	get_tree().paused = false
