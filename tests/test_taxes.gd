extends "res://tests/base_test.gd"

## Les impôts et le cours chez le marchand (#87, sprint 26) : le réglage dans
## la fiche du marché, la part de chaque échange, l'humeur du village, la
## sauvegarde, et les prix du marchand qui suivent le cours.

var market: Market = null

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	game._wood = 5000
	game._food = 5000
	game._stone = 500
	game._gold = 500
	Trade.stock_of = Callable()
	market = game.place_building("marche", free_site("marche", game.TC_TILE + Vector2i(0, 9))) as Market
	market.add_work(null, market.work_needed, 0.8)
	game._on_building_completed(market, null)
	await frames(2)
	_check_before()
	await _check_setting()
	_check_collect()
	_check_merchant()
	await _check_mood()
	await _check_panel()
	_check_save()

func _told(event: String) -> bool:
	return game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == event)

func _check_before() -> void:
	check(Taxes.rate == 10 and not game.taxes_levied(), "10 % au départ, mais rien n'est levé sans la monnaie")
	game.trade_gold(market, "bois")
	check(game._coins == 0 and is_zero_approx(Taxes.due), "un échange ne rapporte alors rien au trésor")

func _check_setting() -> void:
	Techniques.discover("monnaie")
	game._select_building(market)
	await frames(2)
	var panel: BuildingPanel = game._building_panel
	check(game.taxes_levied() and panel.get_tax_text() == "Impôts : 10 %", "la monnaie connue, la fiche règle les impôts")
	for i in 8:
		panel.get_tax_button(true).pressed.emit()
	await frames(2)
	check(Taxes.rate == 30 and panel.get_tax_button(true).disabled and _told("impots_montent"), "30 % au plus ; le narrateur prévient")
	for i in 8:
		panel.get_tax_button(false).pressed.emit()
	await frames(2)
	check(Taxes.rate == 0 and panel.get_tax_button(false).disabled and _told("impots_baissent"), "0 % au moins")

func _check_collect() -> void:
	Taxes.reset()
	Taxes.set_rate(30)
	Trade.reset()
	game._coins = 0
	game.trade_gold(market, "bois")
	check(game._coins == 1 and game._toasts.find_toast("+20 or contre 100 bois · impôts : +1 pièce") != null,
		"30 % d'un lot de 20 or : une pièce, et le toast le dit")
	Taxes.reset()
	var coins: int = 0
	for i in 30:
		coins += Taxes.collect(Taxes.gold_value(20))
	check(coins == 10 and Taxes.total == 10, "10 % de trente lots : dix pièces, les fractions ne se perdent pas (%d)" % coins)
	Taxes.set_rate(0)
	check(Taxes.collect(1000.0) == 0, "0 % : rien")

func _check_merchant() -> void:
	var c: Caravan = game.caravan
	Trade.reset()
	Taxes.reset()
	c.phase = Caravan.Phase.TRADING
	c.left = 200.0
	c.offers = ["vente.or", "vente.pierre", "vente.hydromel", "achat.bois"] as Array[String]
	game._coins = 100
	Trade.bought("or")
	Trade.bought("or")
	check(Caravan.price("vente.or") == {"pieces": 13} and Caravan.price("vente.hydromel") == {"pieces": 8},
		"l'or à 130 % : 13 pièces au lieu de 10 ; l'hydromel garde son prix")
	check(game.deal(market, "vente.or") and game._coins == 88, "acheté 13 pièces, dont une revient par les impôts (%d)" % game._coins)
	check(is_equal_approx(Trade.gap("or"), 0.45), "et l'or monte encore, au marché aussi")
	for i in 6:
		Trade.sold("bois")
	check(Caravan.payment("achat.bois") == 4, "du bois bradé : il n'en donne que 4 pièces au lieu de 6")
	var before: float = Trade.gap("bois")
	check(game.deal(market, "achat.bois") and Trade.gap("bois") < before, "lui en vendre le fait baisser encore")
	Trade.stock_of = game.stock
	check(Caravan.price("vente.pierre")["pieces"] < 8, "des réserves pleines de pierre : la sienne vaut moins")
	Trade.stock_of = Callable()
	c.offers.clear()
	c.phase = Caravan.Phase.AWAY
	c.left = 10000.0

func _check_mood() -> void:
	var v: Human = game._villagers[0]
	Taxes.reset()
	await frames(2)
	var usual: float = v.mood.own_value()
	check(not v.mood.has_feeling("impots_lourds") and not v.mood.has_feeling("impots_legers"), "à 10 %, personne n'en parle")
	game.set_tax(20)
	await frames(2)
	check(absf(usual - v.mood.own_value() - 10.0) < 0.5, "à 20 % : −10 d'humeur (%.1f)" % (usual - v.mood.own_value()))
	game.set_tax(30)
	await frames(2)
	check(absf(usual - v.mood.own_value() - 20.0) < 0.5 and v.mood.main_grievance() == "impots_lourds", "à 30 % : −20")
	check(v.how_i_feel().to_lower().contains("impôts sont trop lourds"), "il le dit : « %s »" % v.how_i_feel())
	game.set_tax(0)
	await frames(2)
	check(v.mood.own_value() < usual - 15.0, "baisser d'un coup ne suffit pas : le village s'en souvient")
	Taxes.advance(300.0, true)
	check(absf(Taxes.felt - 10.0) < 0.1, "20 points s'oublient en 5 minutes")
	Taxes.advance(300.0, true)
	await frames(2)
	check(absf(v.mood.own_value() - usual - 4.0) < 0.5 and v.mood.main_grievance() != "impots_legers", "puis sans impôts : +4")
	Taxes.set_rate(30)
	Taxes.advance(1.0, false)
	check(is_equal_approx(Taxes.felt, 10.0), "sans marché, rien n'est levé : l'humeur revient à la normale")
	check(game.GRIEVANCE_TEXT.has("impots_lourds") and game.GRIEVANCE_CURE.has("impots_lourds")
		and str(Recits.value("bulles.refus", "impots_lourds", "")) != "", "la grève et le refus savent en parler")

## La fiche au complet, avec le marchand : elle doit tenir dans l'écran.
func _check_panel() -> void:
	Trade.reset()
	Taxes.reset()
	Trade.stock_of = game.stock
	game._wood = 420
	game._food = 90
	game._stone = 40
	game._gold = 60
	for i in 23:
		if i in [4, 5, 14, 20, 21, 22]:
			Trade.bought("or")
			Trade.sold("bois")
			game._wood -= 40
		game._stone += 14
		game._food = 90 + 25 * (i % 9)
		Trade.advance(Trade.sample_every())
	game.caravan._market = market
	game.caravan.phase = Caravan.Phase.TRADING
	game.caravan.left = 200.0
	game.caravan.offers = ["vente.or", "vente.hydromel", "vente.remedes", "achat.bois"] as Array[String]
	game.caravan.done.clear()
	# le pire cas : l'entretien, les fondations et le renfort à proposer aussi
	market.upkeep = 0.8
	market.foundation_quality = 0.1
	game._building_panel.quakes = true
	var t: Vector2i = game._find_free_tile_near(game.TC_TILE + Vector2i(0, 4))
	game._spawn_villager_at(t.x, t.y, "artisan")
	game._select_building(market)
	await frames(3)
	var panel: BuildingPanel = game._building_panel
	check(panel.get_offer_button("achat.bois") != null and panel._reinforce.visible
		and panel.get_rework_button().visible and panel.get_maintain_button().visible
		and panel.get_global_rect().end.y <= game._pause_button.get_global_rect().position.y,
		"la fiche tient dans l'écran avec le marchand (%s)" % panel.get_global_rect())
	await shot("marche_cours", market.position + Vector2(-60.0, -10.0), 0.9)
	game.caravan.offers.clear()
	game.caravan.phase = Caravan.Phase.AWAY
	game.caravan.left = 10000.0

func _check_save() -> void:
	Taxes.reset()
	Taxes.set_rate(25)
	Taxes.felt = 28.0
	Taxes.due = 0.4
	Taxes.total = 7
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game), "", true, true))
	Taxes.reset()
	Taxes.load_dict(d["impots"])
	check(Taxes.rate == 25 and is_equal_approx(Taxes.felt, 28.0) and is_equal_approx(Taxes.due, 0.4) and Taxes.total == 7,
		"la sauvegarde garde le taux, l'humeur qui va avec, la fraction due et le total")
	Taxes.load_dict({})
	check(Taxes.rate == 10 and is_equal_approx(Taxes.felt, 10.0) and Taxes.total == 0, "une partie d'avant les impôts : 10 %")
