extends "res://tests/base_test.gd"

## La santé (#68) : tirée entre 70 et 90 ; ce qui la fait monter et baisser ;
## ses effets sur les forces, la récupération, la guérison et le
## vieillissement ; l'état « en souffrance » ; l'alimentation (le repas du
## mois, la faim, la réserve).

const MONTH: float = GameClock.LIFE_PERIOD_SECONDS

func wants_gauges() -> bool:
	return true

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	_check_start()
	_check_rates()
	_check_effects()
	await _check_healing()
	await _check_suffering()
	await _check_food()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _life() -> Life:
	var l := Life.new(UnitStats.roll("villageois"))
	l.fitness = 50.0
	return l

# --- Au départ -----------------------------------------------------------------------------
func _check_start() -> void:
	var lo: float = 100.0
	var hi: float = 0.0
	for i in 200:
		var f: float = Life.new(UnitStats.roll("villageois")).fitness
		lo = minf(lo, f)
		hi = maxf(hi, f)
	check(lo >= 70.0 and hi <= 90.0 and hi - lo > 10.0, "santé de départ entre 70 et 90 %% (de %.0f à %.0f sur 200)" % [lo, hi])

# --- Ce qui la fait monter et baisser ------------------------------------------------------
func _check_rates() -> void:
	var l: Life = _life()
	check(is_equal_approx(l.health_rate(Life.REST), 11.0) and is_equal_approx(l.health_rate(Life.HARVEST), 3.0),
		"nourri : +3 par mois ; au repos, +8 de plus (repos régulier)")
	l.advance(MONTH)
	check(is_equal_approx(l.fitness, 61.0), "un mois de repos, nourri : 50 → %.1f" % l.fitness)
	l.eat(false)
	l.eat(false)
	check(l.hunger == 2 and is_equal_approx(l.health_rate(Life.HARVEST), -10.0),
		"deux mois de faim d'affilée : −10 par mois, de plus en plus vite")
	l.eat(true)
	check(l.hunger == 0 and l.fed, "nourri de nouveau : la faim s'arrête")
	l.age = 7.0
	check(is_equal_approx(l.health_rate(Life.HARVEST), 1.0), "après 6 mois, l'âge retire 2 par mois")
	l.age = 0.0
	l.hp_ratio = 0.4
	check(is_equal_approx(l.health_rate(Life.HARVEST), -3.0), "en souffrance : −2 par journée de jeu (−6 par mois)")

# --- Ses effets ------------------------------------------------------------------------------
func _check_effects() -> void:
	var l: Life = _life()
	l.fitness = 100.0
	check(is_equal_approx(l.health_factor(), 1.1), "à 100 %% de santé : forces ×1,1")
	l.fitness = 85.0
	check(is_equal_approx(l.health_factor(), 1.05), "à 85 %% : ×1,05")
	l.fitness = 50.0
	check(is_equal_approx(l.health_factor(), 1.0), "entre 30 et 70 %% : ×1")
	l.fitness = 20.0
	check(is_equal_approx(l.health_factor(), 0.8) and l.is_unhealthy() and l.is_suffering(),
		"sous 30 %% : −20 %%, et il est en souffrance (mauvaise santé)")
	l.fitness = 100.0
	l.fatigue = 60.0
	check(is_equal_approx(l.efficiency(), 0.99), "la fatigue et la santé se multiplient (0,9 × 1,1)")
	l.fatigue = 0.0
	check(is_equal_approx(l.recovery_factor(), 1.2), "en bonne santé, le repos est plus efficace (×1,2)")
	l.fitness = 50.0
	l.hp_ratio = 0.3
	check(is_equal_approx(l.recovery_factor(), 0.5), "en souffrance, deux fois moins (×0,5)")
	# le vieillissement
	var old := Life.new(UnitStats.roll("soldat"))
	old.stats.potential = 0.0
	old.lifespan = 100.0
	old.fitness = 95.0
	var a0: float = old.stats.get_stat("attaque")
	old.advance(MONTH * 6.0)
	check(absf(old.stats.get_stat("attaque") - a0 * 0.975) < 0.001,
		"en très bonne santé, la perte de 6 mois est réduite de moitié (−2,5 %%)")
	var long := Life.new(UnitStats.roll("villageois"))
	long.lifespan = 10.0
	long.fitness = 100.0
	check(is_equal_approx(long.effective_lifespan(), 12.0), "à 100 %% de santé, +2 mois d'espérance de vie")
	long.fitness = 90.0
	check(is_equal_approx(long.effective_lifespan(), 11.0), "à 90 %%, +1 mois")

# --- La guérison -------------------------------------------------------------------------------
func _check_healing() -> void:
	var t: Vector2i = game._find_free_tile_near(game.TC_TILE + Vector2i(0, 4))
	var v: Human = game._spawn_villager_at(t.x, t.y)
	await frames(2)
	v.life.fitness = 60.0
	v.health.hp = v.health.max_hp * 0.6
	var hp0: float = v.health.hp
	await wait_until(func() -> bool: return false, 6.0)
	check(v.health.hp > hp0, "en assez bonne santé, ses blessures guérissent seules (%.2f → %.2f PV)" % [hp0, v.health.hp])
	v.life.fitness = 40.0
	var hp1: float = v.health.hp
	await wait_until(func() -> bool: return false, 3.0)
	check(is_equal_approx(v.health.hp, hp1), "sous 50 %% de santé, elles ne guérissent plus")
	v.health.hp = v.health.max_hp

# --- En souffrance ----------------------------------------------------------------------------
func _check_suffering() -> void:
	var t: Vector2i = game._find_free_tile_near(game.TC_TILE + Vector2i(2, 4))
	var v: Human = game._spawn_villager_at(t.x, t.y)
	await frames(2)
	v.life.fitness = 60.0
	var speed: float = v.wound_slowdown()
	v.health.hp = v.health.max_hp * 0.4
	await frames(2)
	check(v.is_suffering() and v._suffer_mark.visible, "blessé sous 50 %% de ses PV : en souffrance, un « ! » au-dessus de lui")
	var who: String = "Une villageoise est en souffrance : blessée" if v.female else "Un villageois est en souffrance : blessé"
	check(game._toasts.find_toast(who) != null, "un toast : « %s »" % who)
	check(_told("souffrance") != null, "le narrateur explique la souffrance")
	check(is_equal_approx(speed, 1.0) and is_equal_approx(v.wound_slowdown(), 0.8), "blessé, il marche 20 %% moins vite")
	game._deselect_all()
	v.set_selected(true)
	game._layout_left_panels()
	var panel: SelectionPanel = game._selection_panel
	check(panel._suffer_label.visible and panel._suffer_label.text.begins_with("En souffrance : bless"),
		"sa fiche : « %s »" % panel._suffer_label.text)
	check(panel.get_value_text("sante").begins_with("♥ 60 %"), "et sa santé : « %s »" % panel.get_value_text("sante"))
	game._deselect_all()
	v.health.hp = v.health.max_hp
	await frames(2)
	check(not v.is_suffering() and not v._suffer_mark.visible, "soigné, il n'est plus en souffrance")

# --- L'alimentation ----------------------------------------------------------------------------
func _check_food() -> void:
	var n: int = 0
	for v: Human in game._villagers:
		if not v.is_dead():
			n += 1
	game._food = 25
	game._update_resource_label()
	check(game._food_use.visible and game._food_use.text == "−%d/mois" % (n * 10),
		"le bandeau montre ce que le village mange : « %s »" % game._food_use.text)
	game.feed_village()
	var hungry: int = 0
	for v: Human in game._villagers:
		if not v.life.fed:
			hungry += 1
	check(game._food == 5 and hungry == n - 2, "le repas du mois : 10 chacun, 2 nourris, %d sans rien (reste %d)" % [hungry, game._food])
	check(game._toasts.find_toast("Le village a faim : %d sans nourriture" % hungry) != null and _told("faim") != null,
		"un toast et le narrateur annoncent la faim")
	game._food = n * 10 * 2 + n * 5
	game.feed_village()
	check(game._toasts.find_toast("Nourriture : 1 mois de réserve") != null,
		"moins de deux mois de réserve : « Nourriture : 1 mois de réserve »")
	game._food = 0
	game.clock.advance(MONTH)
	await frames(1)
	var all_hungry: bool = true
	for v: Human in game._villagers:
		all_hungry = all_hungry and not v.life.fed
	check(all_hungry, "au début de chaque mois, le village mange : sans stock, tous ont faim")
