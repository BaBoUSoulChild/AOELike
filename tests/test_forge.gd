extends "res://tests/base_test.gd"

## La forge (#86) : débloquée par la technique « Forge du métal céleste »
## (#85), un forgeron y entre (clic droit), les pièces se commandent en métal
## céleste et en or, il les forge selon sa force de construction, un soldat ou
## un chevalier vient les prendre (clic droit) et gagne +30 % d'attaque ou de
## défense, avec sa lueur bleutée. La forge détruite laisse sortir le
## forgeron ; la sauvegarde garde tout.

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	game._wood = 5000
	game._gold = 5000
	game._stone = 5000
	game._food = 5000
	game._metal = 100
	await _check_locked()
	var forge: Forge = await _build_forge()
	var smith: Human = await _check_smith(forge)
	await _check_orders(forge, smith)
	var soldier: Human = await _check_equip(forge)
	_check_save(forge, smith, soldier)
	await _check_destroyed(forge, smith)

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

func _villager(near: Vector2i, class_id: String = "") -> Human:
	var t: Vector2i = game._find_free_tile_near(near)
	if class_id == "":
		return game._spawn_villager_at(t.x, t.y)
	return game._spawn_villager_at(t.x, t.y, class_id)

# --- Verrouillée jusqu'à la découverte ----------------------------------------------------------
func _check_locked() -> void:
	check(BuildingCatalog.buildable().has("forge") and BuildingCatalog.required_technique("forge") == "forge_metal"
		and Techniques.unlocks("forge_metal") == "forge" and not Techniques.is_later("forge_metal"),
		"la forge est au catalogue ; la technique « Forge du métal céleste » la débloque (plus « bientôt »)")
	check(BuildingCatalog.cost("forge") == {"bois": 150, "or": 50} and BuildingCatalog.max_hp("forge") == 350
		and BuildingCatalog.footprint_tiles("forge") == 3,
		"elle coûte 150 bois et 50 or, a 350 PV, et tient sur 3 × 3 tuiles")
	game._build_menu.refresh(game.can_afford)
	var b: Button = game._build_menu.get_button("forge")
	check(b != null and b.disabled and b.tooltip_text.contains("Forge du métal céleste"),
		"au menu « Construire », grisée : « Il faut d'abord découvrir « Forge du métal céleste » à la bibliothèque »")
	game.start_placement("forge")
	check(not game.is_placing()
		and game._toasts.find_toast(game.MSG_LOCKED % Techniques.display_name("forge_metal")) != null,
		"on ne peut pas poser son chantier avant la découverte")
	Techniques.discover("outils")
	Techniques.discover("forge_metal")
	game._build_menu.refresh(game.can_afford)
	await frames(1)
	check(not b.disabled and BuildingCatalog.is_unlocked("forge"), "la technique découverte, le bouton s'allume")
	game.start_placement("forge")
	check(game.is_placing(), "et le chantier se pose")
	game.cancel_placement()

func _build_forge() -> Forge:
	var spot: Vector2i = free_site("forge", game.TC_TILE + Vector2i(0, 9))
	var forge := game.place_building("forge", spot) as Forge
	check(forge != null and forge.the_name() == "la forge" and forge.capacity() == 1,
		"« la forge », une place de forgeron")
	forge.add_work(null, forge.work_needed, 0.8)
	game._on_building_completed(forge, null)
	await frames(2)
	check(forge.is_open() and _told("forge_finie") != null, "terminée, elle ouvre ; le narrateur explique la règle")
	await shot("forge", forge.position + Vector2(0.0, -90.0), 0.8)
	return forge

# --- Le forgeron -----------------------------------------------------------------------------------
func _check_smith(forge: Forge) -> Human:
	var near: Vector2i = Vector2i(IsoUtils.screen_to_tile(forge.door()).floor()) + Vector2i(3, 3)
	var pair: Array[Human] = [_villager(near), _villager(near)]
	await frames(2)
	park_others(pair)
	game._deselect_all()
	for v: Human in pair:
		v.set_selected(true)
	var going: Array[Human] = game.order_forge(forge)
	check(going.size() == 1 and going[0].get_workshop_target() == forge and pair[1].get_workshop_target() == null,
		"clic droit avec deux personnages : un seul y va, la forge n'a qu'une place")
	var smith: Human = going[0]
	var inside: bool = await wait_until(func() -> bool: return forge.workers.has(smith), 25.0)
	check(inside and not smith.visible and smith.is_in_forge() and smith.get_forge() == forge,
		"il entre : invisible, au travail à la forge")
	check(_told("forge_entree") != null, "le narrateur l'explique")
	var rate: float = smith.forge_rate()
	check(rate > 0.0 and is_equal_approx(rate, smith.stats.get_stat("construction") * smith.work_efficiency())
		and is_equal_approx(forge.work_rate(), rate),
		"il forge selon sa force de construction (%.2f/s)" % rate)
	check(smith.current_activity() == Life.BUILD, "forger compte comme construire (expérience, fatigue)")
	game._deselect_all()
	pair[1].set_selected(true)
	game.order_forge(forge)
	check(game._toasts.find_toast(game.MSG_NO_SMITH_ROOM) != null,
		"un second forgeron : « Personne ne peut forger : la forge a déjà son forgeron »")
	game._deselect_all()
	return smith

# --- Les commandes ----------------------------------------------------------------------------------
func _check_orders(forge: Forge, smith: Human) -> void:
	game._select_building(forge)
	game._layout_left_panels()
	await frames(1)
	var panel = game._building_panel
	check(panel.get_value_text("forgeron") == "1 / 1" and panel.get_value_text("reserve") == "rien"
		and panel.get_forge_button("arme").visible and panel.get_forge_button("armure").visible
		and panel.get_release_smith_button().visible,
		"sa fiche : « Forgeron 1 / 1 », « Prêt à porter rien », les boutons de commande et « Faire sortir »")
	check(Forge.item_cost("arme") == {"metal": 15, "or": 20} and Forge.item_cost("armure") == {"metal": 20, "or": 30},
		"une arme coûte 15 métal céleste et 20 or ; une armure 20 métal et 30 or")
	var metal: int = game._metal
	var gold: int = game._gold
	panel.get_forge_button("arme").pressed.emit()
	panel.get_forge_button("armure").pressed.emit()
	check(game._metal == metal - 35 and game._gold == gold - 50 and forge.orders == ["arme", "armure"],
		"deux commandes, payées tout de suite : 35 métal céleste et 50 or")
	game._metal = 10
	check(not game.forge_item(forge, "arme") and forge.orders.size() == 2,
		"sans assez de métal céleste, la commande est refusée")
	game._metal = 100
	var work: float = Forge.item_work("arme")
	var half: String = forge.advance(work * 0.5 / maxf(0.01, forge.work_rate()))
	check(half == "" and is_equal_approx(forge.ratio(), 0.5), "le travail avance : la moitié de l'arme")
	# accéléré : le reste de l'arme puis toute l'armure, au rythme du forgeron
	game._forge_tick(work * 0.5 / maxf(0.01, forge.work_rate()) + 0.01)
	game._forge_tick(Forge.item_work("armure") / maxf(0.01, forge.work_rate()) + 0.01)
	var done: bool = int(forge.stock.get("armure", 0)) == 1
	check(done and forge.stock == {"arme": 1, "armure": 1} and forge.orders.is_empty(),
		"le forgeron forge l'arme puis l'armure, qui attendent leur porteur")
	check(game._toasts.find_toast("Forgée : une arme en métal céleste") != null and _told("piece_forgee") != null,
		"« Forgée : une arme en métal céleste », et le narrateur le dit")
	game._layout_left_panels()
	await frames(1)
	check(panel.get_value_text("reserve") == "1 arme et 1 armure", "la fiche : « Prêt à porter 1 arme et 1 armure »")
	game._deselect_all()

# --- S'équiper --------------------------------------------------------------------------------------
func _check_equip(forge: Forge) -> Human:
	var near: Vector2i = Vector2i(IsoUtils.screen_to_tile(forge.door()).floor()) + Vector2i(4, 2)
	var soldier: Human = _villager(near, "soldat")
	var villager: Human = _villager(near)
	await frames(2)
	check(soldier.can_wear_gear() and soldier.lacks_gear() and not villager.can_wear_gear(),
		"soldats et chevaliers portent l'équipement de la forge, pas les villageois")
	var attack: float = soldier.get_attack()
	var defense: float = soldier.get_defense()
	game._deselect_all()
	soldier.set_selected(true)
	game._handle_right_action(forge.position + Vector2(0.0, -60.0))
	check(soldier.get_equip_target() == forge, "clic droit sur la forge : le soldat va chercher ce qui lui manque")
	var ok: bool = await wait_until(func() -> bool: return soldier.sky_weapon and soldier.sky_armor, 25.0)
	check(ok and not forge.has_stock(), "arrivé à la porte, il prend l'arme et l'armure")
	check(is_equal_approx(soldier.get_attack(), attack * 1.3) and is_equal_approx(soldier.get_defense(), defense * 1.3),
		"+30 %% d'attaque (%.1f → %.1f) et +30 %% de défense (%.1f → %.1f)"
		% [attack, soldier.get_attack(), defense, soldier.get_defense()])
	check(soldier._gear_glow != null and soldier._gear_glow.weapon and soldier._gear_glow.armor,
		"une lueur bleutée le signale")
	check(_told("equipe") != null, "le narrateur le dit")
	check(not soldier.lacks_gear() and not soldier.go_equip(forge), "équipé, il n'a plus rien à prendre")
	await shot("soldat_equipe", soldier.position, 1.6)
	var other: Human = _villager(near, "chevalier")
	await frames(2)
	game._deselect_all()
	other.set_selected(true)
	game.order_forge(forge)
	check(game._toasts.find_toast(game.MSG_NO_GEAR) != null and other.get_equip_target() == null,
		"rien en réserve : « Rien à prendre à la forge : forgez d'abord des armes ou des armures »")
	game._deselect_all()
	return soldier

# --- La sauvegarde ----------------------------------------------------------------------------------
func _check_save(forge: Forge, smith: Human, soldier: Human) -> void:
	forge.order("arme")
	forge.forged = 12.0
	forge.stock["armure"] = 2
	var saved: Dictionary = SaveGame.capture(game)
	var smiths: int = 0
	var geared: int = 0
	for e: Dictionary in saved.get("humains", []):
		if e.has("forge"):
			smiths += 1
		if e.get("equipement", [false, false]) == [true, true]:
			geared += 1
	var fd: Dictionary = {}
	for e: Dictionary in saved.get("batiments", []):
		if str(e.get("id", "")) == "forge":
			fd = e.get("forge", {})
	check(smiths == 1 and geared == 1, "la sauvegarde garde le forgeron et l'équipement du soldat")
	var copy := Forge.new()
	copy.load_dict(fd)
	check(copy.orders == ["arme"] and is_equal_approx(copy.forged, 12.0) and int(copy.stock["armure"]) == 2,
		"et la forge : sa commande, son avancement, sa réserve")
	copy.free()
	forge.orders.clear()
	forge.forged = 0.0

# --- La forge détruite ------------------------------------------------------------------------------
func _check_destroyed(forge: Forge, smith: Human) -> void:
	forge.take_damage(forge.health.max_hp * 10.0, null)
	await frames(3)
	check(forge.workers.is_empty() and smith.visible and not smith.is_in_forge(),
		"détruite : son forgeron sort")
	check(game.forges().is_empty(), "une forge en ruine ne forge plus")
