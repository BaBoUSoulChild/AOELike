extends "res://tests/base_test.gd"

## Les autres camps (#56) : un soldat ennemi porte la couleur de son camp,
## ne compte pas dans la population, attaque les personnages et les
## bâtiments (une part seulement de ses dégâts sur un mur) ; un soldat du
## joueur, vigilant, l'attaque de lui-même ; un assaillant marche sur le
## village, frappe ce qu'il croise, puis le bâtiment le plus proche.

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	_check_rules()
	var foe: Human = await _check_spawn()
	await _check_siege(foe)
	await _check_vigilance()
	await _check_raid()
	await _check_wild()
	_check_texts()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

## Un point libre à `tiles` tuiles de la Maison commune, vers le bas à droite.
func _spot(tiles: int) -> Vector2:
	return game._tile_to_screen(game.TC_TILE.x + tiles, game.TC_TILE.y + tiles)

func _clear_foes() -> void:
	for u: Human in game.foes():
		u.health.kill()
	await frames(2)

# --- Les règles -------------------------------------------------------------------
func _check_rules() -> void:
	check(Factions.name_of(Unit.Faction.ENEMY) == "Les pillards" and Factions.has_color(Unit.Faction.ENEMY),
		"le camp ennemi a un nom et une couleur (factions.cfg)")
	check(Factions.color_of(Unit.Faction.PLAYER).b > 0.7 and Factions.color_of(Unit.Faction.PLAYER).r < 0.4,
		"le joueur est en bleu (décision 55)")
	check(not Factions.has_color(Unit.Faction.WILD), "la faune garde ses couleurs")
	check(is_equal_approx(Factions.building_damage(), 0.25), "un coup sur un mur ne retire que 25 % des dégâts")
	check(tc.faction == Unit.Faction.PLAYER, "la Maison commune est au joueur")
	check(UnitStats.roll("soldat").vigilant and UnitStats.roll("chevalier").vigilant
		and not UnitStats.roll("villageois").vigilant, "soldats et chevaliers sont vigilants, pas les villageois")

# --- Un soldat ennemi --------------------------------------------------------------
func _check_spawn() -> Human:
	var pop: int = game.population_used()
	var foe: Human = game.spawn_foe("soldat", _spot(6))
	await frames(2)
	check(foe is Soldier and foe.faction == Unit.Faction.ENEMY, "un soldat ennemi apparaît")
	check(game.foes().has(foe) and not game._villagers.has(foe) and game.population_used() == pop,
		"il ne compte pas dans la population du joueur")
	check(foe.team_color().is_equal_approx(Factions.color_of(Unit.Faction.ENEMY)),
		"son dessin porte la couleur de son camp")
	check(game._villagers[0].team_color() == Color.WHITE, "un villageois garde ses habits")
	check(foe.life == null, "il n'a ni âge, ni faim, ni fatigue : il ne vit pas au village")
	check(foe.is_hostile_to(game._villagers[0]) and game._villagers[0].is_hostile_to(foe),
		"le joueur et lui sont ennemis")
	game._handle_select(foe.position)
	await frames(2)
	check(not game._selected_units.has(foe), "on ne peut pas le sélectionner")
	var colors: Array = game._mini_map_units().filter(func(e: Array) -> bool: return e[0] == foe.position)
	check(colors.size() == 1 and (colors[0][1] as Color).is_equal_approx(Factions.color_of(Unit.Faction.ENEMY)),
		"la mini-carte le montre à la couleur de son camp")
	var keep: Vector2 = foe.position
	foe.position = tc.position - Vector2(0.0, 40.0)
	check(game.find_covers().has(tc._sprite), "derrière la Maison commune, il reste visible : le bâtiment s'efface")
	foe.position = keep
	return foe

# --- L'attaque d'un bâtiment ------------------------------------------------------
func _check_siege(foe: Human) -> void:
	park_others([])
	foe.position = _spot(5)
	check(foe.attack_building(tc), "on peut l'envoyer attaquer la Maison commune")
	check(not foe.attack_building(null) and not game._villagers[0].can_siege(tc),
		"personne n'attaque un bâtiment de son propre camp")
	var hp0: float = tc.health.hp
	var hit: bool = await wait_until(func() -> bool: return tc.health.hp < hp0, 20.0)
	check(hit and foe.get_siege_target() == tc, "il marche jusqu'au mur et frappe")
	var lost: float = hp0 - tc.health.hp
	check(is_equal_approx(lost, foe.building_damage()) and is_equal_approx(foe.building_damage(), UnitStats.damage(foe.get_attack(), 0.0) * 0.25),
		"un coup retire le quart de son attaque (%.2f PV)" % lost)
	await frames(2)
	check(game._toasts.find_toast("La Maison commune est attaquée") != null, "toast « La Maison commune est attaquée »")
	var told: Narrator.Entry = _told("batiment_attaque")
	check(told != null and told.text.contains("la Maison commune") and told.text.contains("soldats"),
		"le narrateur explique l'attaque et comment défendre")
	await wait_until(func() -> bool: return tc.health.hp < hp0 - lost * 2.5, 10.0)
	var toasts: int = game._toasts.get_toasts().filter(func(t: Variant) -> bool: return t.text == "La Maison commune est attaquée").size()
	check(toasts == 1, "une seule alerte pour les coups suivants")
	tc.health.hp = tc.health.max_hp
	await _clear_foes()

# --- La vigilance --------------------------------------------------------------------
func _check_vigilance() -> void:
	var guard: Human = game._spawn_villager_at(game.TC_TILE.x + 4, game.TC_TILE.y + 4, "soldat")
	await frames(2)
	check(guard.vigilant, "un soldat du joueur est vigilant")
	check(guard.team_color().is_equal_approx(Factions.color_of(Unit.Faction.PLAYER)), "il porte le bleu du joueur")
	var far_foe: Human = game.spawn_foe("soldat", guard.position + Vector2(1400.0, 700.0))
	far_foe.stop()
	await frames(30)
	check(guard.get_attack_target() == null, "il ignore un ennemi hors de sa vue")
	var foe: Human = game.spawn_foe("soldat", guard.position + Vector2(160.0, 60.0))
	var engaged: bool = await wait_until(func() -> bool: return guard.get_attack_target() == foe, 3.0)
	check(engaged, "arrêté, il attaque de lui-même l'ennemi qu'il voit")
	var killed: bool = await wait_until(func() -> bool: return foe.is_dead() or guard.is_dead(), 40.0)
	check(killed, "le combat se termine")
	await _clear_foes()
	if guard.is_dead():
		return
	# il n'attaque pas la faune de lui-même
	var boar: Boar = game.spawn_test_boar()
	boar.position = guard.position + Vector2(120.0, 40.0)
	boar.stop()
	await frames(40)
	check(guard.get_attack_target() != boar, "il n'attaque pas un sanglier de lui-même")
	boar.health.kill()
	guard.health.kill()
	await frames(2)

# --- L'assaut --------------------------------------------------------------------------
func _check_raid() -> void:
	park_others([])
	var raider: Human = game.spawn_foe("soldat", _spot(9))
	raider.raid(tc.position)
	check(raider.is_raiding(), "un assaillant marche sur le village")
	var at_tc: bool = await wait_until(func() -> bool: return raider.get_siege_target() == tc, 40.0)
	check(at_tc, "il s'en prend à la Maison commune")
	# un villageois qui passe à sa portée devient sa cible
	var v: Human = game._villagers[0]
	v.position = raider.position + Vector2(70.0, 30.0)
	v.stop()
	var turned: bool = await wait_until(func() -> bool: return raider.get_attack_target() == v or v.is_sheltered(), 10.0)
	check(turned or raider.get_siege_target() == tc, "il frappe ce qu'il croise, ou continue sur le mur")
	# une maison tombée : il passe au bâtiment suivant
	await _clear_foes()
	tc.health.hp = tc.health.max_hp
	game._wood = 500
	var tile: Vector2i = free_site("maison", game.TC_TILE + Vector2i(6, 0))
	var house: Building = game.place_building("maison", tile)
	house.add_work(null, house.work_needed, 1.0)
	game._on_building_completed(house, game._villagers[0])
	var r2: Human = game.spawn_foe("soldat", house.position + Vector2(200.0, 100.0))
	r2.raid(house.position)
	var on_house: bool = await wait_until(func() -> bool: return r2.get_siege_target() == house, 20.0)
	check(on_house, "arrivé, il attaque le bâtiment le plus proche")
	house.health.hp = 1.0
	var next: bool = await wait_until(func() -> bool: return house.is_ruined() and r2.get_siege_target() == tc, 20.0)
	check(next, "la maison en ruine, il passe à la Maison commune")
	await _clear_foes()
	tc.health.hp = tc.health.max_hp

# --- La faune --------------------------------------------------------------------------
func _check_wild() -> void:
	var boar: Boar = game.spawn_test_boar()
	check(not boar.can_siege(tc) and not boar.attack_building(tc), "un sanglier n'attaque jamais un bâtiment")
	boar.health.kill()
	await frames(2)

# --- Les textes --------------------------------------------------------------------
func _check_texts() -> void:
	check(Encyclopedia.has_article("ennemis") and Encyclopedia.unknown_values("ennemis").is_empty(),
		"l'article « Les ennemis » existe et tous ses chiffres sont connus")
	check(Recits.has_section("narrateur.batiment_attaque"), "le récit de l'attaque d'un bâtiment existe")
