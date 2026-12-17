extends "res://tests/base_test.gd"

## L'artisan (#54) : produit à la Maison commune (50 bois et 25 or, 8 s, une
## place), il répare dix fois plus vite qu'un villageois, bâtit vite et
## pose des fondations solides. Il garde les ordres de tous les humains.

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	cam.position = tc.position
	await _check_button()
	var a: Artisan = await _check_production()
	if a == null:
		return
	_check_values(a)
	await _check_repair(a)
	await _check_build(a)
	await _check_help(a)

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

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

# --- Le bouton -----------------------------------------------------------------
func _check_button() -> void:
	game._select_building(tc)
	await frames(2)
	var b: Button = game._artisan_button
	check(b.visible and b.text == "Produire artisan (50 bois et 25 or)" and b.icon == Artisan.PORTRAIT,
		"Maison commune sélectionnée : un bouton « %s », avec le portrait de l'artisan" % b.text)
	check(b.position.y >= game._produce_button.position.y + game._produce_button.size.y,
		"il est sous le bouton du villageois")
	check(game.help_text().contains("un artisan pour 50 bois et 25 or"),
		"l'aide donne son prix : « %s »" % game.help_text())
	game._gold = 0
	game._wood = 500
	game._on_produce_artisan_pressed()
	check(tc.get_queue_size() == 0 and game._toasts.find_toast("Pas assez d'or (25 nécessaires)") != null,
		"sans or : refusé, « Pas assez d'or (25 nécessaires) »")

# --- La production -------------------------------------------------------------
func _check_production() -> Artisan:
	game._gold = 100
	game._wood = 500
	game._on_produce_artisan_pressed()
	await frames(2)
	check(game._wood == 450 and game._gold == 75 and Array(tc.get_queue()) == ["artisan"],
		"produire un artisan : 50 bois et 25 or payés, il entre dans la file")
	check(game._artisan_bar.visible and game._artisan_badge.text == "×1" and not game._production_bar.visible,
		"la barre avance sur son bouton, pas sur celui du villageois")
	check(is_equal_approx(tc.current_duration(), 8.0), "8 secondes de production")
	var n: int = game._villagers.size()
	var out: bool = await wait_until(func() -> bool: return game._villagers.size() > n, 10.0)
	var a: Artisan = game._villagers.back() as Artisan if out else null
	check(a != null and a.class_id == "artisan", "il sort de la Maison commune")
	if a == null:
		return null
	await frames(1)
	var toast: String = ("Nouvelle artisane : " if a.is_female() else "Nouvel artisan : ") + a.first_name
	check(game._toasts.find_toast(toast) != null, "un toast l'annonce : « %s »" % toast)
	var told: Narrator.Entry = _told("artisan_produit")
	check(told != null and told.text.contains("dix fois plus vite") and told.text.contains("50 bois et 25 or"),
		"le narrateur explique son métier et son prix")
	check(game._population_total() == 4 and game._pop_value.text == "4/10", "il occupe une place (« %s »)" % game._pop_value.text)
	check(a._sprite.texture == Artisan.TEXTURE, "il a ses propres dessins : chemise bleue, tablier de cuir, marteau")
	check(a.get_class_label() == ("Artisane" if a.is_female() else "Artisan"), "sa fiche le nomme « %s »" % a.get_class_label())
	await shot("artisan", a.position, 2.5)
	return a

# --- Ses valeurs ---------------------------------------------------------------
func _check_values(a: Artisan) -> void:
	var v: Villager = game._villagers[0]
	check(is_equal_approx(a.class_repair_rate(), 5.0) and is_equal_approx(v.class_repair_rate(), 0.5),
		"il répare à 5 PV/s, dix fois plus qu'un villageois (0,5)")
	check(a.build_rate() >= 9.0 * 0.9 and a.build_rate() > 8.0 * v.build_rate(),
		"il bâtit dix fois plus vite (%.1f de travail par seconde)" % a.build_rate())
	check(a.stats.get_stat("recolte") < v.stats.get_stat("recolte") and a.stats.get_stat("attaque") < v.stats.get_stat("attaque"),
		"il récolte et se bat moins bien qu'un villageois")
	check(BuildingCatalog.mastery(a.stats) >= 0.7, "sa maîtrise : %d %%" % roundi(BuildingCatalog.mastery(a.stats) * 100.0))

# --- La réparation -------------------------------------------------------------
func _check_repair(a: Artisan) -> void:
	game._wood = 500
	tc.take_damage(300.0)
	await frames(1)
	var start: float = tc.health.hp
	check(a.go_repair(tc), "l'ordre de réparer est le même que pour un villageois")
	var working: bool = await wait_until(func() -> bool: return a.is_repairing(), 10.0)
	var hp0: float = tc.health.hp
	await wait_until(func() -> bool: return false, 4.0)
	var gained: float = tc.health.hp - hp0
	# un coup de marteau par seconde : 3 ou 4 coups en 4 secondes ; un
	# villageois n'en rendrait que 2 PV au plus
	check(working and gained >= 12.0, "en 4 secondes, il rend %.1f PV (5 PV/s ; un villageois : 2 au plus)" % gained)
	check(tc.health.hp > start, "la Maison commune remonte")
	a.stop_repair()
	tc.health.heal(1000.0)
	await frames(1)

# --- La construction -----------------------------------------------------------
func _check_build(a: Artisan) -> void:
	game._wood = 500
	var site: Building = game.place_building("maison", _free_tile(), [a] as Array[Human])
	check(site != null and a.get_build_target() == site, "il part bâtir la maison")
	var done: bool = await wait_until(func() -> bool: return site.built, 20.0)
	check(done, "la maison est bâtie en quelques secondes (60 de travail, 10 par seconde)")
	check(site.foundation_quality >= 0.7, "fondations solides : %d %%" % roundi(site.foundation_quality * 100.0))

# --- L'aide -------------------------------------------------------------------
func _check_help(a: Artisan) -> void:
	game._select_building(null)
	game._deselect_all()
	a.set_selected(true)
	game._on_villager_selected(a)
	await frames(1)
	game._touch_mode = false
	check(game.help_text().begins_with(a.get_class_label() + " · Clic droit"),
		"sélectionné : l'aide le nomme « %s »" % a.get_class_label())
	var v: Villager = game._villagers[0]
	v.set_selected(true)
	game._on_villager_selected(v)
	await frames(1)
	check(game.help_text().begins_with("2 personnages"), "avec un villageois : « 2 personnages »")
	game._deselect_all()
