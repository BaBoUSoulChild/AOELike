extends "res://tests/base_test.gd"

## L'archer (#248) : produit à la caserne (50 nourriture et 40 bois), il tire de
## loin sans aller au contact, ne blesse qu'à l'arrivée de la flèche, tire
## par-dessus une digue (pas le soldat), se bat au couteau quand on le
## rejoint, prend l'équipement de la forge, et se sauvegarde.

var base: Vector2i
var dikes: Array[Dike] = []

func run() -> void:
	game._narrator_box.close()
	base = game.TC_TILE + Vector2i(9, -4)
	park_others([])
	_check_sheet()
	await _check_production()
	_clear_area()
	await frames(2)
	await _check_shot()
	await _check_approach()
	await _check_vigilant()
	await _check_knife()
	await _check_dike()
	await _check_building()
	await _check_foe_archer()
	_check_waves()
	await _check_save()

func _at(dx: float, dy: float) -> Vector2:
	return IsoUtils.tile_to_screen(base.x + dx, base.y + dy)

func _clear_area() -> void:
	for n: ResourceNode in game._resource_nodes.duplicate():
		var t: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(n.position)) - base
		if absi(t.x) <= 9 and absi(t.y) <= 9:
			game._resource_nodes.erase(n)
			game._occupied_tiles.erase(t + base)
			n.queue_free()

## Un archer (ou un autre) qui n'attaque que sur ordre.
func _mine(class_id: String, at: Vector2, calm: bool = true) -> Human:
	var h: Human = game._adopt_human(game._make_human(class_id), at)
	h.vigilant = not calm
	return h

## Un pillard immobile, sauf s'il doit se battre.
func _foe(at: Vector2, awake: bool = false, class_id: String = "pillard") -> Human:
	var u: Human = game.spawn_foe(class_id, at)
	u.set_process(awake)
	return u

func _away(units: Array) -> void:
	for u: Variant in units:
		if is_instance_valid(u):
			game._villagers.erase(u)
			game._foes.erase(u)
			game._selected_units.erase(u)
			(u as Node).queue_free()
	await frames(2)

func _metres(a: Unit, b: Node2D) -> float:
	return Echelle.ground_distance(a.position, b.position)

# --- La fiche ------------------------------------------------------------------
func _check_sheet() -> void:
	var archer: Dictionary = UnitStats.class_sheet("archer")
	var soldier: Dictionary = UnitStats.class_sheet("soldat")
	check(BuildingCatalog.producer_of("archer") == "caserne", "la caserne produit l'archer")
	check(UnitStats.production_cost("archer") == {"nourriture": 50, "bois": 40}, "50 nourriture et 40 bois")
	check(int(archer["pv"]) < int(soldier["pv"]) and int(archer["attaque"]) < int(soldier["attaque"]) and float(archer["portee"]) == 18.0,
		"moins de PV et d'attaque qu'un soldat, mais 18 m de portée")
	check(Forge.WEARERS.has("archer"), "la forge l'équipe")
	check(game.SCOUT_CLASSES.has("archer") and LodLayer.HEADS.has("archer"), "les jumelles et la vue de loin le connaissent")

# --- La production -------------------------------------------------------------
func _check_production() -> void:
	var b := game.restore_building("caserne", free_site("caserne", game.TC_TILE + Vector2i(-6, 4)), "bois", true) as Barracks
	game._select_building(b)
	await frames(2)
	var button: Button = game.get_product_button("archer")
	check(button != null and button.visible and button.icon == Archer.PORTRAIT, "« %s », avec son portrait" % (button.text if button else ""))
	game._food = 60
	game._wood = 60
	button.pressed.emit()
	await frames(2)
	check(game._food == 10 and game._wood == 20, "50 nourriture et 40 bois payés")
	var n: int = game._villagers.size()
	Engine.time_scale = 4.0
	await wait_until(func() -> bool: return game._villagers.size() > n, 20.0)
	Engine.time_scale = 1.0
	var a := game._villagers.back() as Archer
	check(a != null, "il sort de la caserne")
	var told: bool = game._narrator.chronicle.any(func(e: Narrator.Entry) -> bool: return e.event == "archer_produit")
	check(told, "le narrateur présente le premier archer")
	game._select_building(null)
	await _away([a])

# --- Le tir --------------------------------------------------------------------
func _check_shot() -> void:
	var a := _mine("archer", _at(0, 0)) as Archer
	var foe: Human = _foe(_at(4, 0))
	var hp: float = foe.health.hp
	var shots: Array[float] = []
	a.loosed.connect(func(_a: Archer) -> void: shots.append(foe.health.hp))
	check(a.attack(foe), "il attaque un pillard à %d m" % roundi(_metres(a, foe)))
	await frames(1)
	check(shots.is_empty(), "il bande d'abord son arc")
	await wait_until(func() -> bool: return not shots.is_empty(), 3.0)
	check(shots.size() == 1 and shots[0] == hp and foe.health.hp == hp, "la flèche part : le pillard n'a encore rien")
	await shot("tir", _at(2, 0), 2.0)
	await wait_until(func() -> bool: return foe.health.hp < hp, 3.0)
	check(foe.health.hp < hp, "elle arrive : −%.1f PV" % (hp - foe.health.hp))
	check(a.position.is_equal_approx(_at(0, 0)), "l'archer n'a pas bougé")
	await _away([a, foe])

func _check_approach() -> void:
	var a := _mine("archer", _at(-4, 0)) as Archer
	var foe: Human = _foe(_at(5, 0))
	a.attack(foe)
	await wait_until(func() -> bool: return foe.is_dead(), 60.0)
	var d: float = _metres(a, foe) if is_instance_valid(foe) else 99.0
	# sa portée est un losange : en mètres, la limite dépend de la direction
	check(d > 14.0 and is_instance_valid(foe) and a._in_reach(foe.position), "hors de portée, il s'approche, s'arrête à %d m et vient à bout du pillard" % roundi(d))
	await _away([a, foe])

func _check_vigilant() -> void:
	var a := _mine("archer", _at(0, 0), false) as Archer
	var foe: Human = _foe(_at(4, 0))
	var hp: float = foe.health.hp
	await wait_until(func() -> bool: return foe.health.hp < hp, 5.0)
	check(foe.health.hp < hp, "vigilant, il tire de lui-même")
	await _away([a, foe])

# --- Au contact ----------------------------------------------------------------
func _check_knife() -> void:
	var a := _mine("archer", _at(0, 0)) as Archer
	var far: Human = _foe(_at(4, 0))
	var near: Human = _foe(_at(0.3, 0.2))
	var shots: Array[int] = []
	a.loosed.connect(func(_a: Archer) -> void: shots.append(1))
	a.attack(far, false)
	a.take_damage(1.0, near)
	check(a.get_attack_target() == near, "frappé au contact, il se retourne contre son agresseur")
	var hp: float = near.health.hp
	await wait_until(func() -> bool: return near.health.hp < hp, 4.0)
	check(shots.is_empty() and near.health.hp < hp and hp - near.health.hp < a.get_attack(),
		"il sort son couteau, sans flèche : −%.1f PV" % (hp - near.health.hp))
	check(a._current_clip() == UnitAnimations.KNIFE, "le dessin est celui du couteau")
	a.attack(far)
	a.take_damage(1.0, near)
	check(a.get_attack_target() == far, "envoyé par le joueur sur une cible, il s'y tient")
	await _away([a, far, near])

# --- Par-dessus la digue --------------------------------------------------------
func _check_dike() -> void:
	# un enclos fermé autour du pillard
	for x in range(2, 7):
		for y in range(-2, 3):
			if x in [2, 6] or absi(y) == 2:
				dikes.append(game.restore_building("digue", base + Vector2i(x, y), "pierre", true) as Dike)
	await frames(3)
	var foe: Human = _foe(_at(4, 0))
	var hp: float = foe.health.hp
	var s: Human = _mine("soldat", _at(-1, 1))
	s.attack(foe)
	Engine.time_scale = 4.0
	await wait_until(func() -> bool: return s.get_attack_target() == null, 20.0)
	await wait_until(func() -> bool: return foe.health.hp < hp, 4.0)
	Engine.time_scale = 1.0
	check(foe.health.hp == hp, "un soldat ne l'atteint pas à travers la digue")
	var a := _mine("archer", _at(0, 0)) as Archer
	check(a.attack(foe), "l'archer le vise")
	await wait_until(func() -> bool: return foe.health.hp < hp, 5.0)
	await shot("digue", _at(2, 0), 1.6)
	check(foe.health.hp < hp and dikes.all(func(d: Dike) -> bool: return d.health.hp == d.health.max_hp),
		"sa flèche passe par-dessus la digue, sans l'abîmer")
	await _away([s, a, foe])
	for d: Dike in dikes:
		game._unregister_building(d)
		d.queue_free()
	dikes.clear()
	await frames(3)

# --- Les bâtiments ---------------------------------------------------------------
func _check_building() -> void:
	var b: Building = game.restore_building("maison", base + Vector2i(4, 0), "bois", true)
	b.faction = Unit.Faction.ENEMY
	var a := _mine("archer", _at(-1, 0)) as Archer
	var hp: float = b.health.hp
	check(a.attack_building(b), "il attaque un bâtiment ennemi")
	await wait_until(func() -> bool: return b.health.hp < hp, 6.0)
	check(b.health.hp < hp and _metres(a, b) > 9.0, "à distance (%d m), et faiblement : −%.1f PV" % [roundi(_metres(a, b)), hp - b.health.hp])
	await _away([a])
	game._unregister_building(b)
	b.queue_free()
	await frames(2)

# --- L'archer ennemi ---------------------------------------------------------------
func _check_foe_archer() -> void:
	var foe := _foe(_at(5, 0), true, "archer") as Archer
	check(foe != null and foe.faction == Unit.Faction.ENEMY, "les pillards ont leurs archers")
	var s: Human = _mine("soldat", _at(0, 0))
	var hp: float = s.health.hp
	foe.attack(s, false)
	await wait_until(func() -> bool: return s.health.hp < hp, 5.0)
	check(s.health.hp < hp, "il blesse un soldat de loin")
	check(s.get_attack_target() == foe, "le soldat riposte et court sur lui")
	Engine.time_scale = 4.0
	await wait_until(func() -> bool: return not is_instance_valid(foe) or foe.is_dead(), 60.0)
	Engine.time_scale = 1.0
	check(not s.is_dead(), "au contact, le soldat a le dessus (%d PV restants)" % roundi(s.health.hp))
	await _away([s, foe])

func _check_waves() -> void:
	var easy: Waves = Waves.make("facile")
	var none: bool = true
	for i in easy.count():
		none = none and not easy.composition(i).has("archer")
	check(none, "jamais d'archer dans les vagues en Facile")
	for level: String in ["normale", "difficile"]:
		var w: Waves = Waves.make(level)
		var first: int = -1
		for i in w.count():
			if first < 0 and w.composition(i).has("archer"):
				first = i
		check(first >= 4, "%s : le premier archer vient avec la vague %d" % [level, first + 1])
	check(Waves.describe({"pillard": 4, "archer": 1, "chevalier": 2}) == "4 pillards, 1 archer et 2 chevaliers", "une vague s'annonce avec ses archers")

# --- La sauvegarde ---------------------------------------------------------------
func _check_save() -> void:
	var a := _mine("archer", _at(0, 0)) as Archer
	var foe: Human = _foe(_at(4, 0))
	a.wear(true, false)
	a.health.hp = 20.0
	a.attack(foe)
	await wait_until(func() -> bool: return a._swing > 0.0, 3.0)  # une flèche en l'air
	var called: String = a.first_name
	SaveGame.delete()
	check(SaveGame.write_data(SaveGame.capture(game)), "la partie s'enregistre, une flèche en l'air")
	game.queue_free()
	await frames(2)
	SaveGame.pending = SaveGame.read()
	await start_game()
	await frames(3)
	var back: Archer = null
	for h: Human in game._villagers:
		if h is Archer and h.first_name == called:
			back = h
	check(back != null and is_equal_approx(back.health.hp, 20.0) and back.sky_weapon, "rechargée : l'archer est là, blessé et armé")
	SaveGame.delete()
