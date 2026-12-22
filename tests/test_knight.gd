extends "res://tests/base_test.gd"

## Le chevalier et l'écurie (#47) : on construit une écurie (250 bois et
## 125 or, 500 PV, cinq tuiles), on y produit un chevalier (60 nourriture et
## 75 or, 14 s, deux places), nettement plus rapide et plus solide qu'un
## soldat. Ses dessins, plus grands, ont 5 directions retournées en miroir.

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	_check_catalog()
	var stable: Stable = await _check_build()
	if stable == null:
		return
	var k: Knight = await _check_production(stable)
	if k == null:
		return
	_check_values(k)
	await _check_look(k)
	await _check_boar(k)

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
	check(BuildingCatalog.display_name("ecurie") == "Écurie" and BuildingCatalog.products("ecurie") == ["chevalier"],
		"l'écurie est dans le catalogue et produit le chevalier")
	check(BuildingCatalog.cost("ecurie") == {"bois": 250, "or": 125} and BuildingCatalog.max_hp("ecurie") == 500.0,
		"en bois : 250 bois et 125 or, 500 PV")
	check(BuildingCatalog.cost("ecurie", "pierre") == {"bois": 105, "pierre": 210, "or": 125}
		and BuildingCatalog.max_hp("ecurie", "pierre") == 750.0,
		"en pierre : 105 bois, 210 pierre et 125 or, 750 PV (docs/05)")
	check(BuildingCatalog.footprint_tiles("ecurie") == 5, "elle occupe cinq tuiles de côté, 15 m (#125)")
	var tc_cost: int = TownCenter.REFERENCE_COST_WOOD
	var barracks: Dictionary = BuildingCatalog.cost("caserne")
	var stable: Dictionary = BuildingCatalog.cost("ecurie")
	check(tc_cost < int(barracks["bois"]) and int(barracks["bois"]) < int(stable["bois"]) and int(barracks["or"]) < int(stable["or"]),
		"Maison commune < caserne < écurie")
	var soldier: Dictionary = UnitStats.production_cost("soldat")
	var knight: Dictionary = UnitStats.production_cost("chevalier")
	check(knight == {"nourriture": 60, "or": 75} and is_equal_approx(UnitStats.production_time("chevalier"), 14.0)
		and UnitStats.production_places("chevalier") == 2, "le chevalier : 60 nourriture et 75 or, 14 s, deux places")
	check(int(knight["nourriture"]) > int(soldier["nourriture"]) and int(knight["or"]) > int(soldier["or"]),
		"il coûte plus cher que le soldat")
	check(game._build_menu.get_button("ecurie", "bois") != null, "le menu « Construire » propose l'écurie")

# --- La construction -------------------------------------------------------------
func _check_build() -> Stable:
	game._wood = 1000
	game._gold = 500
	var site: Building = game.place_building("ecurie", _free_tile("ecurie"))
	check(site is Stable and site.tiles.size() == 25, "le chantier de l'écurie est posé sur 25 tuiles")
	site.add_work(null, site.work_needed, 0.8)
	game._on_building_completed(site, game._villagers[0])
	await frames(2)
	var b := site as Stable
	check(b.built and b.get_texture() == Stable.TEXTURE, "terminée, elle a son dessin")
	check(game._toasts.find_toast("L'écurie est terminée") != null, "toast « L'écurie est terminée »")
	var told: Narrator.Entry = _told("ecurie_finie")
	check(told != null and told.text.contains("chevaliers"), "le narrateur dit qu'elle produit des chevaliers")
	b.health.take_damage(400.0)
	await frames(1)
	check(b.get_texture() == Stable.TEX_BURNING and b.are_flames_visible(), "sous un tiers de ses PV, elle est en feu")
	b.health.heal(1000.0)
	await frames(1)
	cam.position = b.position
	await shot("ecurie", b.position, 1.2)
	return b

# --- La production -------------------------------------------------------------
func _check_production(b: Stable) -> Knight:
	game._select_building(b)
	await frames(2)
	var button: Button = game.get_product_button("chevalier")
	check(button.visible and button.text == "Produire chevalier (60 nourriture et 75 or)" and button.icon == Knight.PORTRAIT,
		"écurie sélectionnée : « %s »" % button.text)
	check(not game.get_product_button("soldat").visible, "pas de bouton du soldat à l'écurie")
	await frames(1)
	var icon_room: float = button.size.x - button.get_theme_font("font").get_string_size(button.text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, button.get_theme_font_size("font_size")).x
	check(icon_room >= 60.0, "le bouton garde la place du portrait (%d px à côté du texte)" % roundi(icon_room))
	check(game.attacked_text(game._villagers[0]) in ["Un villageois est attaqué", "Une villageoise est attaquée"],
		"alerte d'attaque : « %s »" % game.attacked_text(game._villagers[0]))
	game._food = 100
	game._gold = 50
	button.pressed.emit()
	check(b.get_queue_size() == 0 and game._toasts.find_toast("Pas assez d'or (75 nécessaires)") != null,
		"sans assez d'or : refusé, « Pas assez d'or (75 nécessaires) »")
	game._gold = 200
	var pop: int = game._population_total()
	button.pressed.emit()
	await frames(2)
	check(game._food == 40 and game._gold == 125 and Array(b.get_queue()) == ["chevalier"],
		"produire un chevalier : 60 nourriture et 75 or payés")
	check(game._population_total() == pop + 2, "la file réserve deux places (%d → %d)" % [pop, game._population_total()])
	var n: int = game._villagers.size()
	var out: bool = await wait_until(func() -> bool: return game._villagers.size() > n, 16.0)
	var k: Knight = game._villagers.back() as Knight if out else null
	check(k != null and k.class_id == "chevalier", "il sort de l'écurie")
	if k == null:
		return null
	await frames(1)
	var toast: String = ("Nouvelle chevalière : " if k.is_female() else "Nouveau chevalier : ") + k.first_name
	check(game._toasts.find_toast(toast) != null, "un toast l'annonce : « %s »" % toast)
	var told: Narrator.Entry = _told("chevalier_produit")
	check(told != null and told.text.contains("deux places") and told.text.contains("60 nourriture et 75 or"),
		"le narrateur explique son prix et ses deux places")
	check(game.population_used() == 5 and game._pop_value.text == "5/10",
		"trois villageois et un chevalier : 5 places sur 10 (« %s »)" % game._pop_value.text)
	return k

# --- Ses valeurs ---------------------------------------------------------------
func _check_values(k: Knight) -> void:
	var s: Human = game._spawn_villager_at(game.TC_TILE.x - 2, game.TC_TILE.y + 2, "soldat")
	check(k.is_brave(), "il riposte toujours")
	var alert: String = "Une chevalière est attaquée" if k.is_female() else "Un chevalier est attaqué"
	check(game.attacked_text(k) == alert, "l'alerte d'attaque donne sa classe : « %s »" % game.attacked_text(k))
	# 170 contre 110 sur leurs fiches ; ±10 % par individu : au pire 153 contre 121
	check(k.move_speed > s.move_speed * 1.2, "nettement plus rapide qu'un soldat (%.0f contre %.0f)" % [k.move_speed, s.move_speed])
	check(k.health.max_hp > s.health.max_hp * 1.8 and k.get_attack() > s.get_attack() and k.get_defense() > s.get_defense(),
		"nettement plus solide : %d PV contre %d" % [k.health.max_hp, s.health.max_hp])
	check(k.get_class_label() == ("Chevalière" if k.is_female() else "Chevalier"), "sa fiche le nomme « %s »" % k.get_class_label())

# --- Son dessin ----------------------------------------------------------------
func _check_look(k: Knight) -> void:
	check(k._sprite.texture.get_size() == Vector2(96.0, 100.0), "un dessin plus grand : 96 × 100")
	check(k._ring.radii.x > Unit.RING_RADIUS, "un anneau de sélection plus large")
	# en terrain dégagé : un bâtiment sur le chemin le ferait obliquer (#125)
	var open: Vector2i = free_site("caserne", game.TC_TILE + Vector2i(9, 6))
	k.position = game._tile_to_screen(open.x + 2, open.y + 2)
	k.move_to(k.position)
	await frames(1)
	k.move_to(k.position + Vector2(-200.0, 0.0))
	await frames(6)
	check(k._sprite.texture == Knight.WALK_TEXTURES[0] and k._sprite.flip_h and k._sprite.hframes == 4,
		"il marche vers l'ouest : la marche vers l'est, retournée")
	k.stop()
	await frames(2)
	check(Knight.IDLE_TEXTURES.has(k._sprite.texture), "arrêté, il garde l'image de repos de sa direction")
	await shot("chevalier", k.position, 2.5)

# --- Contre un sanglier --------------------------------------------------------
func _check_boar(k: Knight) -> void:
	cam.position = k.position
	await frames(1)
	var boar: Boar = game.spawn_test_boar()
	await frames(2)
	check(k.attack(boar), "clic droit sur un sanglier : il l'attaque")
	var dead: bool = await wait_until(func() -> bool: return boar.is_dead(), 25.0)
	check(dead and not k.is_dead() and k.health.hp > k.health.max_hp * 0.7,
		"il abat le sanglier sans grand mal (%d PV sur %d)" % [k.health.hp, k.health.max_hp])
