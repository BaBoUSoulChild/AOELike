extends "res://tests/base_test.gd"

## Le marché (décision du PO du 22/12) : bâti sans or, il échange du bois ou
## de la nourriture contre de l'or ; le prix monte à chaque achat, redescend
## avec le temps ; la sauvegarde garde le cours ; en ruine, il n'échange plus.

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	game._wood = 5000
	game._food = 5000
	game._gold = 0
	game._stone = 0
	var market: Market = await _build_market()
	await _check_trade(market)
	_check_drop()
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
		and food_b.text == "80 nourriture contre 20 or" and panel.get_value_text("cours") == "au plus bas",
		"sa fiche propose « %s » et « %s »" % [wood_b.text, food_b.text])
	await shot("marche", market.position + Vector2(0.0, -70.0), 0.8)
	var wood0: int = game._wood
	wood_b.pressed.emit()
	await frames(2)
	check(game._gold == 20 and game._wood == wood0 - 100, "un clic : −100 bois, +20 or")
	check(game._toasts.find_toast("+20 or contre 100 bois") != null and _told("echange") != null,
		"un toast le dit, et le narrateur explique le prix")
	check(wood_b.text == "115 bois contre 20 or" and food_b.text == "95 nourriture contre 20 or",
		"le prix monte pour les deux (« %s », « %s »)" % [wood_b.text, food_b.text])
	check(panel.get_value_text("cours").begins_with("+15 %, baisse dans "), "la fiche le dit (« %s »)" % panel.get_value_text("cours"))
	var food0: int = game._food
	food_b.pressed.emit()
	check(game._gold == 40 and game._food == food0 - 95 and Trade.level == 2, "de la nourriture aussi")
	game._food = 10
	check(not game.trade_gold(market, "nourriture") and game._gold == 40 and game._food == 10,
		"sans assez de nourriture : refus, rien ne bouge")
	await frames(2)
	check(food_b.disabled and not wood_b.disabled, "et le bouton est grisé")
	check(not game.trade_gold(market, "pierre"), "la pierre ne s'échange pas")

func _check_drop() -> void:
	Trade.reset()
	for i in 3:
		Trade.bought()
	check(Trade.price("bois") == {"bois": 145}, "trois achats : 145 bois le lot")
	Trade.advance(119.0)
	check(Trade.level == 3, "avant 2 minutes, le prix ne bouge pas")
	Trade.advance(2.0)
	check(Trade.level == 2 and Trade.price("bois") == {"bois": 130}, "après 2 minutes, il redescend d'un achat")
	Trade.advance(1000.0)
	check(Trade.level == 0 and Trade.price("bois") == {"bois": 100}, "puis jusqu'au prix de base, jamais dessous")

func _check_save(market: Market) -> void:
	Trade.bought()
	Trade.advance(30.0)
	var d: Dictionary = SaveGame.capture(game)
	Trade.reset()
	Trade.load_dict(d["marche"])
	check(Trade.level == 1 and is_equal_approx(Trade.cooling, 30.0), "la sauvegarde garde le cours")
	Trade.load_dict({})
	check(Trade.level == 0, "une partie d'avant le marché : prix de base")
	check((d["batiments"] as Array).any(func(e: Dictionary) -> bool: return e["id"] == "marche"), "et le marché (%s)" % market.the_name())

func _check_destroyed(market: Market) -> void:
	var gold0: int = game._gold
	market.take_damage(100000.0)
	await frames(2)
	check(market.is_ruined() and not market.is_open() and not game.trade_gold(market, "bois") and game._gold == gold0,
		"en ruine, il n'échange plus rien")
