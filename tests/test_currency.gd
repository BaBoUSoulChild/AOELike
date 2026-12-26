extends "res://tests/base_test.gd"

## La monnaie et le marchand de passage (#87) : la technique, les pièces
## frappées au marché, le trésor dans le bandeau ; le marchand vient du bord
## avec son âne, commerce une fois par marchandise, repart ; la sauvegarde ;
## le marché qui tombe.

func run() -> void:
	game._narrator_box.close()
	# les prix de base, sans impôts : leurs règles sont dans test_market et test_taxes
	Trade.stock_of = Callable()
	Taxes.set_rate(0)
	cam.position = game._town_center.position
	game._wood = 5000
	game._food = 5000
	game._stone = 500
	game._gold = 500
	var market: Market = await _build_market()
	await _check_before(market)
	await _check_mint(market)
	await _check_arrival(market)
	await _check_deals(market)
	_check_wares()
	_check_save()
	await _check_leaving(market)
	await _check_ruin(market)

func _told(event: String) -> bool:
	return game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == event)

func _build_market() -> Market:
	var market := game.place_building("marche", free_site("marche", game.TC_TILE + Vector2i(0, 9))) as Market
	market.add_work(null, market.work_needed, 0.8)
	game._on_building_completed(market, null)
	await frames(2)
	return market

func _check_before(market: Market) -> void:
	game._metal = 20
	check(not Techniques.is_later("monnaie") and str(Techniques.missing("monnaie")) == str(["forge_metal"]),
		"la technique « Monnaie » se cherche, après la forge du métal céleste")
	check(not game.mint_coins(market) and game._coins == 0, "sans elle, le marché ne frappe rien")
	game.caravan.tick(5000.0)
	check(game.caravan.phase == Caravan.Phase.AWAY and not game.caravan.is_awaited(), "et aucun marchand ne vient")
	game._select_building(market)
	await frames(2)
	check(not game._building_panel.get_mint_button().visible, "la fiche n'en parle pas")
	check(not game._coin_icon.visible, "ni le bandeau")

func _check_mint(market: Market) -> void:
	Techniques.discover("monnaie")
	await frames(2)
	var b: Button = game._building_panel.get_mint_button()
	check(b.visible and b.text == "Frapper 10 pièces (5 métal céleste)", "la fiche propose « %s »" % b.text)
	b.pressed.emit()
	await frames(2)
	check(game._coins == 10 and game._metal == 15 and _told("frappe"), "un clic : −5 métal, +10 pièces ; le narrateur explique")
	check(game._coin_icon.visible and game._coin_value.text == "10", "le trésor apparaît dans le bandeau")
	check(game._resource_back.get_rect().end.x < game.get_viewport_rect().size.x, "le bandeau tient dans l'écran")
	game._metal = 2
	check(not game.mint_coins(market) and game._coins == 10, "sans assez de métal : refus, rien ne bouge")
	check(Costs.text({"pieces": 12}) == "12 pièces" and Costs.of_word("pieces") == "de pièces" and Costs.partitive("pieces") == "des pièces",
		"le prix en pièces se dit bien")

func _check_arrival(market: Market) -> void:
	var c: Caravan = game.caravan
	c.left = 0.0
	c.tick(0.1)
	check(c.phase == Caravan.Phase.COMING and c.merchant != null and c.donkey != null and _told("marchand_en_route"),
		"le marchand se met en route avec son âne")
	check(Echelle.ground_distance(c.merchant.position, market.position) > 20.0, "il part de loin, au bord de la carte")
	check(c.status() == "en chemin" and not c.has_offer(c.offers[0]), "rien à acheter tant qu'il n'est pas là")
	var p0: Vector2 = c.merchant.position
	await frames(20)
	check(c.merchant.position.distance_to(p0) > 5.0 and c.merchant.walking and c.donkey.walking, "ils marchent tous les deux")
	await shot("marchand_en_route", c.merchant.position + Vector2(0.0, -40.0), 1.2)
	c.merchant.arrive()
	c.donkey.arrive()
	await frames(2)
	check(c.is_trading() and _told("marchand_arrive"), "arrivé, il déballe")
	check(Echelle.ground_distance(c.merchant.position, market.position) < 20.0
		and c.merchant.position.distance_to(c.donkey.position) > 30.0, "devant le marché, l'âne à côté de lui")
	check(c.offers.size() == 4 and c.offers.filter(Caravan.is_sale).size() == 3, "trois marchandises et un achat")
	check(not c.offers.has("vente.livre") and not c.offers.has("vente.epee"), "ni livre sans recherche, ni épée sans forge")

func _check_deals(market: Market) -> void:
	var c: Caravan = game.caravan
	c.offers = ["vente.or", "vente.hydromel", "vente.remedes", "achat.bois"] as Array[String]
	await frames(2)
	var panel: BuildingPanel = game._building_panel
	check(panel.get_value_text("marchand").begins_with("là encore "), "la fiche dit combien de temps il reste (« %s »)" % panel.get_value_text("marchand"))
	var gold: Button = panel.get_offer_button("vente.or")
	var wood: Button = panel.get_offer_button("achat.bois")
	check(gold != null and gold.text == "60 or contre 10 pièces" and wood != null and wood.text == "150 bois contre 6 pièces",
		"« %s », « %s »" % [gold.text, wood.text])
	await shot("marchand_au_marche", market.position + Vector2(-60.0, -10.0), 0.9)
	var gold0: int = game._gold
	gold.pressed.emit()
	await frames(2)
	check(game._coins == 0 and game._gold == gold0 + 60 and panel.get_offer_button("vente.or") == null,
		"l'or contre dix pièces, une seule fois")
	check(not game.deal(market, "vente.or") and not game.deal(market, "vente.hydromel") and game._coins == 0,
		"ni deux fois, ni sans pièces")
	var wood0: int = game._wood
	check(game.deal(market, "achat.bois") and game._wood == wood0 - 150 and game._coins == 6, "il achète 150 bois : +6 pièces")

func _check_wares() -> void:
	var v: Human = game._villagers[0]
	v.health.hp = v.health.max_hp * 0.2
	v.life.fitness = 40.0
	game._use_ware("vente.remedes")
	check(is_equal_approx(v.health.ratio(), 0.7) and is_equal_approx(v.life.fitness, 65.0), "les remèdes soignent tout le monde")
	game._use_ware("vente.hydromel")
	check(v.mood.feelings().has("fete"), "l'hydromel met le village en fête")
	Techniques.start("outils")
	check(game.caravan._is_useful("vente.livre"), "une recherche en cours : il montre le livre")
	game._use_ware("vente.livre")
	check(Techniques.is_known("outils") or is_equal_approx(Techniques.progress, 1000.0), "le livre fait avancer la recherche")

func _check_save() -> void:
	var c: Caravan = game.caravan
	var d: Dictionary = SaveGame.capture(game)
	check(d["reserves"]["pieces"] == game._coins and d["marchand"]["present"] == true, "la sauvegarde garde le trésor et le marchand")
	var other := Caravan.new()
	other.setup(game)
	other.load_dict(JSON.parse_string(JSON.stringify(d["marchand"])))
	check(other.is_trading() and other.offers == c.offers and other.done == c.done and absf(other.left - c.left) < 1.0,
		"repris, il est encore au marché, avec les mêmes affaires")
	other._vanish()
	other.free()
	var old := Caravan.new()
	old.setup(game)
	old.load_dict({})
	check(old.phase == Caravan.Phase.AWAY and old.left > 0.0, "une ancienne sauvegarde : il viendra plus tard")
	old.free()

func _check_leaving(market: Market) -> void:
	var c: Caravan = game.caravan
	c.left = 0.0
	c.tick(0.1)
	check(c.phase == Caravan.Phase.LEAVING and _told("marchand_part") and not game.deal(market, "vente.hydromel"),
		"son temps écoulé, il repart ; plus d'affaires")
	await frames(10)
	c.merchant.arrive()
	c.tick(0.1)
	check(c.phase == Caravan.Phase.AWAY and c.merchant == null and c.left >= 480.0 and c.left <= 840.0,
		"au bord, il disparaît, et revient dans 8 à 14 minutes")

func _check_ruin(market: Market) -> void:
	var c: Caravan = game.caravan
	c.left = 0.0
	c.tick(0.1)
	check(c.phase == Caravan.Phase.COMING, "il revient")
	market.take_damage(100000.0)
	await frames(2)
	check(c.phase == Caravan.Phase.LEAVING and not game.mint_coins(market), "le marché tombe : il fait demi-tour, on ne frappe plus rien")
