extends "res://tests/base_test.gd"

## L'artisan (#54) : production au Town Center, réparation dix fois plus
## rapide que le villageois, construction rapide aux fondations solides.

func run() -> void:
	_check_sheet()
	await _check_production()
	await _check_repair()
	await _check_build()
	await _check_everything_else()

func _artisan() -> Artisan:
	for v: Villager in game._villagers:
		if v is Artisan and not v.is_dead():
			return v
	return null

# --- La fiche -------------------------------------------------------------------
func _check_sheet() -> void:
	var cost: Dictionary = UnitStats.production_cost("artisan")
	check(cost.get("bois", 0) == 50 and cost.get("or", 0) == 25 and UnitStats.production_time("artisan") == 8.0
		and UnitStats.production_places("artisan") == 1,
		"un artisan coûte 50 bois et 25 or, 8 s de production, 1 place (%s)" % Costs.text(cost))
	check(is_equal_approx(BuildingCatalog.class_mastery("artisan"), 0.8),
		"sa maîtrise est de 80 % (construction 10 + intelligence 6, × 5 %)")
	check(not UnitStats.class_sheet("artisan").get("toujours_courageux", false),
		"son courage est tiré au hasard, comme pour le villageois")

# --- Production -----------------------------------------------------------------
func _check_production() -> void:
	var tc: TownCenter = game._town_center
	game._select_building(tc)
	await frames(2)
	var button: Button = game._produce_artisan_button
	check(button.visible and button.text.contains("artisan") and button.text.contains("25 or"),
		"Town Center sélectionné : le bouton « %s » s'affiche sous celui du villageois" % button.text)
	check(button.position.y > game._produce_button.position.y + game._produce_button.size.y - 1.0,
		"il est juste sous le bouton du villageois")
	# sans or : refus
	game._gold = 0
	game._wood = 200
	check(not game.produce("artisan", tc) and game._toasts.find_toast("Pas assez d'or (25 nécessaires)") != null,
		"sans or, la production est refusée : « Pas assez d'or (25 nécessaires) »")
	game._gold = 40
	var pop0: int = game._villagers.size()
	button.pressed.emit()
	check(game._wood == 150 and game._gold == 15 and tc.get_queue_size() == 1,
		"le bouton le met en file : 50 bois et 25 or payés (bois %d, or %d)" % [game._wood, game._gold])
	var out: bool = await wait_until(func() -> bool: return game._villagers.size() > pop0, 9.0)
	var a: Artisan = _artisan()
	check(out and a != null, "8 secondes plus tard, l'artisan sort du Town Center")
	if a == null:
		return
	check(a.class_id == "artisan" and a.stats.get_stat("construction") >= 9.0,
		"il a la fiche de l'artisan (construction %.1f)" % a.stats.get_stat("construction"))
	check(a.get_class_label() in ["Artisan", "Artisane"], "sa classe s'affiche : %s" % a.get_class_label())
	var toast_text: String = "Nouvelle artisane" if a.is_female() else "Nouvel artisan"
	check(game._toasts.find_toast(toast_text) != null, "un toast l'annonce : « %s »" % toast_text)
	var told: Narrator.Entry = null
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == "artisan_produit":
			told = e
	check(told != null and told.text.contains("5 points de vie") and told.text.contains("80 %"),
		"le narrateur présente son métier : %s" % (told.text if told != null else "rien"))
	await frames(2)
	check(a._sprite.texture != null and a._sprite.texture.resource_path.contains("artisan"),
		"il a ses propres dessins (chemise bleue, tablier de cuir)")
	await shot("artisan_produit", a.position, 1.0)

# --- Réparation -----------------------------------------------------------------
func _check_repair() -> void:
	var a: Artisan = _artisan()
	if a == null:
		return
	var tc: TownCenter = game._town_center
	tc.take_damage(300.0)
	game._wood = 500
	a.position = tc.position + Vector2(90.0, 40.0)
	check(a.go_repair(tc), "clic droit d'un artisan sur le Town Center abîmé : il va le réparer")
	await wait_until(func() -> bool: return a.is_repairing(), 4.0)
	var hp0: float = tc.health.hp
	await wait_until(func() -> bool: return false, 4.05)
	var gained: float = tc.health.hp - hp0
	check(gained >= 4.0 * 4.5 - 0.5 and gained <= 4.0 * 5.5 + 0.5,
		"il répare 5 PV par seconde, dix fois plus vite qu'un villageois (+%.1f PV en 4 s)" % gained)
	a.stop_repair()

# --- Construction ----------------------------------------------------------------
func _check_build() -> void:
	var a: Artisan = _artisan()
	if a == null:
		return
	game._wood = 200
	var tile: Vector2i = Vector2i(9, 13)
	while not game.can_place("maison", tile):
		tile += Vector2i(1, 0)
	a.position = IsoUtils.tile_to_screen(tile.x - 1, tile.y)
	var builders: Array[Villager] = [a]
	var site: Building = game.place_building("maison", tile, builders)
	var done: bool = await wait_until(func() -> bool: return site.built, 14.0)
	check(done, "seul, il bâtit une maison (60 de travail) en 6 secondes de marteau")
	check(site.foundation_quality >= 0.72 and site.foundation_quality <= 0.88,
		"ses fondations sont solides : %d %% (environ 80 %%)" % roundi(site.foundation_quality * 100.0))

# --- Comme tout le monde -----------------------------------------------------------
func _check_everything_else() -> void:
	var a: Artisan = _artisan()
	if a == null:
		return
	var res: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, a.position)
	a.go_collect(res, game._town_center.get_deposit_position())
	var started: bool = await wait_until(func() -> bool: return a._state == Unit.State.COLLECTING, 15.0)
	check(started and a.collect_per_tick <= 5,
		"il sait aussi récolter, mais peu à la fois (%d par coup)" % a.collect_per_tick)
