extends "res://tests/base_test.gd"

## Usure et entretien des bâtiments (#55) : jauge d'entretien, usure selon
## les matériaux et les fondations, coefficient de destruction, bâtiment
## négligé, menace et effondrement, entretien payant, reprise des
## fondations par un artisan.

func run() -> void:
	_check_wear_rates()
	await _check_wear_over_time()
	_check_destruction_factor()
	await _check_neglect_and_crumble()
	await _check_maintenance()
	await _check_no_materials()
	await _check_artisan_maintenance()
	await _check_refound()
	await _check_collapse()
	await _check_town_center_collapse_refunds_queue()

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

## Une maison terminée aussitôt, avec ces fondations.
func _house(quality: float = 0.25, material: String = "bois") -> Building:
	game._wood = 500
	game._stone = 500
	var none: Array[Villager] = []
	var b: Building = game.place_building("maison", _free_tile(), none, material)
	b.add_work(null, b.work_needed, quality)
	return b

func _per_minute(b: Building) -> float:
	return b.wear_per_second() * 60.0 * 100.0

# --- Vitesse d'usure ----------------------------------------------------------------
func _check_wear_rates() -> void:
	var tc: TownCenter = game._town_center
	check(is_equal_approx(tc.foundation_quality, 1.0) and absf(_per_minute(tc) - 1.0) < 0.001,
		"Town Center : fondations parfaites, bois : −1 %% d'entretien par minute (%.3f)" % _per_minute(tc))
	var wood: Building = _house(0.25)
	check(absf(_per_minute(wood) - 2.5) < 0.001,
		"maison en bois bâtie par des villageois (25 %%) : ×2,5, soit −2,5 %% par minute (%.3f)" % _per_minute(wood))
	var perfect: Building = _house(1.0, "pierre")
	# 15 bois et 25 pierre : (15 × 30 % + 25 × 12 %) / 40 = 18,75 % par mois
	check(absf(_per_minute(perfect) - 0.625) < 0.001,
		"maison en pierre (15 bois, 25 pierre) aux fondations parfaites : usure selon la composition, −0,625 %% par minute (%.3f)"
		% _per_minute(perfect))
	var worst: Building = _house(0.0)
	check(absf(worst.foundation_wear_factor() - 3.0) < 0.001, "les pires fondations triplent l'usure")
	check(is_equal_approx(Building.WEAR_PER_MONTH["bois"] * 60.0 / Building.MONTH_SECONDS, 0.01),
		"l'usure suit le calendrier : −30 % par mois de 30 minutes, soit −1 % par minute")
	for b: Building in [wood, perfect, worst]:
		game._unregister_building(b)
		b.queue_free()

func _check_wear_over_time() -> void:
	var b: Building = _house(0.25)
	var site: Building = game.place_building("maison", _free_tile())
	site.wear(600.0)
	check(is_equal_approx(site.upkeep, 1.0), "un chantier ne s'use pas")
	b.wear(60.0)
	check(absf(b.upkeep - 0.975) < 0.0001, "après une minute de jeu : 97,5 %% d'entretien (%.4f)" % b.upkeep)
	var u0: float = b.upkeep
	await wait_until(func() -> bool: return false, 2.0)
	check(b.upkeep < u0, "le temps de jeu l'use, même sans attaque (%.4f)" % b.upkeep)
	game._select_building(b)
	await frames(3)
	var panel: BuildingPanel = game._building_panel
	check(panel.get_value_text("entretien") == "%d %%" % floori(b.upkeep * 100.0)
		and panel.get_value_text("coefficient").begins_with("×1,"),
		"sa fiche montre l'entretien (%s) et le coefficient de destruction (%s)"
		% [panel.get_value_text("entretien"), panel.get_value_text("coefficient")])
	game._select_building(null)
	game.cancel_site(site)
	game._unregister_building(b)
	b.queue_free()

# --- Coefficient de destruction -------------------------------------------------------
func _check_destruction_factor() -> void:
	var b: Building = _house(0.25)
	b.upkeep = 1.0
	check(is_equal_approx(b.destruction_factor(), 1.0), "bien entretenu : ×1")
	b.upkeep = 0.5
	var hp0: float = b.health.hp
	b.take_damage(10.0)
	check(is_equal_approx(b.destruction_factor(), 2.0) and is_equal_approx(hp0 - b.health.hp, 20.0),
		"à 50 %% d'entretien, un coup de 10 en fait 20 (%.1f)" % (hp0 - b.health.hp))
	b.upkeep = 0.0
	check(is_equal_approx(b.destruction_factor(), 3.0), "à 0 % : ×3")
	var site: Building = game.place_building("maison", _free_tile())
	check(is_equal_approx(site.destruction_factor(), 1.0), "un chantier n'a pas de coefficient (×1)")
	game.cancel_site(site)
	game._unregister_building(b)
	b.queue_free()

# --- Négligé, menace ----------------------------------------------------------------
func _check_neglect_and_crumble() -> void:
	var b: Building = _house(0.25)
	b.upkeep = 0.51
	b.wear(60.0)
	check(b.is_neglected() and (b._sprite.modulate == Building.NEGLECTED_TINT or b._block.tint == Building.NEGLECTED_TINT),
		"sous 50 %, il a l'air négligé : sa couleur se ternit")
	check(_told("batiment_neglige") != null, "le narrateur explique l'usure et le coefficient")
	b.upkeep = 0.26
	var hp0: float = b.health.hp
	b.wear(60.0)
	check(b.is_crumbling() and game._toasts.find_toast("La maison menace de s'effondrer") != null,
		"sous 25 % : toast d'alerte « La maison menace de s'effondrer »")
	check(_told("menace_effondrement") != null, "le narrateur prévient")
	var hp1: float = b.health.hp
	b.wear(10.0)
	check(hp1 < hp0 and absf((hp1 - b.health.hp) - b.health.max_hp * Building.CRUMBLE_HP_PER_SECOND * 10.0) < 0.01,
		"sous 25 %%, il perd lentement des PV (%.1f en 10 s)" % (hp1 - b.health.hp))
	game._unregister_building(b)
	b.queue_free()

# --- Entretenir ---------------------------------------------------------------------
func _check_maintenance() -> void:
	var b: Building = _house(0.25)
	b.upkeep = 0.4
	b.health.hp = b.health.max_hp
	var v: Villager = game._villagers[0]
	game._deselect_all()
	game._selected_units.append(v)
	game._wood = 50
	game._handle_right_action(b.position)
	check(v.get_maintain_target() == b, "clic droit d'un villageois sur un bâtiment usé : il va l'entretenir")
	var at_work: bool = await wait_until(func() -> bool: return v.is_maintaining(), 15.0)
	check(at_work, "il l'entretient à coups de marteau")
	var u0: float = b.upkeep
	var wood0: int = game._wood
	await wait_until(func() -> bool: return false, 10.05)
	# la maison continue de s'user pendant ce temps (−2,5 % par minute)
	var gained: float = (b.upkeep - u0 + b.wear_per_second() * 10.0) * 100.0
	check(gained > 0.75 and gained < 1.25,
		"un villageois entretient très lentement : environ 0,1 %% par seconde (+%.2f %% en 10 s, usure déduite)" % gained)
	check(game._wood < wood0 or b.upkeep_credit.get("bois", 0.0) > 0.0,
		"l'entretien se paie en bois, d'avance, une unité à la fois (bois %d → %d)" % [wood0, game._wood])
	check(_told("entretien") != null, "le narrateur explique l'entretien et son coût")
	v.stop_maintain()
	game._deselect_all()
	game._unregister_building(b)
	b.queue_free()

func _check_no_materials() -> void:
	var b: Building = _house(0.25)
	b.upkeep = 0.4
	var v: Villager = game._villagers[1]
	game._wood = 0
	v.go_maintain(b)
	var stopped: bool = await wait_until(func() -> bool: return v.get_maintain_target() == null, 15.0)
	check(stopped and game._toasts.find_toast("Plus de bois : l'entretien s'arrête") != null,
		"sans bois, l'entretien s'arrête : « Plus de bois : l'entretien s'arrête »")
	game._unregister_building(b)
	b.queue_free()

func _artisan() -> Villager:
	for v: Villager in game._villagers:
		if v is Artisan and not v.is_dead():
			return v
	var tile: Vector2i = game._find_free_tile_near(game.TC_TILE)
	return game._spawn_villager_at(tile.x, tile.y, "artisan")

func _check_artisan_maintenance() -> void:
	var b: Building = _house(0.25)
	b.upkeep = 0.5
	var a: Villager = _artisan()
	a.position = b.position + Vector2(80.0, 40.0)
	game._wood = 100
	a.go_maintain(b)
	await wait_until(func() -> bool: return a.is_maintaining(), 10.0)
	var u0: float = b.upkeep
	var wood0: int = game._wood
	await wait_until(func() -> bool: return false, 5.05)
	var gained: float = (b.upkeep - u0 + b.wear_per_second() * 5.0) * 100.0
	check(gained > 4.0 and gained < 6.5,
		"un artisan entretient dix fois plus vite : environ 1 %% par seconde (+%.1f %% en 5 s)" % gained)
	var full: bool = await wait_until(func() -> bool: return b.upkeep >= 0.999, 60.0)
	check(full and not a.is_maintaining() and game._toasts.find_toast("La maison est entretenue") != null,
		"à 100 %, il s'arrête : « La maison est entretenue »")
	# 30 bois → 6 bois pour 0 à 100 % ; de 50 à 100 % : 3 bois
	var spent: int = wood0 - game._wood
	check(spent >= 2 and spent <= 4,
		"le prix : 20 %% de ses matériaux pour 0 à 100 %% ; de 50 à 100 %% : environ 3 bois (%d)" % spent)
	game._unregister_building(b)
	b.queue_free()

# --- Reprise des fondations -----------------------------------------------------------
func _check_refound() -> void:
	var b: Building = _house(0.25)
	var a: Villager = _artisan()
	a.stop()
	a.position = b.position + Vector2(100.0, 50.0)
	await frames(2)
	game._select_building(b)
	await frames(3)
	var button: Button = game._building_panel.get_refound_button()
	check(button.visible and button.text.contains("8 bois"),
		"fondations fragiles : la fiche propose « %s » (un quart du prix, 30 bois → 8)" % button.text)
	var villager: Villager = game._villagers[0]
	check(not b.accepts_work(villager), "seul un artisan sait reprendre des fondations")
	game._wood = 100
	button.pressed.emit()
	check(game._wood == 92 and b.refound_pending(), "le bouton paie la reprise (8 bois)")
	check(a.get_build_target() == b, "l'artisan libre le plus proche s'y met")
	var done: bool = await wait_until(func() -> bool: return not b.refound_pending(), 20.0)
	check(done and b.foundation_quality > 0.7,
		"une fois finie, les fondations passent de 25 %% à %d %% (la maîtrise de l'artisan)"
		% roundi(b.foundation_quality * 100.0))
	check(absf(_per_minute(b) - (1.0 + 2.0 * (1.0 - b.foundation_quality))) < 0.01,
		"elle s'use moins vite : −%.2f %% par minute au lieu de −2,5" % _per_minute(b))
	await frames(3)
	check(not game._building_panel.get_refound_button().visible, "plus de bouton de reprise ensuite")
	game._select_building(null)
	game._unregister_building(b)
	b.queue_free()

# --- Effondrement ---------------------------------------------------------------------
func _check_collapse() -> void:
	var b: Building = _house(0.25)
	var near: Villager = game._villagers[0]
	var far: Villager = game._villagers[1]
	near.stop()
	far.stop()
	near.position = b.position + Vector2(70.0, 12.0)
	far.position = b.position + Vector2(400.0, 200.0)
	await frames(2)
	var near_hp: float = near.health.hp
	var far_hp: float = far.health.hp
	var cap0: int = game.pop_capacity()
	b.upkeep = 0.0001
	b.wear(1.0)
	check(b.is_collapsing() and game._toasts.find_toast("La maison va s'effondrer : écartez-vous !") != null,
		"à 0 % : « La maison va s'effondrer : écartez-vous ! »")
	var fell: bool = await wait_until(func() -> bool: return b.is_ruined(), Building.COLLAPSE_WARNING + 1.0)
	check(fell and b.has_collapsed, "quelques secondes plus tard, elle s'effondre et devient une ruine")
	check(is_equal_approx(near_hp - near.health.hp, 20.0) or near.is_dead(),
		"l'effondrement blesse ceux qui sont à moins d'une tuile (−%.0f PV)" % (near_hp - near.health.hp))
	check(is_equal_approx(far.health.hp, far_hp), "ceux qui sont plus loin ne sont pas touchés")
	check(game._toasts.find_toast("La maison s'est effondrée : −5 places") != null and game.pop_capacity() == cap0 - 5,
		"toast « La maison s'est effondrée : −5 places »")
	check(_told("effondrement") != null, "le narrateur raconte l'effondrement")
	await shot("effondrement", b.position, 1.5)

	# maintenu à temps : pas d'effondrement
	var saved: Building = _house(0.25)
	saved.upkeep = 0.0001
	saved.wear(1.0)
	check(saved.is_collapsing(), "un autre bâtiment est sur le point de s'effondrer")
	saved.maintain(0.05)
	await wait_until(func() -> bool: return false, Building.COLLAPSE_WARNING + 0.5)
	check(not saved.is_ruined() and not saved.is_collapsing(), "entretenu à temps, il ne s'effondre pas")
	game._unregister_building(saved)
	saved.queue_free()

func _check_town_center_collapse_refunds_queue() -> void:
	var tc: TownCenter = game._town_center
	game._wood = 100
	game.produce("villageois", tc)
	var wood_after_pay: int = game._wood
	tc.upkeep = 0.0
	tc.collapse()
	await frames(2)
	check(tc.is_ruined() and game._wood == wood_after_pay + 50,
		"un effondrement rembourse la file de production (bois %d → %d)" % [wood_after_pay, game._wood])
	check(game._toasts.find_toast("Le Town Center s'est effondré") != null, "toast « Le Town Center s'est effondré »")

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null
