extends "res://tests/base_test.gd"

## Le soldat et la caserne (#46) : on construit une caserne (225 bois et
## 50 or, 450 PV, cinq tuiles), on y produit un soldat (40 nourriture et
## 20 or, 10 s, une place), capable d'attaquer un sanglier. Il riposte
## toujours, et garde les ordres de tous les humains.

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	_check_catalog()
	var barracks: Barracks = await _check_build()
	if barracks == null:
		return
	await _check_button(barracks)
	var s: Soldier = await _check_production(barracks)
	if s == null:
		return
	_check_values(s)
	await _check_boar(s)
	await _check_move_order(s)
	await _check_selection()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _free_tile(type_id: String) -> Vector2i:
	for r: int in range(2, 12):
		for dx: int in range(-r, r + 1):
			for dy: int in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t: Vector2i = game.TC_TILE + Vector2i(dx, dy)
				if game.can_place(type_id, t):
					return t
	return Vector2i(-1, -1)

# --- Le catalogue ---------------------------------------------------------------
func _check_catalog() -> void:
	check(BuildingCatalog.buildable().has("caserne") and BuildingCatalog.display_name("caserne") == "Caserne",
		"la caserne est dans le catalogue des bâtiments")
	check(BuildingCatalog.cost("caserne") == {"bois": 225, "or": 50} and BuildingCatalog.max_hp("caserne") == 450.0,
		"en bois : 225 bois et 50 or, 450 PV")
	check(BuildingCatalog.cost("caserne", "pierre") == {"bois": 95, "pierre": 185, "or": 50}
		and BuildingCatalog.max_hp("caserne", "pierre") == 675.0,
		"en pierre : 95 bois, 185 pierre et 50 or, 675 PV (docs/05)")
	check(BuildingCatalog.footprint_tiles("caserne") == 5, "elle occupe cinq tuiles de côté, 15 m (#125)")
	check(BuildingCatalog.products("caserne") == ["soldat", "archer"] and BuildingCatalog.producer_of("soldat") == "caserne",
		"elle produit le soldat, et l'archer (#248)")
	check(is_equal_approx(BuildingCatalog.work("caserne") / 10.0, 40.0), "un artisan seul la bâtit en 40 s")
	check(UnitStats.production_cost("soldat") == {"nourriture": 40, "or": 20}
		and is_equal_approx(UnitStats.production_time("soldat"), 10.0) and UnitStats.production_places("soldat") == 1,
		"le soldat : 40 nourriture et 20 or, 10 s, une place")
	check(game._build_menu.get_button("caserne", "bois") != null and game._build_menu.get_button("caserne", "pierre") != null,
		"le menu « Construire » propose la caserne en bois et en pierre")

# --- La construction -------------------------------------------------------------
func _check_build() -> Barracks:
	game._wood = 1000
	game._gold = 500
	var tile: Vector2i = _free_tile("caserne")
	var site: Building = game.place_building("caserne", tile)
	check(site is Barracks and not site.built and site.tiles.size() == 25,
		"le chantier de la caserne est posé sur 25 tuiles")
	check(game._wood == 775 and game._gold == 450, "225 bois et 50 or retirés à la pose")
	check(site.get_queue_size() == 0 and not site.can_produce(), "un chantier ne produit rien")
	site.add_work(null, site.work_needed, 0.8)
	game._on_building_completed(site, game._villagers[0])
	await frames(2)
	var b := site as Barracks
	check(b.built and b.get_texture() == Barracks.TEXTURE and not b.is_block(), "terminée, elle a son dessin")
	check(game._toasts.find_toast("La caserne est terminée") != null, "toast « La caserne est terminée »")
	var told: Narrator.Entry = _told("caserne_finie")
	check(told != null and told.text.contains("soldats"), "le narrateur dit qu'elle produit des soldats")
	check(b.get_places() == 0, "elle ne donne pas de places de population")
	b.health.take_damage(200.0)
	await frames(1)
	check(b.get_texture() == Barracks.TEX_DAMAGED, "abîmée, elle change de dessin (états de dégâts)")
	b.health.heal(1000.0)
	await frames(1)
	cam.position = b.position
	await shot("caserne", b.position, 1.2)
	return b

# --- Le bouton -----------------------------------------------------------------
func _check_button(b: Barracks) -> void:
	game._select_building(b)
	await frames(2)
	var button: Button = game.get_product_button("soldat")
	check(button != null and button.visible and button.text == "Produire soldat (40 nourriture et 20 or)"
		and button.icon == Soldier.PORTRAIT, "caserne sélectionnée : « %s », avec son portrait" % (button.text if button else ""))
	check(not game._produce_button.visible and not game._artisan_button.visible,
		"les boutons de la Maison commune ne s'affichent pas")
	check(button.position.y >= game._building_panel.position.y + game._building_panel.size.y,
		"le bouton est sous la fiche de la caserne")
	check(game.help_text().contains("un soldat pour 40 nourriture et 20 or"), "l'aide donne son prix : « %s »" % game.help_text())
	game._food = 0
	button.pressed.emit()
	check(b.get_queue_size() == 0 and game._toasts.find_toast("Pas assez de nourriture (40 nécessaires)") != null,
		"sans nourriture : refusé, « Pas assez de nourriture (40 nécessaires) »")
	game._select_building(tc)
	await frames(2)
	check(not button.visible and game._produce_button.visible, "Maison commune sélectionnée : pas de bouton du soldat")
	game._select_building(b)
	await frames(2)

# --- La production -------------------------------------------------------------
func _check_production(b: Barracks) -> Soldier:
	game._food = 100
	game._gold = 100
	game.get_product_button("soldat").pressed.emit()
	await frames(2)
	check(game._food == 60 and game._gold == 80 and Array(b.get_queue()) == ["soldat"],
		"produire un soldat : 40 nourriture et 20 or payés, il entre dans la file de la caserne")
	check(Array(tc.get_queue()).is_empty(), "la Maison commune ne le produit pas")
	var bar: ProgressBar = game._product_buttons["soldat"][1]
	check(bar.visible and game._product_buttons["soldat"][2].text == "×1", "la barre avance sur son bouton")
	var n: int = game._villagers.size()
	var out: bool = await wait_until(func() -> bool: return game._villagers.size() > n, 12.0)
	var s: Soldier = game._villagers.back() as Soldier if out else null
	check(s != null and s.class_id == "soldat", "il sort de la caserne")
	if s == null:
		return null
	check(s.position.distance_to(b.position) < 260.0, "il apparaît près de la caserne")
	await frames(1)
	var toast: String = ("Nouvelle soldate : " if s.is_female() else "Nouveau soldat : ") + s.first_name
	check(game._toasts.find_toast(toast) != null, "un toast l'annonce : « %s »" % toast)
	var told: Narrator.Entry = _told("soldat_produit")
	check(told != null and told.text.contains("riposte toujours") and told.text.contains("40 nourriture et 20 or"),
		"le narrateur explique son rôle et son prix")
	check(game._population_total() == 4, "il occupe une place (%d)" % game._population_total())
	check(s._sprite.texture == Soldier.TEXTURE, "il a ses propres dessins : cotte d'armes, casque, épée")
	check(s.get_class_label() == ("Soldate" if s.is_female() else "Soldat"), "sa fiche le nomme « %s »" % s.get_class_label())
	await shot("soldat", s.position, 2.5)
	return s

# --- Ses valeurs ---------------------------------------------------------------
func _check_values(s: Soldier) -> void:
	var v: Villager = game._villagers[0]
	check(s.is_brave(), "il riposte toujours (courageux)")
	check(s.stats.get_stat("pv") > v.stats.get_stat("pv") and s.stats.get_stat("attaque") > v.stats.get_stat("attaque"),
		"plus solide et plus fort qu'un villageois (%d PV, attaque %d)" % [s.stats.get_stat("pv"), s.stats.get_stat("attaque")])
	check(s.stats.get_stat("recolte") < v.stats.get_stat("recolte"), "il récolte moins bien qu'un villageois")

# --- Contre un sanglier --------------------------------------------------------
func _check_boar(s: Soldier) -> void:
	cam.position = s.position
	await frames(1)
	var boar: Boar = game.spawn_test_boar()
	await frames(2)
	check(s.attack(boar), "clic droit sur un sanglier : il l'attaque")
	var dead: bool = await wait_until(func() -> bool: return boar.is_dead(), 30.0)
	check(dead and not s.is_dead(), "il abat le sanglier et reste debout (%d PV)" % roundi(s.health.hp))

# --- L'ordre de déplacement passe avant la riposte (décision du PO) ----------
func _check_move_order(s: Soldier) -> void:
	cam.position = s.position
	await frames(1)
	var boar: Boar = game.spawn_test_boar()
	boar.position = s.position + Vector2(40.0, 0.0)
	await frames(2)
	game._deselect_all()
	game._selected_units.assign([s] as Array[Human])
	game._handle_move(s.position + Vector2(-260.0, 60.0))
	await frames(2)
	check(s.is_move_ordered(), "un ordre de déplacement du joueur est en cours")
	s.take_damage(1.0, boar)
	await frames(2)
	check(s.get_attack_target() == null and s.is_move_ordered(),
		"attaqué en chemin, le courageux continue sans se retourner")
	var arrived: bool = await wait_until(func() -> bool: return not s.is_move_ordered(), 6.0)
	s.take_damage(1.0, boar)
	await frames(2)
	check(arrived and s.get_attack_target() == boar, "arrivé et encore attaqué, il riposte")
	boar.take_damage(1000.0)
	s.stop()
	game._selected_units.clear()

# --- La sélection --------------------------------------------------------------
func _check_selection() -> void:
	var soldiers: Array[Human] = []
	for v: Human in game._villagers:
		if v is Soldier and not v.is_dead():
			soldiers.append(v)
	var extra: Human = game._spawn_villager_at(game.TC_TILE.x + 2, game.TC_TILE.y - 2, "soldat")
	soldiers.append(extra)
	game._deselect_all()
	game._selected_units.assign(soldiers)
	check(game._selection_name() == "%d soldats" % soldiers.size(), "« %s » sélectionnés" % game._selection_name())
	game._selected_units.clear()
