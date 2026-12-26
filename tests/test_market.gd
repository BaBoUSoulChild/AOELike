extends "res://tests/base_test.gd"

## Le marché (décision du PO du 22/12) : bâti sans or, il échange du bois ou
## de la nourriture contre de l'or ; le prix monte à chaque achat, redescend
## avec le temps ; le cours suit l'offre et la demande (#87) ; la sauvegarde
## le garde, avec sa courbe ; en ruine, il n'échange plus.

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	# des réserves sans effet sur le cours : la rareté se vérifie à part
	Trade.stock_of = Callable()
	game._wood = 5000
	game._food = 5000
	game._gold = 0
	game._stone = 0
	var market: Market = await _build_market()
	await _check_trade(market)
	_check_drop()
	_check_rarity()
	_check_curve()
	_check_save(market)
	await _check_destroyed(market)

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _build_market() -> Market:
	check(BuildingCatalog.buildable().has("marche") and BuildingCatalog.is_unlocked("marche")
		and int(BuildingCatalog.cost("marche").get("or", 0)) == 0,
		"le marché se bâtit dès le départ, sans or : il dépanne un village à sec")
	var spot: Vector2i = free_site("marche", game.TC_TILE + Vector2i(0, 9))
	var market := game.place_building("marche", spot) as Market
	check(market != null and market.the_name() == "le marché", "« le marché »")
	check(not game.trade_gold(market, "bois") and game._gold == 0, "un chantier n'échange rien")
	market.add_work(null, market.work_needed, 0.8)
	game._on_building_completed(market, null)
	await frames(2)
	check(market.is_open() and _told("marche_finie") != null, "terminé, il ouvre ; le narrateur explique la règle")
	return market

func _check_trade(market: Market) -> void:
	game._select_building(market)
	game._layout_left_panels()
	await frames(2)
	var panel: BuildingPanel = game._building_panel
	var wood_b: Button = panel.get_trade_button("bois")
	var food_b: Button = panel.get_trade_button("nourriture")
	check(wood_b.visible and wood_b.text == "100 bois contre 20 or" and food_b.visible
		and food_b.text == "80 nourriture contre 20 or" and panel.get_price_board().visible,
		"sa fiche propose « %s » et « %s »" % [wood_b.text, food_b.text])
	await shot("marche", market.position + Vector2(0.0, -70.0), 0.8)
	var wood0: int = game._wood
	wood_b.pressed.emit()
	await frames(2)
	check(game._gold == 20 and game._wood == wood0 - 100, "un clic : −100 bois, +20 or")
	check(game._toasts.find_toast("+20 or contre 100 bois") != null and _told("echange") != null,
		"un toast le dit, et le narrateur explique le prix")
	check(wood_b.text == "125 bois contre 20 or" and food_b.text == "95 nourriture contre 20 or",
		"l'or monte pour les deux, et le bois donné baisse (« %s », « %s »)" % [wood_b.text, food_b.text])
	check(panel.get_price_board().text_of("or") == "115 %" and panel.get_price_board().text_of("bois") == "95 %",
		"la fiche le dit (or %s, bois %s)" % [panel.get_price_board().text_of("or"), panel.get_price_board().text_of("bois")])
	check(game._coins == 0 and panel.get_tax_text() == "", "sans la monnaie, pas d'impôts")
	var food0: int = game._food
	food_b.pressed.emit()
	check(game._gold == 40 and game._food == food0 - 95 and Trade.gap("or") > 0.29, "de la nourriture aussi")
	game._food = 10
	check(not game.trade_gold(market, "nourriture") and game._gold == 40 and game._food == 10,
		"sans assez de nourriture : refus, rien ne bouge")
	await frames(2)
	check(food_b.disabled and not wood_b.disabled, "et le bouton est grisé")
	check(not game.trade_gold(market, "pierre"), "la pierre ne s'échange pas")

func _check_drop() -> void:
	Trade.reset()
	for i in 3:
		Trade.bought("or")
	check(Trade.price("bois") == {"bois": 145}, "trois achats : 145 bois le lot")
	Trade.advance(120.0)
	check(is_equal_approx(Trade.gap("or"), 0.225), "en 2 minutes, la moitié de l'écart s'efface")
	Trade.reset()
	Trade.bought("or")
	for i in 1200:
		Trade.advance(0.1)
	check(absf(Trade.gap("or") - 0.075) < 0.0001, "à petits pas aussi (%.4f)" % Trade.gap("or"))
	Trade.advance(3000.0)
	check(Trade.gaps.is_empty() and Trade.price("bois") == {"bois": 100}, "puis le prix de base")
	for i in 100:
		Trade.sold("bois")
	check(is_equal_approx(Trade.gap("bois"), -0.5) and int(Trade.price("bois")["bois"]) == 200, "à force de vendre, le cours a un plancher")
	for i in 100:
		Trade.bought("or")
	check(is_equal_approx(Trade.gap("or"), 2.0), "et un plafond")

## L'offre : ce que le village a en réserve.
func _check_rarity() -> void:
	Trade.reset()
	Trade.stock_of = game.stock
	var normal: int = roundi(Trade.need("bois"))
	check(normal == 100 + 20 * game.population_used(), "la réserve normale suit le nombre d'habitants (%d)" % normal)
	game._wood = normal
	check(is_equal_approx(Trade.index("bois"), 1.0), "à la réserve normale : 100 %")
	game._wood = 0
	check(Trade.percent("bois") == 132, "plus un bout de bois : il vaut 132 %")
	game._wood = 100000
	check(Trade.percent("bois") == 75, "un entrepôt plein : 75 %, pas moins")
	var last: float = INF
	var down: bool = true
	for n in range(0, 2000, 50):
		game._wood = n
		down = down and Trade.index("bois") <= last
		last = Trade.index("bois")
	check(down, "plus il y en a, moins il vaut")
	game._wood = normal
	game._gold = 0
	var poor: int = Trade.price("bois")["bois"]
	game._gold = 1000
	check(int(Trade.price("bois")["bois"]) < poor, "l'or se paie plus cher quand on n'en a pas")
	Trade.stock_of = Callable()
	game._wood = 5000

func _check_curve() -> void:
	Trade.reset()
	check(Trade.trend("or") == 0 and Trade.curve("or") == [100], "sans relevé, le cours ne bouge pas")
	Trade.advance(75.0)
	Trade.bought("or")
	check(Trade.trend("or") == 1 and Trade.trend("pierre") == 0, "l'or acheté monte, la pierre ne bouge pas")
	Trade.advance(75.0)
	Trade.advance(75.0)
	check(Trade.trend("or") == -1, "puis il redescend")
	for i in 40:
		Trade.advance(75.0)
	check(Trade.history["or"].size() == 24, "la courbe garde 24 relevés, jamais plus")

func _check_save(market: Market) -> void:
	Trade.reset()
	Trade.bought("or")
	Trade.sold("bois")
	Trade.advance(80.0)
	var gaps: Dictionary = Trade.gaps.duplicate()
	var past: Dictionary = Trade.history.duplicate(true)
	# par le JSON, comme en jeu : les nombres y deviennent des décimaux
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game), "", true, true))
	Trade.reset()
	Trade.load_dict(d["marche"])
	check(is_equal_approx(Trade.gap("or"), gaps["or"]) and is_equal_approx(Trade.gap("bois"), gaps["bois"])
		and Trade.history == past and is_equal_approx(Trade.sampling, 5.0), "la sauvegarde garde le cours et sa courbe")
	Trade.load_dict({"cran": 2, "temps": 30.0})
	check(is_equal_approx(Trade.gap("or"), 0.3) and Trade.history.is_empty(), "une partie du sprint 25 : ses deux achats comptent encore")
	Trade.load_dict({})
	check(Trade.gaps.is_empty(), "une partie d'avant le marché : prix de base")
	check((d["batiments"] as Array).any(func(e: Dictionary) -> bool: return e["id"] == "marche"), "et le marché (%s)" % market.the_name())

func _check_destroyed(market: Market) -> void:
	var gold0: int = game._gold
	market.take_damage(100000.0)
	await frames(2)
	check(market.is_ruined() and not market.is_open() and not game.trade_gold(market, "bois") and game._gold == gold0,
		"en ruine, il n'échange plus rien")
