extends "res://tests/base_test.gd"

## Âge et expérience (#64) : espérance de vie, intelligence qui monte selon
## le potentiel, apprentissage par la pratique, vieillissement et son
## plancher, « âgé », mort de vieillesse et place de population libérée.

const MONTH: float = GameClock.LIFE_PERIOD_SECONDS

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	_check_birth()
	_check_intelligence()
	_check_practice()
	_check_aging()
	await _check_activities()
	await _check_old_and_death()
	await _check_animal()
	_check_skip_month()

func _new_human(class_id: String = "villageois") -> Human:
	var t: Vector2i = game._find_free_tile_near(game.TC_TILE + Vector2i(0, 4))
	return game._spawn_villager_at(t.x, t.y, class_id)

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

# --- À la naissance -----------------------------------------------------------------------
func _check_birth() -> void:
	var all_ok: bool = true
	for v: Human in game._villagers:
		all_ok = all_ok and v.life != null and v.life.lifespan >= 8.0 and v.life.lifespan <= 12.0 and v.life.age < 0.1
	check(all_ok, "chaque villageois a une vie : âge 0, espérance de vie entre 8 et 12 mois")
	var spans: Array[float] = []
	for i in 200:
		spans.append(Life.new(UnitStats.roll("villageois")).lifespan)
	check(spans.min() >= 8.0 and spans.max() <= 12.0 and spans.max() - spans.min() > 3.0,
		"200 tirages : de %.1f à %.1f mois" % [spans.min(), spans.max()])
	var v: Human = game._villagers[0]
	game._deselect_all()
	v.set_selected(true)
	game._layout_left_panels()
	var panel: SelectionPanel = game._selection_panel
	check(panel.get_value_text("age") == "moins d'un mois", "la fiche montre son âge, même avant son premier mois (#175) : « %s »" % panel.get_value_text("age"))
	check(panel.get_value_text("potentiel").contains("★") or panel.get_value_text("potentiel").contains("☆"),
		"et son potentiel en étoiles : « %s »" % panel.get_value_text("potentiel"))
	game._deselect_all()

# --- L'intelligence selon le potentiel ----------------------------------------------------
func _check_intelligence() -> void:
	var zero := Life.new(UnitStats.roll("villageois"))
	zero.stats.potential = 0.0
	var i0: float = zero.stats.get_stat("intelligence")
	zero.advance(MONTH * 3.0)
	check(is_equal_approx(zero.stats.get_stat("intelligence"), i0), "potentiel 0 : l'intelligence ne bouge jamais")
	var gifted := Life.new(UnitStats.roll("villageois"))
	gifted.stats.potential = 0.10
	var base: float = gifted.stats.get_stat("intelligence")
	gifted.advance(MONTH)
	check(is_equal_approx(gifted.stats.get_stat("intelligence"), base * 1.1),
		"potentiel 0,10 : +10 %% en un mois (%.2f → %.2f)" % [base, gifted.stats.get_stat("intelligence")])
	gifted.advance(MONTH)
	check(is_equal_approx(gifted.stats.get_stat("intelligence"), base * 1.2),
		"puis encore +10 %% de la valeur de départ le mois suivant (%.2f)" % gifted.stats.get_stat("intelligence"))
	check(gifted.trend("intelligence") == 1, "la fiche le montre d'une flèche vers le haut")

# --- Apprentissage par la pratique ----------------------------------------------------------
func _check_practice() -> void:
	var life := Life.new(UnitStats.roll("soldat"))
	life.stats.potential = 0.10
	var c0: float = life.stats.get_stat("construction")
	var h0: float = life.stats.get_stat("recolte")
	var e0: float = life.stats.get_stat("endurance")
	life.tick(MONTH / 2.0, Life.BUILD)
	life.tick(MONTH / 2.0, Life.REST)
	check(is_equal_approx(life.stats.get_stat("construction"), c0 * 1.05),
		"l'exemple du PO : potentiel 0,10, la moitié du mois à construire → +5 %% de construction (%.2f → %.3f)"
		% [c0, life.stats.get_stat("construction")])
	check(is_equal_approx(life.stats.get_stat("recolte"), h0), "la récolte, pas pratiquée, ne bouge pas")
	check(is_equal_approx(life.stats.get_stat("endurance"), e0 * 1.05),
		"l'effort (tout sauf le repos) fait progresser l'endurance (+5 %)")
	var fighter := Life.new(UnitStats.roll("soldat"))
	fighter.stats.potential = 0.08
	var a0: float = fighter.stats.get_stat("attaque")
	var d0: float = fighter.stats.get_stat("defense")
	fighter.tick(MONTH / 4.0, Life.FIGHT)
	fighter.tick(MONTH * 3.0 / 4.0, Life.HARVEST)
	check(is_equal_approx(fighter.stats.get_stat("attaque"), a0 * 1.02) and is_equal_approx(fighter.stats.get_stat("defense"), d0 * 1.02),
		"un quart du mois à se battre, potentiel 0,08 : +2 % d'attaque et de défense")
	check(fighter.stats.get_stat("recolte") > 0.0 and fighter.trend("recolte") == 1, "et la récolte des trois autres quarts progresse")

# --- Vieillissement et plancher -----------------------------------------------------------
func _check_aging() -> void:
	var life := Life.new(UnitStats.roll("chevalier"))
	life.stats.potential = 0.0
	life.lifespan = 1000.0
	var a0: float = life.stats.get_stat("attaque")
	var d0: float = life.stats.get_stat("defense")
	life.advance(MONTH * 5.9)
	check(is_equal_approx(life.stats.get_stat("attaque"), a0), "avant 6 mois : pas de vieillissement")
	life.advance(MONTH * 0.2)
	check(is_equal_approx(life.stats.get_stat("attaque"), a0 * 0.95) and is_equal_approx(life.stats.get_stat("defense"), d0 * 0.95),
		"à 6 mois : −5 %% d'attaque et de défense (%.2f → %.2f)" % [a0, life.stats.get_stat("attaque")])
	check(life.trend("attaque") == -1, "la fiche le montre d'une flèche vers le bas")
	life.advance(MONTH * 120.0)
	check(is_equal_approx(life.stats.get_stat("attaque"), a0 * 0.5) and is_equal_approx(life.stats.get_stat("defense"), d0 * 0.5),
		"très vieux : jamais sous la moitié de la valeur de départ (%.2f)" % life.stats.get_stat("attaque"))

# --- Les activités comptées en jeu ---------------------------------------------------------
func _check_activities() -> void:
	var v: Human = _new_human()
	await frames(2)
	check(v.current_activity() == Life.REST, "un villageois qui attend : repos")
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, v.position)
	v.go_collect(tree, game._town_center.get_deposit_position())
	await frames(1)
	check(v.current_activity() == Life.WALK, "en route vers l'arbre : marche")
	await wait_until(func() -> bool: return v._state == Unit.State.COLLECTING, 30.0)
	check(v.current_activity() == Life.HARVEST, "à la hache : récolte")
	var before: float = float(v.life.practice.get(Life.HARVEST, 0.0))
	await frames(10)
	check(float(v.life.practice.get(Life.HARVEST, 0.0)) > before and v.life.age > 0.0,
		"le temps passé à récolter est compté, et il vieillit")
	v.stop()

# --- « Âgé », puis mort de vieillesse ------------------------------------------------------
func _check_old_and_death() -> void:
	var v: Human = _new_human("soldat")
	await frames(2)
	v.life.lifespan = 3.0
	var pop: int = game.population_used()
	v.life.advance(MONTH * 1.2)
	await frames(1)
	check(v.life.is_old() and game._toasts.find_toast(("Une soldate est trop vieille : pensez à la remplacer" if v.female
		else "Un soldat est trop vieux : pensez à le remplacer")) != null,
		"dans ses 2 derniers mois : « trop vieux », et un toast prévient (#89)")
	check(_told("age_avance") != null, "le narrateur explique l'âge")
	game._deselect_all()
	v.set_selected(true)
	game._layout_left_panels()
	check(game._selection_panel.get_value_text("age").contains("trop vie"),
		"la fiche le dit : « %s »" % game._selection_panel.get_value_text("age"))
	game._deselect_all()
	v.life.advance(MONTH * 2.0)
	await frames(1)
	check(v.is_dead() and v.died_of_age and not game._villagers.has(v), "à 3 mois : mort de vieillesse")
	check(game.population_used() == pop - 1, "sa place de population se libère (%d → %d)" % [pop, game.population_used()])
	check(game._toasts.find_toast("%s est mort%s de vieillesse" % [v.first_name, "e" if v.female else ""]) != null,
		"un toast l'annonce avec son prénom : « %s est mort… de vieillesse »" % v.first_name)
	check(_told("mort_vieillesse") != null and _told("villageois_mort") == null,
		"le narrateur raconte une mort paisible, pas une mort au combat")

# --- Les animaux aussi -------------------------------------------------------------------
func _check_animal() -> void:
	var boar: Boar = game.spawn_test_boar()
	await frames(2)
	check(boar.life != null and boar.life.lifespan >= 8.0, "un sanglier a aussi une espérance de vie")
	boar.life.lifespan = 0.5
	boar.life.advance(MONTH)
	await frames(1)
	check(boar.is_dead() and boar.died_of_age, "et meurt de vieillesse")

# --- F8 : un mois plus tard ---------------------------------------------------------------
func _check_skip_month() -> void:
	var v: Human = game._villagers[0]
	var age: float = v.life.age
	game.skip_month()
	check(is_equal_approx(v.life.age, age + 1.0), "F8 (débogage) : tout le monde vieillit d'un mois (%.2f → %.2f)" % [age, v.life.age])
