extends "res://tests/base_test.gd"

## L'entraînement (#66) : l'ordre « S'entraîner », +1 % d'attaque et de
## défense après 30 secondes en forme, le plafond de +25 %, la santé, l'effet
## néfaste en souffrance, l'interruption par un ordre ou une attaque.

func wants_gauges() -> bool:
	return true

var v: Human
var w: Human

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	var t: Vector2i = game._find_free_tile_near(game.TC_TILE + Vector2i(0, 4))
	v = game._spawn_villager_at(t.x, t.y)
	t = game._find_free_tile_near(game.TC_TILE + Vector2i(3, 4))
	w = game._spawn_villager_at(t.x, t.y)
	await frames(2)
	for h: Human in [v, w]:
		h.life.fitness = 60.0
	await _check_order()
	await _check_gain()
	_check_cap()
	await _check_suffering()
	await _check_interrupt()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

# --- L'ordre -------------------------------------------------------------------------------
func _check_order() -> void:
	game._deselect_all()
	v.set_selected(true)
	w.set_selected(true)
	game._layout_left_panels()
	var panel: SelectionPanel = game._selection_panel
	# des villageois : s'entraîner n'est pas leur métier, il est sous « Autres tâches » (#162)
	panel.get_others_button().pressed.emit()
	game._layout_left_panels()
	check(panel.visible and panel._train.visible and panel._train.text == "S'entraîner",
		"la fiche d'un groupe porte le bouton « S'entraîner » (sous « Autres tâches »)")
	panel._train.pressed.emit()
	await frames(1)
	check(v.is_training() and w.is_training() and v.current_activity() == Life.TRAIN,
		"les deux s'entraînent sur place")
	check(_told("entrainement") != null, "le narrateur explique l'entraînement")
	game._deselect_all()

# --- Le gain en forme --------------------------------------------------------------------
func _check_gain() -> void:
	var a0: float = v.stats.get_stat("attaque")
	var d0: float = v.stats.get_stat("defense")
	var base_a: float = float(v.life.base["attaque"])
	var f0: float = v.life.fitness
	await wait_until(func() -> bool: return v._train_time >= 29.0, 40.0)
	check(is_equal_approx(v.stats.get_stat("attaque"), a0), "avant 30 secondes : rien encore")
	await wait_until(func() -> bool: return v.stats.get_stat("attaque") > a0, 5.0)
	check(is_equal_approx(v.stats.get_stat("attaque"), a0 + base_a * 0.01)
		and v.stats.get_stat("defense") >= d0,
		"après 30 secondes en forme : +1 %% d'attaque (%.3f → %.3f) et de défense" % [a0, v.stats.get_stat("attaque")])
	check(v.life.fitness > f0, "sa santé monte un peu (%.2f → %.2f)" % [f0, v.life.fitness])
	check(v.life.fatigue > 4.0, "et l'effort fatigue beaucoup (%.1f %% en 30 s)" % v.life.fatigue)
	check(v._sprite.position.y < 0.0 or v.training_bounce() >= 0.0, "il saute sur place en attendant ses dessins")

# --- Le plafond --------------------------------------------------------------------------
func _check_cap() -> void:
	var life := Life.new(UnitStats.roll("soldat"))
	var b: float = float(life.base["attaque"])
	for i in 40:
		life.train()
	check(is_equal_approx(life.stats.get_stat("attaque"), b * 1.25),
		"40 périodes : plafonné à +25 %% au-dessus de la valeur de départ (%.2f → %.2f)" % [b, life.stats.get_stat("attaque")])

# --- En souffrance -----------------------------------------------------------------------
func _check_suffering() -> void:
	w.life.fatigue = 0.0
	w.health.hp = w.health.max_hp * 0.4
	await frames(2)
	game._deselect_all()
	w.set_selected(true)
	game.train_selection()
	game._deselect_all()
	check(w.is_suffering(), "un villageois blessé s'entraîne quand même")
	var a0: float = w.stats.get_stat("attaque")
	var f0: float = w.life.fitness
	w._train_timer = 29.9
	w._train_time = 29.9
	await frames(10)
	var who: String = ("Cette " if w.female else "Ce ") + w.get_class_label().to_lower()
	check(is_equal_approx(w.stats.get_stat("attaque"), a0), "en souffrance : aucun gain")
	check(w.life.fitness < f0, "sa santé baisse (%.2f → %.2f)" % [f0, w.life.fitness])
	check(game._toasts.find_toast("%s est %s : l'entraînement lui fait du mal" % [who, "blessée" if w.female else "blessé"]) != null,
		"un toast prévient : « %s est blessé : l'entraînement lui fait du mal »" % who)
	var hurt: int = 0
	for i in 100:
		var h := Human.new()
		h.stats = UnitStats.roll("villageois")
		add_child(h)
		h.life.hp_ratio = 0.3
		h.health.hp = h.health.max_hp * 0.3
		h.start_training()
		h._train_timer = 29.99
		var hp: float = h.health.hp
		h._update_training(0.02)
		if h.health.hp < hp:
			hurt += 1
		h.queue_free()
	check(hurt > 10 and hurt < 55, "et il risque de se blesser : %d fois sur 100 périodes" % hurt)
	w.stop()
	w.health.hp = w.health.max_hp

# --- L'interruption --------------------------------------------------------------------
func _check_interrupt() -> void:
	v.start_training()
	v.order_move(v.position + Vector2(80, 40))
	check(not v.is_training(), "un autre ordre l'arrête")
	v.stop()
	v.start_training()
	var boar: Boar = game.spawn_test_boar()
	await frames(1)
	v.take_damage(1.0, boar)
	await frames(1)
	check(not v.is_training(), "une attaque l'arrête (il riposte ou fuit)")
	await wait_until(func() -> bool: return not v.is_training() and v._state != Unit.State.ATTACKING \
		and v._state != Unit.State.FLEEING, 3.0)
	boar.health.kill()
	await wait_until(func() -> bool: return v._state == Unit.State.FREE, 30.0)
	check(not v.is_training(), "le danger passé, il ne reprend pas l'entraînement de lui-même")
