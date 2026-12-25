extends "res://tests/base_test.gd"

## Attaque, poursuite, riposte et courage (#39).

var tc: TownCenter

func run() -> void:
	tc = game._town_center
	await _check_pursuit_and_strike()
	await _check_chase_gives_up()
	_check_no_friendly_fire()
	await _check_brave_ripostes()
	await _check_fearful_flees()
	await _check_fearful_obeys_order()
	await _check_click_on_boar()

## Un sanglier immobile (longue pause d'errance) à cet endroit. Un autre
## animal (lapin) n'a pas encore de dessin : un rectangle brun.
func _boar_at(pos: Vector2, id: String = "sanglier") -> Animal:
	var b: Animal = Boar.new() if id == "sanglier" else Animal.new()
	b.class_id = id
	b.wander_pause_min = 600.0
	b.wander_pause_max = 600.0
	b.position = pos
	game._units_container.add_child(b)
	await frames(1)
	return b

func _wait_game(seconds: float) -> void:
	await wait_until(func() -> bool: return false, seconds)

# --- Poursuite, frappe à portée, fin quand la cible meurt -------------------
func _check_pursuit_and_strike() -> void:
	var v: Villager = game._villagers[0]
	v.stats.brave = true
	v.move_to(v.position)
	var boar: Animal = await _boar_at(v.position + Vector2(260, 70))
	var hits: Array = [0]
	boar.health.hurt.connect(func(_a: float, s: Node) -> void: hits[0] += 1 if s == v else 0)
	check(v.attack(boar) and v._state == Villager.State.ATTACKING, "ordre d'attaque sur un sanglier : accepté")
	var struck: bool = await wait_until(func() -> bool: return hits[0] >= 1, 8.0)
	var reach_norm: float = Unit._diamond_norm(boar.position - v.position, v.get_reach())
	check(struck and reach_norm <= 1.05, "il poursuit la cible et frappe une fois à portée")
	var dmg: float = UnitStats.damage(v.get_attack(), boar.get_defense())
	check(is_equal_approx(boar.health.hp, boar.health.max_hp - dmg),
		"un coup retire attaque − défense (%s PV)" % String.num(dmg, 1))
	check(boar.get_attack_target() == v, "le sanglier attaqué charge son attaquant")
	var t: float = 0.0
	while hits[0] < 2 and t < 5.0:
		await get_tree().process_frame
		t += get_process_delta_time()
	check(absf(t - v.get_cadence()) < 0.1, "un coup toutes les %s s (mesuré : %s s)" % [String.num(v.get_cadence(), 2), String.num(t, 2)])
	boar.take_damage(1000.0)
	await frames(2)
	check(v._state == Villager.State.FREE and v.get_attack_target() == null, "la cible meurt : il s'arrête et attend")
	await _wait_game(0.6)
	check(Boar.textures("death").has(boar._sprite.texture) and boar._sprite.frame == Boar.DEATH_FRAMES - 1
		and is_zero_approx(boar._sprite.rotation),
		"le sanglier mort joue son dessin de chute, puis reste couché sur le flanc")

# --- Fin de poursuite : la cible s'éloigne trop ----------------------------
func _check_chase_gives_up() -> void:
	var v: Villager = game._villagers[0]
	var rabbit: Animal = await _boar_at(v.position + Vector2(150, 0), "lapin")
	check(not rabbit.can_attack(), "un lapin n'attaque pas (attaque 0)")
	check(v.attack(rabbit), "ordre d'attaque sur un lapin : accepté")
	await frames(2)
	rabbit.position = v.position + Vector2(1300, 0)
	await frames(2)
	check(v._state == Villager.State.FREE and not v._moving, "la cible s'éloigne au-delà de sa vue : il abandonne")
	rabbit.take_damage(1000.0)

func _check_no_friendly_fire() -> void:
	var v: Villager = game._villagers[0]
	check(not v.attack(game._villagers[1]), "on n'attaque pas ses propres villageois")

# --- Courageux : riposte, puis reprend sa récolte ---------------------------
func _check_brave_ripostes() -> void:
	var v: Villager = game._villagers[1]
	v.stats.brave = true
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, v.position)
	v.go_collect(tree, tc.get_deposit_position())
	Engine.time_scale = 4.0
	await wait_until(func() -> bool: return v._state == Villager.State.COLLECTING, 40.0)
	Engine.time_scale = 1.0
	var boar: Animal = await _boar_at(v.position + Vector2(90, 30))
	game._last_attack_alert = -INF
	boar.attack(v, false)
	var riposte: bool = await wait_until(func() -> bool: return v.get_attack_target() == boar, 5.0)
	check(riposte and not v._attack_ordered, "courageux attaqué : il riposte")
	var alert: ToastStack.Toast = game._toasts.find_toast(game.attacked_text(v))
	check(alert != null and alert.category == ToastStack.Category.ALERT and alert.world_pos.distance_to(v.position) < 40.0,
		"un toast d'alerte « %s » mène à lui" % game.attacked_text(v))
	check(v.stats.brave, "son tempérament ne change pas")
	boar.take_damage(1000.0)
	await frames(2)
	check((v._state == Villager.State.GOING_TO_RES or v._state == Villager.State.COLLECTING) and v._target_resource == tree,
		"l'attaquant mort, il reprend sa récolte sur le même arbre")

# --- Peureux : court s'abriter à la Maison commune, puis reprend sa tâche --------
func _check_fearful_flees() -> void:
	var v: Villager = game._villagers[2]
	v.stats.brave = false
	# on vérifie qu'il s'abrite, pas qu'il survit : selon les coups tirés, le
	# sanglier le tuait parfois en route (échec de la passe lente, 25/12)
	var usual_hp: float = v.health.max_hp
	v.health.max_hp = 10.0 * usual_hp
	v.health.hp = v.health.max_hp
	# l'arbre le plus proche de la Maison commune : la fuite reste courte. La
	# carte change à chaque partie de test ; sur certaines, l'arbre le plus
	# proche du villageois est à plus de 20 m de l'abri, et le sanglier le
	# rattrapait et le tuait en route (échec de la passe lente sur main, 19/12).
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, tc.get_deposit_position())
	v.go_collect(tree, tc.get_deposit_position())
	Engine.time_scale = 4.0
	await wait_until(func() -> bool: return v._state == Villager.State.COLLECTING, 40.0)
	Engine.time_scale = 1.0
	var boar: Animal = await _boar_at(v.position + Vector2(90, 30))
	boar.attack(v, false)
	var fled: bool = await wait_until(func() -> bool: return v._state == Villager.State.FLEEING, 5.0)
	check(fled, "peureux attaqué : il s'enfuit")
	await _wait_game(0.4)
	await shot("fuite", v.position, 1.0)
	var sheltered: bool = await wait_until(func() -> bool: return v.is_sheltered(), 20.0)
	check(sheltered and not v.visible and not v.is_targetable(), "il s'abrite dans la Maison commune : on ne peut plus l'attaquer")
	await frames(2)
	check(boar.get_attack_target() == null, "le sanglier perd sa cible")
	var back: bool = await wait_until(func() -> bool: return v.visible and v._target_resource == tree \
		and (v._state == Villager.State.GOING_TO_RES or v._state == Villager.State.COLLECTING), Unit.CALM_TIME + 8.0)
	check(back, "le danger passé, il ressort et reprend sa récolte")
	check(not v.stats.brave, "il reste peureux")
	boar.take_damage(1000.0)
	v.health.max_hp = usual_hp
	v.health.hp = usual_hp

# --- Un ordre d'attaque est obéi, même par un peureux ----------------------
func _check_fearful_obeys_order() -> void:
	var v: Villager = game._villagers[2]
	v.move_to(v.position)
	var boar: Animal = await _boar_at(v.position + Vector2(120, 40))
	check(v.attack(boar), "ordre d'attaque donné à un peureux : accepté")
	var hurt: bool = await wait_until(func() -> bool: return v.health.is_wounded() and boar.get_attack_target() == v, 8.0)
	await frames(2)
	check(hurt and v._state == Villager.State.ATTACKING and v.get_attack_target() == boar,
		"frappé en retour, il continue d'attaquer au lieu de fuir")
	game._deselect_all()
	v.set_selected(true)
	await frames(1)
	check(game._selection_panel.get_value_text("courage") == ("peureuse" if v.female else "peureux"),
		"son panneau affiche « peureux » (« peureuse » pour une fille)")
	boar.take_damage(1000.0)
	game._deselect_all()

# --- Clic droit sur un sanglier isolé -------------------------------------
func _check_click_on_boar() -> void:
	var v: Villager = game._villagers[1]
	v.move_to(v.position)
	cam.position = v.position
	await frames(1)
	var boar: Animal = game.spawn_test_boar()
	await frames(1)
	boar._pause = 600.0
	check(boar.stats != null and boar.stats.class_id == "sanglier" and boar.faction == Unit.Faction.WILD
		and boar._placeholder == null and boar._sprite.visible, "un sanglier isolé apparaît, avec son dessin")
	game._deselect_all()
	v.set_selected(true)  # lui seul (un autre peut récolter au même arbre)
	game._handle_right_action(boar.position + Vector2(0, -8))
	await frames(1)
	check(v.get_attack_target() == boar and boar._ring.visible and boar._ring.modulate == Unit.MARK_COLOR,
		"clic droit sur le sanglier : le villageois l'attaque, sa cible clignote en rouge")
	await wait_until(func() -> bool: return boar.health.is_wounded(), 8.0)
	await _wait_game(0.6)
	await shot("combat", (v.position + boar.position) / 2.0, 2.0)
	boar.take_damage(1000.0)
	game._deselect_all()
