extends "res://tests/base_test.gd"

## La maison (#90) : son dessin, 5 places de population une fois terminée,
## le plafond de 50, la production refusée ou en attente faute de place, et
## les places perdues quand elle est détruite.

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	cam.position = tc.position
	game._wood = 5000
	game._food = 5000  # le villageois se paie en nourriture (#148)
	await _check_house_gives_places()
	await _check_refusal()
	await _check_cap()
	await _check_destroyed()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

## Une tuile libre où poser une maison, la plus proche de la Maison commune.
func _free_tile() -> Vector2i:
	for r: int in range(2, 12):
		for dx: int in range(-r, r + 1):
			for dy: int in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t: Vector2i = game.TC_TILE + Vector2i(dx, dy)
				if game.can_place("maison", t):
					return t
	return Vector2i(-1, -1)

## Pose une maison et la termine aussitôt, comme si un villageois l'avait bâtie.
func _build_house() -> House:
	var site: Building = game.place_building("maison", _free_tile())
	var v: Villager = game._villagers[0]
	game._on_build_tick(v, site, site.work_needed)
	return site as House

# --- Une maison terminée donne 5 places ------------------------------------------------
func _check_house_gives_places() -> void:
	await frames(1)
	check(game.pop_capacity() == 10 and game._pop_value.text == "3/10",
		"au départ, la Maison commune donne 10 places (« %s »)" % game._pop_value.text)
	var site: Building = game.place_building("maison", _free_tile())
	check(site is House and not site.built and game.pop_capacity() == 10,
		"un chantier de maison ne donne encore aucune place")
	await shot("chantier", site.position, 1.4)
	var v: Villager = game._villagers[0]
	game._on_build_tick(v, site, site.work_needed)
	await frames(1)
	check(site.built and site.get_texture() == House.TEXTURE and site.get_places() == 5,
		"terminée : la maison bretonne donne 5 places")
	check(game.pop_capacity() == 15 and game._pop_value.text == "3/15",
		"le bandeau affiche la population et les places : « %s »" % game._pop_value.text)
	var told: Narrator.Entry = _told("maison_finie")
	check(game._toasts.find_toast("La maison est terminée : +5 places") != null and told != null
		and told.text.contains("5 places") and told.text.contains("15"),
		"un toast et le narrateur annoncent les 5 places de plus")
	await shot("maison", site.position, 1.6)
	# ses états de dégâts : le dessin suit ses PV, et les flammes sortent du chaume
	site.take_damage(site.health.max_hp * 0.5)
	await frames(1)
	check(site.get_texture() == House.TEX_DAMAGED, "à moitié de ses PV : la maison endommagée")
	site.take_damage(site.health.max_hp * 0.3)
	await frames(1)
	check(site.get_texture() == House.TEX_BURNING and site.are_flames_visible(),
		"sous un tiers : en feu, avec ses flammes")
	await shot("maison_en_feu", site.position, 1.6)
	site.repair(site.health.max_hp)
	await frames(1)
	check(site.get_texture() == House.TEXTURE and game.pop_capacity() == 15, "réparée : de nouveau intacte")

# --- Plus de place : production refusée -----------------------------------------------
func _check_refusal() -> void:
	# 15 places : 3 villageois et 12 en file remplissent tout
	var ok: int = 0
	for i: int in 12:
		if game.produce("villageois", tc):
			ok += 1
	check(ok == 12 and game._population_total() == 15, "on produit jusqu'à remplir les 15 places")
	check(not game.produce("villageois", tc)
		and game._toasts.find_toast("Population maximum : construisez une maison") != null,
		"une de plus : refusé, « Population maximum : construisez une maison »")
	var told: Narrator.Entry = _told("population_max")
	check(told != null and told.text.contains("maison"), "le narrateur conseille de bâtir une maison")
	# on vide la file : remboursement inutile pour ce test
	tc._queue.clear()

# --- Jamais plus de 50 -----------------------------------------------------------------
func _check_cap() -> void:
	for i: int in 9:
		_build_house()
	var houses: int = 0
	for b: Building in game._buildings:
		if b is House and b.built:
			houses += 1
	check(houses == 10 and game.pop_capacity() == 50,
		"10 maisons et la Maison commune donneraient 60 places : le plafond reste à 50 (%d)" % game.pop_capacity())
	var pop: int = game._population_total()
	for i: int in 50 - pop:
		game.produce("villageois", tc)
	check(game._population_total() == 50 and not game.produce("villageois", tc)
		and game._toasts.find_toast("Population maximum atteinte (50)") != null,
		"à 50 habitants : « Population maximum atteinte (50) », même avec des maisons")
	tc._queue.clear()

# --- Détruite : ses places disparaissent ------------------------------------------------
func _check_destroyed() -> void:
	# il ne reste qu'une maison : 15 places
	var houses: Array[House] = []
	for b: Building in game._buildings:
		if b is House:
			houses.append(b as House)
	for i: int in range(1, houses.size()):
		houses[i].take_damage(10000.0)
	await frames(1)
	check(game.pop_capacity() == 15, "9 maisons détruites : leurs places disparaissent (15 places)")
	var house: House = houses[0]
	# 14 habitants et un villageois en file
	while game._villagers.size() < 14:
		var t: Vector2i = game._find_free_tile_near(game.TC_TILE)
		game._spawn_villager_at(t.x, t.y)
	check(game.produce("villageois", tc), "15 places, 14 habitants : un villageois en file")
	house.take_damage(10000.0)
	await frames(1)
	check(house.is_ruined() and house.get_places() == 0 and game.pop_capacity() == 10
		and game._pop_value.text == "15/10",
		"la dernière maison détruite : 10 places pour 15 (« %s »)" % game._pop_value.text)
	check(game._toasts.find_toast("La maison est détruite : −5 places") != null and _told("places_perdues") != null,
		"un toast et le narrateur annoncent les places perdues")
	await shot("ruine", house.position, 1.6)
	var n: int = game._villagers.size()
	await wait_until(func() -> bool: return game._villagers.size() > n, tc.current_duration() + 1.5)
	check(game._villagers.size() == 14 and tc.get_queue_size() == 1 and tc.get_time_left() == 0.0,
		"personne ne part ; le villageois prêt attend dans la file, faute de place")
	check(not game.produce("villageois", tc), "et la Maison commune refuse toute nouvelle commande")
	# une maison rebâtie : il sort
	_build_house()
	var out: bool = await wait_until(func() -> bool: return game._villagers.size() == 15, 2.0)
	check(out and game.pop_capacity() == 15, "une maison rebâtie : il sort enfin")
