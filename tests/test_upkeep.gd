extends "res://tests/base_test.gd"

## Usure et entretien des bâtiments (#55) : l'entretien baisse avec le temps
## selon les matériaux et les fondations, le coefficient de destruction
## multiplie les dégâts, le bâtiment négligé change d'aspect, menace puis
## s'effondre en blessant ses voisins ; on l'entretient en payant ses
## matériaux, et un artisan peut reprendre ses fondations.

var tc: TownCenter

func wants_wear() -> bool:
	return true

func run() -> void:
	tc = game._town_center
	game._narrator_box.close()
	cam.position = tc.position
	game._wood = 1000
	_check_rules()
	await _check_wear()
	var house: House = await _check_coefficient_and_look()
	await _check_maintenance(house)
	await _check_rework(house)
	await _check_orders(house)
	await _check_threat_and_collapse()
	await _check_refund()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _free_tile() -> Vector2i:
	for r: int in range(2, 12):
		for dx: int in range(-r, r + 1):
			for dy: int in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t: Vector2i = game.TC_TILE + Vector2i(dx, dy)
				if game.can_place("maison", t):
					return t
	return Vector2i(-1, -1)

## Une maison bâtie d'un coup par un villageois : fondations vers 25 %.
func _house() -> House:
	var site: Building = game.place_building("maison", _free_tile())
	game._on_build_tick(game._villagers[0], site, site.work_needed)
	return site as House

# --- Les règles -------------------------------------------------------------------
func _check_rules() -> void:
	check(is_equal_approx(Upkeep.base_per_minute({"bois": 30}), 0.01)
		and is_equal_approx(Upkeep.base_per_minute({"pierre": 50, "or": 10}), 0.004),
		"usure : bois −1 % par minute (−30 % par mois), pierre −0,4 % ; l'or ne s'use pas")
	var mixed: float = Upkeep.base_per_minute({"bois": 15, "pierre": 25})
	check(is_equal_approx(mixed, (15.0 * 0.30 + 25.0 * 0.12) / 40.0 / 30.0),
		"un bâtiment fait des deux s'use selon sa composition (%.2f %% par minute)" % (mixed * 100.0))
	check(is_equal_approx(Upkeep.foundation_factor(1.0), 1.0) and is_equal_approx(Upkeep.foundation_factor(0.0), 3.0)
		and is_equal_approx(Upkeep.foundation_factor(0.25), 2.5),
		"fondations : ×1 parfaites, ×3 les pires, ×2,5 à 25 %")
	check(is_equal_approx(Upkeep.destruction(1.0), 1.0) and is_equal_approx(Upkeep.destruction(0.5), 2.0)
		and is_equal_approx(Upkeep.destruction(0.0), 3.0),
		"coefficient de destruction : ×1 à 100 %, ×2 à 50 %, ×3 à 0 %")
	check(Upkeep.cost_per_unit({"bois": 225, "or": 50}) == {"bois": 45.0},
		"entretien : 20 % des matériaux, hors or (caserne en bois : 4,5 bois par tranche de 10 %)")
	check(Upkeep.collapse_damage(3) == 20.0 and Upkeep.collapse_damage(5) == 30.0 and Upkeep.collapse_damage(6) == 35.0
		and Upkeep.collapse_damage(8) == 40.0,
		"effondrement : 20 à 40 dégâts selon la taille (maison 20, caserne 30, Maison commune 35)")
	check(Upkeep.rework_cost({"bois": 30}) == {"bois": 8}, "reprise des fondations : un quart du prix (30 bois → 8)")

# --- L'usure avec le temps ------------------------------------------------------------
func _check_wear() -> void:
	var u0: float = tc.upkeep
	await wait_until(func() -> bool: return false, 3.0)
	var lost: float = u0 - tc.upkeep
	var expected: float = tc.wear_per_second() * 3.0
	check(tc.wears and lost > expected * 0.6 and lost < expected * 1.6,
		"la Maison commune s'use avec le temps (−%.3f %% en 3 s, fondations parfaites)" % (lost * 100.0))
	var h: House = _house()
	check(h.foundation_quality < 0.35 and is_equal_approx(h.wear_per_second() / tc.wear_per_second(), Upkeep.foundation_factor(h.foundation_quality)),
		"une maison bâtie par un villageois (fondations %d %%) s'use %.1f fois plus vite"
		% [roundi(h.foundation_quality * 100.0), h.wear_per_second() / tc.wear_per_second()])
	h.queue_free()
	game._unregister_building(h)
	await frames(1)

# --- Coefficient de destruction et aspect négligé ----------------------------------------
func _check_coefficient_and_look() -> House:
	var h: House = _house()
	await frames(1)
	h.upkeep = 0.5
	var hp: float = h.health.hp
	h.take_damage(10.0)
	check(is_equal_approx(hp - h.health.hp, 20.0), "à 50 % d'entretien, un coup de 10 en fait 20")
	h.repair(100.0)
	h.upkeep = 0.52
	h.wear(1.0)
	check(h.get_texture() == House.TEXTURE, "au-dessus de 50 % : son dessin habituel")
	h.upkeep = 0.5
	h.wear(1.0)
	check(h.get_texture() == House.TEX_NEGLECTED, "sous 50 % : la maison a l'air négligée (mousse, planches disjointes)")
	await shot("negligee", h.position, 2.0)
	game._select_building(h)
	await frames(2)
	var panel: BuildingPanel = game._building_panel
	check(panel.get_value_text("entretien") == "50 %" and panel.get_value_text("coefficient") == "×2",
		"sa fiche : entretien « %s », dégâts subis « %s »" % [panel.get_value_text("entretien"), panel.get_value_text("coefficient")])
	h.maintain(0.2)
	check(h.get_texture() == House.TEXTURE, "entretenue au-dessus de 50 %, elle retrouve son dessin")
	return h

# --- L'entretien ------------------------------------------------------------------
func _check_maintenance(h: House) -> void:
	var v: Villager = game._villagers[1]
	h.upkeep = 0.5
	check(h.can_be_repaired(), "intacte mais usée : elle s'entretient")
	# décision du PO (16/12, #155) : plus d'entretien au clic droit
	game._deselect_all()
	v.set_selected(true)
	game._on_villager_selected(v)
	game._handle_right_action(h.position)
	check(v.get_repair_target() == null, "clic droit sur la maison intacte mais usée : pas d'entretien (#155)")
	v.stop()
	game._deselect_all()
	park_others([v])
	v.position = h.position + Vector2(0.0, h.get_footprint_half().y + 40.0)
	v.move_to(v.position)
	await frames(2)
	# sans bois : le bouton refuse tout de suite, personne ne part
	var wood_keep: int = game._wood
	game._wood = 0
	h.upkeep_credit = {}
	game._select_building(h)
	await frames(2)
	var button: Button = game._building_panel.get_maintain_button()
	check(button.visible and button.text.begins_with("Entretenir (") and not button.disabled,
		"sa fiche propose « %s »" % button.text)
	button.pressed.emit()
	check(v.get_repair_target() == null and game._toasts.find_toast("Il faut du bois pour entretenir la maison") != null,
		"sans bois : « Il faut du bois pour entretenir la maison », personne ne part")
	game._wood = wood_keep
	button.pressed.emit()
	check(v.get_repair_target() == h, "« Entretenir » : le villageois le plus proche y va")
	await frames(2)
	check(button.disabled and button.text == "Entretien en cours", "le bouton se grise : « Entretien en cours »")
	game._select_building(null)
	var working: bool = await wait_until(func() -> bool: return v.is_repairing(), 10.0)
	var u0: float = h.upkeep
	var wood0: int = game._wood
	await wait_until(func() -> bool: return false, 3.0)
	check(working and h.upkeep > u0, "il remonte l'entretien (+%.2f %% en 3 s, très lentement)" % ((h.upkeep - u0) * 100.0))
	check(game._wood < wood0, "en payant le bois de la maison (%d bois)" % (wood0 - game._wood))
	var told: Narrator.Entry = _told("entretien")
	check(told != null and told.text.contains("s'use avec le temps"), "le narrateur explique l'usure et l'entretien")
	# sans bois, il s'arrête
	game._wood = 0
	h.upkeep_credit = {}
	var stopped: bool = await wait_until(func() -> bool: return not v.is_repairing(), 4.0)
	check(stopped and game._toasts.find_toast("Plus de bois : l'entretien s'arrête") != null,
		"sans bois : « Plus de bois : l'entretien s'arrête »")
	game._wood = 1000
	game._deselect_all()
	# l'artisan, lui, va vite
	# près de la maison : depuis #124, la carte est grande, la marche serait longue
	var tile: Vector2i = game._find_free_tile_near(h.tiles[0])
	var a: Human = game._spawn_villager_at(tile.x, tile.y, "artisan")
	h.upkeep = 0.95
	check(a.go_repair(h), "un artisan aussi entretient")
	var done: bool = await wait_until(func() -> bool: return not h.needs_upkeep(), 30.0)
	check(done and game._toasts.find_toast("La maison est entretenue") != null and is_equal_approx(h.upkeep, 1.0),
		"l'artisan la remet à 100 %% (%.1f %% par minute) : « La maison est entretenue »" % (a.maintain_rate() * 6000.0))

# --- Les ordres de soin (décisions du PO, 16/12, #155) -------------------------------------
func _check_orders(h: House) -> void:
	var v: Villager = game._villagers[1]
	park_others([v])
	v.stop()
	v.position = h.position + Vector2(0.0, h.get_footprint_half().y + 40.0)
	v.move_to(v.position)
	game._deselect_all()
	game._select_building(null)
	await frames(2)
	# blessée, sans bois : le clic droit est refusé tout de suite
	h.upkeep = 1.0
	h.health.hp = h.health.max_hp * 0.5
	h.repair_credit = {}
	var wood_keep: int = game._wood
	game._wood = 0
	v.set_selected(true)
	game._handle_right_action(h.position)
	check(v.get_repair_target() == null and game._toasts.find_toast("Il faut du bois pour réparer la maison") != null,
		"blessée, sans bois : « Il faut du bois pour réparer la maison », personne ne part")
	game._wood = wood_keep
	game._handle_right_action(h.position)
	check(v.get_repair_target() == h, "avec du bois, le clic droit la fait réparer")
	v.stop_repair()
	h.health.hp = h.health.max_hp
	# négligée mais intacte : au doigt, le tap la sélectionne au lieu de l'entretenir
	h.upkeep = 0.4
	game._touch_mode = true
	game._deselect_all()
	v.set_selected(true)
	check(not game.tap_order_makes_sense(h), "au doigt, une maison négligée mais intacte ne donne pas d'ordre : elle se sélectionne")
	game._touch_mode = false
	game._deselect_all()
	# le bouton envoie un artisan d'abord
	var tile: Vector2i = game._find_free_tile_near(h.tiles[0])
	var a: Human = null
	for u: Human in game._villagers:
		if u.class_id == "artisan":
			a = u
	if a == null:
		a = game._spawn_villager_at(tile.x, tile.y, "artisan")
	a.stop()
	a.position = h.position + Vector2(0.0, h.get_footprint_half().y + 200.0)
	a.move_to(a.position)
	await frames(2)
	check(game.maintain_building(h) and a.get_repair_target() == h and v.get_repair_target() == null,
		"« Entretenir » : l'artisan y va, même un peu plus loin que le villageois")
	a.stop_repair()
	h.upkeep = 1.0

# --- La reprise des fondations ---------------------------------------------------------
func _check_rework(h: House) -> void:
	game._deselect_all()
	game._select_building(h)
	await frames(2)
	var button: Button = game._building_panel.get_rework_button()
	check(button.visible and button.text == "Reprendre les fondations (8 bois)",
		"sa fiche propose « %s »" % button.text)
	var q0: float = h.foundation_quality
	var wood0: int = game._wood
	button.pressed.emit()
	check(h.is_reworking() and game._wood == wood0 - 8, "un artisan s'y met ; 8 bois payés")
	var done: bool = await wait_until(func() -> bool: return not h.is_reworking(), 20.0)
	check(done and h.foundation_quality > 0.7 and h.foundation_quality > q0,
		"fondations reprises : %d %% → %d %%" % [roundi(q0 * 100.0), roundi(h.foundation_quality * 100.0)])
	check(game._toasts.find_toast("Fondations reprises : %d %%" % roundi(h.foundation_quality * 100.0)) != null,
		"un toast l'annonce")
	await frames(2)
	check(game._building_panel.get_value_text("fondations") == "solides"
		and game._building_panel._values["fondations"].tooltip_text.begins_with("Fondations à %d %%" % roundi(h.foundation_quality * 100.0)),
		"sa fiche dit « %s », le pourcentage dans l'infobulle (#174)" % game._building_panel.get_value_text("fondations"))
	# plus rien à gagner (#114) : bouton grisé, et rien n'est payé
	check(button.visible and button.disabled and button.text == "Fondations au niveau de vos artisans",
		"fondations au niveau des artisans : bouton grisé, « %s »" % button.text)
	var wood1: int = game._wood
	check(not game.rework_foundations(h) and game._wood == wood1 and not h.is_reworking()
		and game._toasts.find_toast("Vos artisans ne feraient pas mieux (fondations à %d %%)" % roundi(h.foundation_quality * 100.0)) != null,
		"la reprise est refusée, sans rien payer")
	h.foundation_quality = 0.25
	game._building_panel.show_building(h, 0, -1.0)
	check(not button.visible and game._building_panel.get_value_text("fondations") == "simples",
		"fondations de villageois, sans artisan : « simples », et pas de bouton de reprise (#174)")
	var v: Villager = game._villagers[0]
	h.start_rework()
	check(not v.go_build(h), "un villageois ne reprend pas des fondations : c'est le métier de l'artisan")
	h.rework_needed = 0.0
	game._select_building(null)

# --- Menace, puis effondrement -----------------------------------------------------------
func _check_threat_and_collapse() -> void:
	var h: House = _house()
	await frames(1)
	h.upkeep = Upkeep.THREAT_BELOW + 0.0001
	var hp: float = h.health.hp
	await wait_until(func() -> bool: return h.is_threatened(), 5.0)
	await wait_until(func() -> bool: return false, 1.0)
	check(game._toasts.find_toast("La maison menace de s'effondrer") != null and h.health.hp < hp,
		"sous 25 % : « La maison menace de s'effondrer », et elle perd des PV")
	check(_told("menace_effondrement") != null, "le narrateur explique la menace")
	# un villageois au pied de la maison, un autre loin
	var near: Villager = game._villagers[2]
	near.stop()
	near.position = h.position + Vector2(0.0, 40.0)
	var far: Villager = game._villagers[0]
	far.stop()
	var far_hp: float = far.health.hp
	var near_hp: float = near.health.hp
	h.upkeep = 0.0
	var warned: bool = await wait_until(func() -> bool:
		return game._toasts.find_toast("La maison va s'effondrer : écartez-vous !") != null, 3.0)
	check(warned and not h.is_ruined(), "à 0 % : une alerte d'abord, « La maison va s'effondrer : écartez-vous ! »")
	near.position = h.position + Vector2(0.0, 40.0)
	var fell: bool = await wait_until(func() -> bool: return h.is_ruined(), Upkeep.COLLAPSE_WARNING + 3.0)
	check(fell and h.has_collapsed, "quelques secondes plus tard, elle s'effondre et tombe en ruine")
	check(is_equal_approx(near_hp - near.health.hp, 20.0) or near.is_dead(),
		"le villageois à son pied prend 20 dégâts (%.0f)" % (near_hp - near.health.hp))
	check(is_equal_approx(far.health.hp, far_hp), "celui qui est loin n'a rien")
	var told: Narrator.Entry = _told("effondrement")
	check(told != null and told.text.contains("20 points de dégâts"), "le narrateur raconte l'effondrement")
	await shot("effondrement", h.position, 2.0)

# --- La file remboursée --------------------------------------------------------------
func _check_refund() -> void:
	game._food = 500
	game._on_produce_pressed()
	game._on_produce_pressed()
	check(game._food == 400 and tc.get_queue_size() == 2, "deux villageois en file (100 nourriture payés)")
	tc.collapse()
	await frames(1)
	check(tc.is_ruined() and game._food == 500, "la Maison commune s'effondre : sa file est remboursée (500 nourriture)")
