extends "res://tests/base_test.gd"

## Le départ (#148, décisions du PO du 16/12) : le villageois coûte
## 50 nourriture, comme dans Age of Empires II ; la partie commence avec
## 200 nourriture et 200 bois, réglables dans resources/carte.cfg ; la
## consommation du bandeau ne passe en rouge que si les réserves ne
## couvrent plus un mois.

## Avec les repas : la consommation du bandeau s'affiche.
func wants_gauges() -> bool:
	return true

func run() -> void:
	game._narrator_box.close()
	_check_rules()
	await _check_production()
	await _check_food_alert()
	_check_texts()

# --- Les réglages ---------------------------------------------------------------------
func _check_rules() -> void:
	check(game.villager_cost() == {"nourriture": 50}, "le villageois coûte 50 nourriture (%s)" % str(game.villager_cost()))
	check(UnitStats.production_cost("artisan") == {"bois": 50, "or": 25}, "l'artisan garde son prix : 50 bois et 25 or")
	check(UnitStats.production_cost("soldat") == {"nourriture": 40, "or": 20}
		and UnitStats.production_cost("chevalier") == {"nourriture": 60, "or": 75}, "soldat et chevalier inchangés")
	check(Carte.starting_stock("bois") == 200 and Carte.starting_stock("nourriture") == 200
		and Carte.starting_stock("or") == 0 and Carte.starting_stock("pierre") == 0,
		"carte.cfg : départ à 200 bois et 200 nourriture, ni or ni pierre")
	check(game._wood == 200 and game._food == 200 and game._gold == 0 and game._stone == 0,
		"la partie commence avec 200 nourriture et 200 bois")
	check(game._food_value.text == "200" and game._wood_value.text == "200", "le bandeau l'affiche")

# --- La production ---------------------------------------------------------------------
func _check_production() -> void:
	var tc: TownCenter = game._town_center
	game._select_building(tc)
	await frames(2)
	check(game._produce_button.text.contains("Produire villageois (50 nourriture)"), "le bouton dit le prix : « %s »" % game._produce_button.text)
	check(game.help_text().contains("un villageois pour 50 nourriture"), "la ligne d'aide aussi")
	var wood: int = game._wood
	for i in 4:
		check(game.produce("villageois", tc), "villageois %d commandé" % (i + 1))
	check(game._food == 0 and game._wood == wood, "quatre villageois paient 200 nourriture, pas de bois")
	check(not game.produce("villageois", tc), "sans nourriture, la Maison commune refuse")
	check(game._toasts.find_toast("Pas assez de nourriture (50 nécessaires)") != null, "et le dit")
	game._food = 500
	await wait_until(func() -> bool: return game._villagers.size() >= 4, 15.0)
	var told: Narrator.Entry = null
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == "villageois_produit":
			told = e
	check(told != null and told.text.contains("coûte 50 nourriture et"), "le narrateur donne le prix : « %s »" % (told.text if told != null else ""))
	game._select_building(null)

# --- L'alerte de consommation ------------------------------------------------------------
func _check_food_alert() -> void:
	game._food = 200
	game._update_resource_label()
	var use: int = game.food_use()
	check(use > 0 and game._food_use.visible, "le bandeau montre ce que le village mange par mois (−%d)" % use)
	check(not game.food_short() and game._food_use.get_theme_color("font_color") == game.FOOD_USE_CALM,
		"réserves de plus d'un mois : pas de rouge")
	game._food = use - 1
	game._update_resource_label()
	check(game.food_short() and game._food_use.get_theme_color("font_color") == game.FOOD_USE_SHORT,
		"moins d'un mois de réserve : en rouge")
	game._food = 200
	game._update_resource_label()

# --- Les textes ----------------------------------------------------------------------
func _check_texts() -> void:
	check(Encyclopedia.value_text("jeu.cout_villageois") == "50 nourriture", "l'encyclopédie lit le prix : 50 nourriture")
	check(Encyclopedia.value_text("jeu.nourriture_depart") == "200" and Encyclopedia.value_text("jeu.bois_depart") == "200",
		"et les réserves du départ")
	for id: String in ["bien-commencer", "population", "villageois", "nourriture", "town-center"]:
		check(Encyclopedia.source(id).contains("{jeu.cout_villageois}") and not Encyclopedia.source(id).contains("{jeu.cout_villageois} bois"),
			"« %s » donne le prix du villageois, sans « bois »" % Encyclopedia.title(id))
	check(Recits.value("narrateur.debut", "premiere", "").contains("La nourriture paie les nouveaux villageois"),
		"le mot d'accueil dit à quoi sert la nourriture")
