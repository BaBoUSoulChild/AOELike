extends "res://tests/base_test.gd"

## Points de vie, dégâts et mort (#38).

func run() -> void:
	await _check_damage_and_flash()
	await _check_hp_bar()
	await _check_death()
	await _check_town_center_ruin()

func _check_damage_and_flash() -> void:
	var v: Villager = game._villagers[0]
	var max_hp: float = v.stats.get_stat("pv")
	check(v.health.max_hp == max_hp and v.health.hp == max_hp, "un villageois commence avec les PV de sa fiche (%d)" % max_hp)
	var hurt: Array = [0.0]
	v.health.hurt.connect(func(amount: float, _source: Node) -> void: hurt[0] += amount)
	var dealt: float = v.take_damage(5.0)
	await frames(1)
	check(dealt == 5.0 and v.health.hp == max_hp - 5.0 and hurt[0] == 5.0, "un coup de 5 : il perd 5 PV, le signal « touché » part")
	check(v._sprite.modulate != Color.WHITE, "touché : il clignote en rouge")
	await wait_until(func() -> bool: return false, 0.3)
	check(v._sprite.modulate == Color.WHITE, "puis reprend ses couleurs")

func _check_hp_bar() -> void:
	var fresh: Villager = game._villagers[1]
	var hurt: Villager = game._villagers[0]
	game._deselect_all()
	await frames(1)
	check(not fresh._hp_bar.visible and hurt._hp_bar.visible, "barre de vie : cachée s'il est indemne, visible s'il est blessé")
	game._handle_select(fresh.position)
	await frames(1)
	check(fresh._hp_bar.visible, "visible aussi quand on le sélectionne")
	check(is_equal_approx(hurt._hp_bar.ratio, hurt.health.ratio()), "elle montre la part de PV qui reste")
	var offset: Vector2 = hurt._hp_bar.global_position - hurt.global_position
	hurt.move_to(hurt.position + Vector2(160, 40))
	await wait_until(func() -> bool: return not hurt._moving, 5.0)
	var after: Vector2 = hurt._hp_bar.global_position - hurt.global_position
	check(hurt.position.distance_to(hurt._target) < 2.0 and offset == after and offset.y < -40.0,
		"elle suit le villageois, au-dessus de sa tête")
	await shot("barre_de_vie", hurt.position, 2.0)
	game._deselect_all()

func _check_death() -> void:
	var v: Villager = game._villagers[0]
	var other: Villager = game._villagers[1]
	game._handle_select(v.position)
	game._select_all_visible_from(v.position)
	await frames(1)
	var pop_before: int = game._population_total()
	var died: Array = [false]
	v.died.connect(func(_u: Unit) -> void: died[0] = true)
	v.take_damage(1000.0)
	await frames(2)
	check(died[0] and v.is_dead() and v.health.hp == 0.0, "à 0 PV, il meurt")
	check(not game._villagers.has(v) and not game._selected_units.has(v) and game._selected_units.has(other),
		"il quitte la sélection ; les autres restent sélectionnés")
	check(game._population_total() == pop_before - 1 and game._pop_value.text == "%d/%d" % [pop_before - 1, game.pop_capacity()],
		"la population baisse d'un (%s)" % game._pop_value.text)
	# la classe du mort, accordée (#46)
	var toast: ToastStack.Toast = game._toasts.find_toast("Une villageoise est morte" if v.is_female() else "Un villageois est mort")
	check(toast != null and toast.category == ToastStack.Category.ALERT and toast.world_pos == v.position,
		"un toast d'alerte l'annonce, et mène à lui")
	check(not v.hit_test(v.position) and v.take_damage(5.0) == 0.0, "son corps ne se sélectionne pas et ne reçoit plus de coups")
	var h := Human.new()
	h.position = v.position + Vector2(-80, 30)
	game._units_container.add_child(h)
	await frames(1)
	h.take_damage(1000.0)
	await wait_until(func() -> bool: return false, 0.6)
	check(v._sprite.texture == Villager.DEATH_TEXTURE and v._sprite.frame == 3, "il tombe (dessin de chute) et reste allongé")
	check(absf(h._placeholder.rotation) > 1.4, "un humain sans dessin de mort tombe sur le côté")
	await shot("mort", v.position, 2.0)
	h.queue_free()
	check(is_instance_valid(v) and v.is_inside_tree(), "le corps reste au sol")
	Engine.time_scale = 8.0
	var body: WeakRef = weakref(v)
	var gone: bool = await wait_until(func() -> bool: return body.get_ref() == null, Unit.CORPSE_TIME + Unit.CORPSE_FADE + 1.0)
	Engine.time_scale = 1.0
	check(gone, "puis il s'efface au bout de %d secondes" % int(Unit.CORPSE_TIME))
	game._deselect_all()

func _check_town_center_ruin() -> void:
	var tc: TownCenter = game._town_center
	check(tc.health.max_hp == 600.0, "la Maison commune a 600 PV")
	var v: Villager = game._villagers[0]
	v._carry_amount = 20
	v._carry_type = ResourceNode.Type.WOOD
	v.position = tc.position + Vector2(0, 200)
	v.deposit_at(tc.get_deposit_position())
	tc.take_damage(600.0)
	await frames(2)
	check(tc.is_ruined() and game._toasts.find_toast("La Maison commune est détruite") != null,
		"à 0 PV, il devient une ruine ; un toast d'alerte l'annonce")
	game._handle_select(tc.position + Vector2(0, -20))
	game._on_produce_pressed()
	await frames(1)
	check(not game._produce_button.visible and game._toasts.find_toast("La Maison commune est en ruine") != null
		and tc.get_queue_size() == 0, "une ruine ne produit plus de villageois")
	var wood: int = game._wood
	var stopped: bool = await wait_until(func() -> bool: return v._state == Villager.State.FREE, 10.0)
	check(stopped and v.get_carry_amount() == 20 and game._wood == wood, "on n'y dépose plus : le villageois garde sa charge")
	await shot("ruine", tc.position, 1.0)
