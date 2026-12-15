extends "res://tests/base_test.gd"

## États de dégâts et réparation des bâtiments (#45) : intact, endommagé,
## en feu, ruine ; réparation lente et payante par les villageois.

var tc: TownCenter
var _saved_bubbles: Settings.BubbleMode

func run() -> void:
	tc = game._town_center
	_saved_bubbles = Settings.bubbles
	Settings.bubbles = Settings.BubbleMode.ALL
	game._narrator_box.close()
	cam.position = tc.position
	_check_thresholds()
	_check_debug_key()
	await _check_damaged()
	await _check_burning()
	await _check_repair_order()
	_check_payment()
	await _check_resume_after_fight()
	await _check_no_wood()
	await _check_finished()
	await _check_ruin()
	Settings.bubbles = _saved_bubbles

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _set_hp(hp: float) -> void:
	tc.take_damage(tc.health.hp - hp)

func _select_only(v: Villager) -> void:
	game._deselect_all()
	v.set_selected(true)

# --- Les seuils -------------------------------------------------------------------
func _check_thresholds() -> void:
	var h := Health.new()
	h.setup(600.0)
	var states: Array[String] = []
	for hp: float in [600.0, 400.0, 396.0, 198.0, 197.0, 1.0]:
		h.hp = hp
		states.append(DamageStates.label(DamageStates.state_for(h)))
	h.take_damage(1000.0)
	states.append(DamageStates.label(DamageStates.state_for(h)))
	h.free()
	check(states == ["intact", "intact", "endommagé", "endommagé", "en feu", "en feu", "ruine"],
		"intact au-dessus de 66 %%, endommagé jusqu'à 33 %%, en feu en dessous, ruine à 0 (%s)" % [states])

# --- Débogage : F4 ----------------------------------------------------------------
func _check_debug_key() -> void:
	var key := InputEventKey.new()
	key.keycode = KEY_F4
	key.pressed = true
	# bien entretenu (#55) : le coefficient de destruction vaut ×1
	tc.upkeep = 1.0
	game._input(key)
	check(is_equal_approx(tc.health.hp, 500.0) and tc.damage_state == DamageStates.State.INTACT
		and tc.get_texture() == TownCenter.TEXTURE,
		"F4 (débogage) : 100 dégâts au Town Center ; à 500 PV, il paraît intact")

# --- Endommagé ----------------------------------------------------------------------
func _check_damaged() -> void:
	_set_hp(390.0)
	await frames(2)
	check(tc.damage_state == DamageStates.State.DAMAGED and tc.get_texture() == TownCenter.TEX_DAMAGED
		and not tc.are_flames_visible(), "à 65 % : endommagé (tuiles arrachées, fissures), sans flammes")
	check(_told("town_center_endommage") != null, "le narrateur explique les dégâts et la réparation")
	await shot("endommage", tc.position, 1.2)

# --- En feu -------------------------------------------------------------------------
func _check_burning() -> void:
	_set_hp(190.0)
	var flames: Flames = tc.get_flames()
	var first: Array[int] = flames.frames_shown()
	await wait_until(func() -> bool: return flames.frames_shown() != first, 1.0)
	check(tc.damage_state == DamageStates.State.BURNING and tc.get_texture() == TownCenter.TEX_BURNING
		and tc.are_flames_visible() and flames.spot_count() == TownCenter.FIRE_SPOTS.size()
		and flames.frames_shown() != first,
		"sous 33 % : en feu, des flammes animées sortent des trous du toit")
	check(game._toasts.find_toast("Le Town Center est en feu") != null and _told("town_center_en_feu") != null,
		"un toast d'alerte et le narrateur préviennent")
	await shot("en_feu", tc.position, 1.2)

# --- Ordre de réparation --------------------------------------------------------------
func _check_repair_order() -> void:
	var v: Villager = game._villagers[0]
	v._carry_amount = 10
	v._carry_type = ResourceNode.Type.WOOD
	game._wood = 2
	game._update_resource_label()
	_select_only(v)
	game._handle_right_action(tc.position + Vector2(0, -60))
	await frames(1)
	check(v._state == Unit.State.GOING_TO_REPAIR and v.get_repair_target() == tc,
		"clic droit d'un villageois sur le Town Center abîmé : il va le réparer")
	var bubble: SpeechBubble = game._bubbles.bubble_of(v)
	check(bubble != null and bubble.kind == "ordre_reparation",
		"il répond à l'ordre (« %s »)" % (bubble.text() if bubble != null else ""))
	var arrived: bool = await wait_until(func() -> bool: return v.is_repairing(), 20.0)
	check(arrived and v.get_carry_amount() == 0 and game._wood == 12,
		"arrivé, il dépose sa charge (+10 bois), puis se met au travail")
	var hp0: float = tc.health.hp
	var swung: Array[bool] = [false]
	await wait_until(func() -> bool:
		if v._current_clip() == UnitAnimations.ATTACK:
			swung[0] = true
		return false, 4.05)
	var gained: float = tc.health.hp - hp0
	check(absf(gained - 2.0) <= 0.51 and swung[0],
		"il répare à coups de marteau, très lentement : 0,5 PV par seconde (+%.1f PV en 4 s)" % gained)
	check(game._wood == 11, "le bois est payé au fur et à mesure : 1 bois d'avance pour 6 PV (bois : %d)" % game._wood)
	var told: Narrator.Entry = _told("reparation")
	# #108 : la vitesse de la règle (0,5), pas celle du villageois (0,45 à 0,55)
	check(told != null and told.text.contains(" 0,5 point de vie") and told.text.contains("100 bois"),
		"le narrateur explique la vitesse (celle de la règle : 0,5 PV/s, ce villageois : %s) et le coût de la réparation"
		% SelectionPanel._decimal(v.repair_rate(), 2))
	await shot("reparation", tc.position, 1.5)

# --- Le prix --------------------------------------------------------------------------
func _check_payment() -> void:
	var v: Villager = game._villagers[0]
	var wood0: int = game._wood
	var credit0: float = tc.repair_credit.get("bois", 0.0)
	var hp0: float = tc.health.hp
	game._on_repair_tick(v, tc, 30.0)
	var paid: float = float(wood0 - game._wood) + credit0 - float(tc.repair_credit.get("bois", 0.0))
	check(is_equal_approx(tc.health.hp - hp0, 30.0) and absf(paid - 5.0) < 0.001,
		"30 PV réparés coûtent 5 bois : la moitié de son coût (200 bois) pour 600 PV")

# --- Une riposte, puis il reprend -------------------------------------------------------
func _check_resume_after_fight() -> void:
	var v: Villager = game._villagers[0]
	v.stats.brave = true
	v.health.max_hp = 1000.0
	v.health.hp = 1000.0
	var boar: Boar = game.spawn_test_boar()
	boar.position = v.position + Vector2(40, 10)
	boar.attack(v, false)
	var fought: bool = await wait_until(func() -> bool: return v.get_attack_target() == boar, 6.0)
	boar.take_damage(1000.0)
	var back: bool = await wait_until(func() -> bool: return v.is_repairing(), 10.0)
	check(fought and back, "attaqué pendant la réparation, un courageux riposte, puis reprend son marteau")

# --- Plus de bois ------------------------------------------------------------------------
func _check_no_wood() -> void:
	var v: Villager = game._villagers[0]
	game._wood = 0
	tc.repair_credit = {}
	game._update_resource_label()
	var stopped: bool = await wait_until(func() -> bool: return v._state == Unit.State.FREE, 3.0)
	check(stopped and game._toasts.find_toast(game.MSG_NO_REPAIR_WOOD) != null
		and _told("reparation_sans_bois") != null,
		"plus de bois : la réparation s'arrête, un toast et le narrateur préviennent")

# --- Réparé -------------------------------------------------------------------------------
func _check_finished() -> void:
	var v: Villager = game._villagers[0]
	game._wood = 300
	game._update_resource_label()
	_select_only(v)
	game._handle_right_action(tc.position + Vector2(0, -60))
	await wait_until(func() -> bool: return v.is_repairing(), 10.0)
	# vers le haut : en feu, puis endommagé
	game._on_repair_tick(v, tc, 300.0 - tc.health.hp + 10.0)
	check(tc.damage_state == DamageStates.State.DAMAGED and not tc.are_flames_visible(),
		"en le réparant, le feu s'éteint : il redevient endommagé")
	game._bubbles.clear()  # la bulle du combat d'avant, encore affichée
	game._on_repair_tick(v, tc, 1000.0)
	await frames(1)
	var bubble: SpeechBubble = game._bubbles.bubble_of(v)
	check(tc.health.hp == tc.health.max_hp and tc.damage_state == DamageStates.State.INTACT
		and tc.get_texture() == TownCenter.TEXTURE and v._state == Unit.State.FREE,
		"remis à neuf : il paraît intact, et le villageois s'arrête")
	check(game._toasts.find_toast("Le Town Center est réparé") != null and bubble != null
		and bubble.kind == "reparation_finie",
		"un toast l'annonce, et le villageois s'en réjouit (« %s »)" % (bubble.text() if bubble != null else ""))
	_select_only(v)
	check(not v.go_repair(tc), "un bâtiment intact ne se répare pas")

# --- Ruine ----------------------------------------------------------------------------------
func _check_ruin() -> void:
	var v: Villager = game._villagers[1]
	tc.take_damage(10000.0)
	await frames(2)
	check(tc.is_ruined() and tc.damage_state == DamageStates.State.RUIN and tc.get_texture() == TownCenter.TEX_RUIN
		and not tc.are_flames_visible(), "à 0 PV : la ruine dessinée, sans flammes")
	check(not tc.contains_point(tc.position + Vector2(0, -80)) and tc.contains_point(tc.position),
		"la ruine est basse : on ne la sélectionne plus par le haut de l'ancien toit")
	_select_only(v)
	var pos0: Vector2 = v.position
	game._handle_right_action(tc.position)
	await frames(2)
	check(not v.go_repair(tc) and v._state == Unit.State.FREE and v.position.distance_to(pos0) < 2.0
		and game._toasts.find_toast(game.MSG_RUIN_NO_REPAIR) != null,
		"une ruine ne se répare pas : clic droit refusé, avec un message")
	await shot("ruine", tc.position, 1.2)
