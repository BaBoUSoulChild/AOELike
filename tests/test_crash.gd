extends "res://tests/base_test.gd"

## Le krach (#87, idée du PO du 26/12) : la guerre, les morts et les ruines
## font monter la peur ; l'or et les vivres montent, le bois et la pierre
## s'effondrent ; tout revient avec le calme.

const CRASH_TOAST: String = "Krach au marché : les prix du bois et de la pierre s'effondrent"

func run() -> void:
	game._narrator_box.close()
	Trade.stock_of = Callable()
	_check_fear()
	_check_calm()
	_check_prices()
	_check_save()
	await _check_game()

func _check_fear() -> void:
	Trade.reset()
	check(Trade.panic == 0.0 and not Trade.crash and Trade.index("bois") == 1.0, "en paix : pas de peur, le cours est normal")
	Trade.shock("batiment")
	Trade.shock("arrivee")
	var one: float = Trade.panic
	Trade.reset()
	Trade.shock("arrivee")
	Trade.shock("batiment")
	check(is_equal_approx(one, 0.28) and is_equal_approx(Trade.panic, one), "un bâtiment perdu et une attaque : 28 % de peur, dans les deux ordres")
	Trade.reset()
	Trade.shock("mort", 1.0 / 40.0)
	check(is_equal_approx(Trade.panic, 0.05), "un mort sur quarante habitants : 5 %")
	Trade.reset()
	Trade.shock("mort", 1.0)
	check(is_equal_approx(Trade.panic, 0.2), "un mort ne dépasse jamais 20 %")
	for i in 200:
		Trade.shock("batiment")
	check(Trade.panic <= 1.0 and Trade.panic > 0.99, "la peur ne dépasse jamais 1")
	Trade.reset()
	Trade.shock("inconnu")
	check(Trade.panic == 0.0, "une nouvelle inconnue ne change rien")

func _check_calm() -> void:
	Trade.reset()
	Trade.panic = 0.8
	Trade.crash = true
	Trade.advance(90.0)
	check(is_equal_approx(Trade.panic, 0.4) and Trade.crash, "en 90 s de paix, la peur diminue de moitié ; à 40 %, le krach dure encore")
	Trade.advance(90.0)
	check(is_equal_approx(Trade.panic, 0.2) and not Trade.crash, "à 20 %, il est fini")
	Trade.panic = 0.4
	Trade.advance(0.0)
	check(not Trade.crash, "à 40 %, il ne revient pas : il ne clignote pas")
	Trade.panic = 0.8
	Trade.advance(90.0, true)
	check(Trade.panic > 0.66, "en guerre, elle retombe quatre fois plus lentement (%.2f)" % Trade.panic)
	Trade.panic = 0.8
	for i in 900:
		Trade.advance(0.1)
	check(absf(Trade.panic - 0.4) < 0.0001, "à petits pas aussi")
	Trade.relief()
	check(absf(Trade.panic - 0.2) < 0.0001 and not Trade.crash, "l'attaque repoussée, il en reste la moitié")
	Trade.advance(3000.0)
	check(Trade.panic == 0.0, "puis plus rien")

func _check_prices() -> void:
	Trade.reset()
	Trade.panic = 1.0
	check(Trade.percent("bois") == 50 and Trade.percent("pierre") == 50 and Trade.percent("nourriture") == 140 and Trade.percent("or") == 160,
		"au pire : bois et pierre à 50 %, nourriture à 140 %, or à 160 %")
	check(Trade.price("bois") == {"bois": 240} and Trade.price("nourriture") == {"nourriture": 70},
		"le lot d'or coûte 240 bois, mais 70 nourriture seulement : on peut toujours payer ses soldats")
	Trade.reset()

func _check_save() -> void:
	Trade.reset()
	Trade.panic = 0.8
	Trade.crash = true
	Trade.advance(90.0)
	var kept: Dictionary = JSON.parse_string(JSON.stringify(Trade.to_dict(), "", true, true))
	Trade.reset()
	Trade.load_dict(kept)
	check(is_equal_approx(Trade.panic, 0.4) and Trade.crash, "la sauvegarde garde la peur et le krach")
	Trade.load_dict({"ecarts": {"or": 0.15}})
	check(Trade.panic == 0.0 and not Trade.crash and is_equal_approx(Trade.gap("or"), 0.15), "une sauvegarde d'avant le krach : pas de peur")

func _told(event: String) -> bool:
	return game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == event)

func _check_game() -> void:
	game._wood = 900
	game._stone = 300
	game._gold = 60
	Trade.reset()
	Trade.panic = 0.49
	game.market_shock("batiment")
	check(Trade.crash and not _told("krach") and game._toasts.find_toast(CRASH_TOAST) == null, "sans marché, personne n'en parle")
	var market := game.place_building("marche", free_site("marche", game.TC_TILE + Vector2i(0, 9))) as Market
	market.add_work(null, market.work_needed, 0.8)
	game._on_building_completed(market, null)
	await frames(2)
	game._select_building(market)
	await frames(2)
	check(game._building_panel._title.text.ends_with(" : krach !"), "la fiche l'annonce : « %s »" % game._building_panel._title.text)

	# un habitant tué
	Trade.reset()
	var n: int = game._villagers.size()
	game._villagers[0].take_damage(100000.0)
	await frames(2)
	check(absf(Trade.panic - minf(0.2, 2.0 / n)) < 0.01, "un habitant tué : la peur monte (%.3f, ils étaient %d)" % [Trade.panic, n])

	# un bâtiment détruit
	Trade.reset()
	var house: Building = game.place_building("maison", free_site("maison", game.TC_TILE + Vector2i(6, 6)))
	house.add_work(null, house.work_needed, 0.8)
	game._on_building_completed(house, null)
	house.take_damage(100000.0)
	await frames(2)
	check(absf(Trade.panic - 0.2) < 0.01, "un bâtiment détruit aussi (%.3f)" % Trade.panic)

	# le krach, dit une seule fois
	Trade.reset()
	for fear: float in [0.0, 0.0, 0.05, 0.04, 0.2, 0.33, 0.45]:
		Trade.panic = fear
		Trade.record()
	game.market_shock("arrivee")
	check(Trade.crash and _told("krach") and game._toasts.find_toast(CRASH_TOAST) != null, "le krach : un toast et le narrateur")
	await frames(3)
	check(not game.is_at_war(), "pas d'ennemi en marche : la paix")
	await shot("krach", market.position + Vector2(-60.0, -10.0), 0.9)
	Trade.panic = 0.3
	game.market_relief()
	check(not Trade.crash and _told("krach_fin"), "la fin du krach se dit aussi")
	await frames(2)
	check(not game._building_panel._title.text.contains("krach"), "et la fiche redevient normale")
	Trade.reset()
