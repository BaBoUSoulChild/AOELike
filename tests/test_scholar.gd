extends "res://tests/base_test.gd"

## L'intellectuel (demande du PO du 25/12) : un villageois produit en est
## parfois un, plus souvent quand le village grandit. Ni artisan ni
## combattant, il cherche à la bibliothèque et lit le ciel.

func wants_scholars() -> bool:
	return true

func run() -> void:
	game._narrator_box.close()
	_check_chance()
	await _check_birth()
	var s: Human = game._spawn_villager_at(game.TC_TILE.x + 3, game.TC_TILE.y + 3, "intellectuel")
	await frames(2)
	_check_sheet(s)
	await _check_unable(s)
	await _check_flight(s)
	_check_save(s)
	await _check_solitude(s)
	await _check_library(s)

# --- La chance -----------------------------------------------------------------
func _check_chance() -> void:
	check(is_equal_approx(UnitStats.scholar_chance(3), 0.01) and is_equal_approx(UnitStats.scholar_chance(10), 0.01),
		"une chance sur cent jusqu'à 10 habitants")
	check(is_equal_approx(UnitStats.scholar_chance(20), 0.02) and is_equal_approx(UnitStats.scholar_chance(50), 0.05),
		"puis davantage : 2 % à 20 habitants, 5 % à 50")
	check(is_equal_approx(game.scholar_chance(), UnitStats.scholar_chance(game.scout_total())), "la partie compte ses habitants")
	var mode: String = game.mode
	for quiet: String in [game.MODE_TUTORIAL, game.MODE_STORY]:
		game.mode = quiet
		check(game.scholar_chance() == 0.0, "jamais au hasard en mode « %s »" % quiet)
	game.mode = mode

func _check_birth() -> void:
	var sheet: Dictionary = UnitStats.class_sheet("villageois")
	var usual: float = sheet["chance_intellectuel"]
	sheet["chance_intellectuel"] = 0.0
	game._on_villager_produced()
	check(game._villagers.back().class_id == "villageois", "sans chance : un villageois")
	sheet["chance_intellectuel"] = 1.0
	game._on_villager_produced()
	var s: Human = game._villagers.back()
	check(s is Scholar and s.class_id == "intellectuel", "avec de la chance : un intellectuel")
	for other: String in ["artisan", "soldat", "chevalier"]:
		game._on_villager_produced(null, other)
		check(game._villagers.back() is Scholar, "un %s commandé peut aussi se révéler intellectuel" % other)
	sheet["chance_intellectuel"] = usual
	await frames(1)
	var toast: String = ("Nouvelle intellectuelle : " if s.is_female() else "Nouvel intellectuel : ") + s.first_name
	check(game._toasts.find_toast(toast) != null, "un toast l'annonce : « %s »" % toast)
	check(game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "intellectuel_produit"),
		"le narrateur le présente")

# --- Sa fiche ------------------------------------------------------------------
func _check_sheet(s: Human) -> void:
	check(s._sprite.texture == Scholar.TEXTURE, "il a ses propres dessins")
	check(s.stats.get_stat("intelligence") > 10.0 and s.stats.get_stat("construction") == 0.0 and s.get_attack() == 0.0,
		"très intelligent, sans force de construction ni d'attaque")
	check(Observatory.can_read_sky(s), "il sait lire le ciel")
	check(game.units_of_class("intellectuel").has(s) and game.class_plural("intellectuel") == "Intellectuels",
		"les jumelles ont sa ligne")
	game._deselect_all()
	s.set_selected(true)
	game._layout_left_panels()
	check(not game._build_menu.visible and not game._selection_panel.get_others_button().visible,
		"sa fiche ne propose ni de construire ni de s'entraîner")

# --- Ce qu'il ne sait pas faire ------------------------------------------------
func _check_unable(s: Human) -> void:
	game._wood = 1000
	var v: Human = game._villagers[0]
	var site: Building = game.place_building("maison", _free_tile("maison"), [s, v] as Array[Human])
	check(s.get_build_target() == null and v.get_build_target() == site, "un chantier : le villageois y va, pas lui")
	game._deselect_all()
	s.set_selected(true)
	game._handle_right_action(site.position)
	await frames(1)
	check(s.get_build_target() == null and not s._moving and (game.off_class_dialog == null or not game.off_class_dialog.visible),
		"envoyé au chantier : il refuse et reste où il est, sans question")
	game._deselect_all()
	check(not s.start_training(), "il ne s'entraîne pas")
	var foe: Human = game._spawn_villager_at(game.TC_TILE.x + 8, game.TC_TILE.y + 3, "soldat")
	foe.faction = Unit.Faction.ENEMY
	check(not s.can_attack() and not s.attack(foe), "il n'attaque pas")
	foe.queue_free()
	game._villagers.erase(foe)
	var forge: Building = game.restore_building("forge", _free_tile("forge"), "bois", true)
	check(not s.go_workshop(forge as Workshop), "il ne forge pas")

func _check_flight(s: Human) -> void:
	s.stats.brave = true
	var boar := Raider.new()
	boar.faction = Unit.Faction.ENEMY
	boar.position = s.position + Vector2(40.0, 0.0)
	game._units_container.add_child(boar)
	s.health.take_damage(1.0, boar)
	check(s._state == Unit.State.FLEEING, "attaqué, même courageux, il fuit")
	boar.queue_free()
	s.stop()
	await frames(2)

func _check_save(s: Human) -> void:
	var back: Human = game.restore_human({"classe": "intellectuel", "prenom": s.first_name})
	check(back is Scholar, "une partie reprise le retrouve")

# --- L'isolement ---------------------------------------------------------------
func _check_solitude(s: Human) -> void:
	var sheet: Dictionary = UnitStats.class_sheet("intellectuel")
	var usual: float = sheet["isolement"]
	sheet["isolement"] = 0.5
	s.stop()
	var from: Vector2 = s.position
	var gone: bool = await wait_until(func() -> bool: return (s as Scholar).isolated, 3.0)
	check(gone and s._moving, "sans rien à faire : il part s'isoler")
	await frames(2)
	check(s.mood.has_feeling("isolement"), "son moral baisse")
	check(await wait_until(func() -> bool: return not s._moving, 20.0) and Echelle.ground_distance(from, s.position) > 10.0,
		"il se tient à l'écart, à %.0f m" % Echelle.ground_distance(from, s.position))
	sheet["isolement"] = usual
	s.move_to(from)
	await frames(2)
	check(not (s as Scholar).isolated and not s.mood.has_feeling("isolement"), "un ordre le fait revenir")

# --- Sa place ------------------------------------------------------------------
func _check_library(s: Human) -> void:
	var library := game.restore_building("bibliotheque", _free_tile("bibliotheque"), "bois", true) as Library
	await frames(1)
	s.position = library.door()
	check(s.enter_library(library), "il entre à la bibliothèque")
	var v: Human = game._villagers[0]
	v.stop()
	var alone: float = library.knowledge_rate()
	v.enter_library(library)
	var usual: float = library.knowledge_rate() - alone
	check(alone > 75.0 * usual and alone < 130.0 * usual, "il cherche environ 100 fois plus vite qu'un villageois (%.0f contre %.1f)" % [alone, usual])
	await frames(2)
	check(not s.isolated and not s.mood.conditions["isolement"], "au travail, il ne s'isole plus")

func _free_tile(type_id: String) -> Vector2i:
	for r: int in range(4, 14):
		for dx: int in range(-r, r + 1):
			for dy: int in range(-r, r + 1):
				var t: Vector2i = game.TC_TILE + Vector2i(dx, dy)
				if maxi(absi(dx), absi(dy)) == r and game.can_place(type_id, t):
					return t
	return Vector2i(-1, -1)
