extends "res://tests/base_test.gd"

## Le mode Histoire (demande du PO du 22/12) : la ville posée en dur sur sa
## carte, son armée, ses bateaux et ses récolteurs au travail, puis les dix
## quêtes du premier chapitre jouées l'une après l'autre, jusqu'à la prise de la
## ville ennemie. La suite : test_story_kevin.gd.

func wants_mode() -> String:
	return "histoire"

func wants_landscape() -> bool:
	return true

func wants_berries() -> bool:
	return true

func wants_tree_sizes() -> bool:
	return true

func test_seed() -> int:
	return 0  # celle de resources/histoire.cfg

func test_map_size() -> Vector2i:
	return Vector2i(192, 192)

var guide: StoryGuide
var hero: Hero

func run() -> void:
	guide = game.tutorial as StoryGuide
	check(guide != null and guide.active and guide.visible, "le guide des missions démarre")
	if guide == null:
		return
	_check_town()
	_check_hero()
	await _shots()
	await _check_life()
	await _check_arrival()
	await _check_training()
	await _check_fishing()
	await _check_gold()
	await _check_save()
	await _check_meteor()
	await _check_metal()
	await _check_research()
	await _check_forge()
	await _check_sword()
	await _check_assault()

func _count(type_id: String) -> int:
	var n: int = 0
	for b: Building in game._buildings:
		if b.type_id == type_id and b.is_own() and b.built and not b.is_ruined():
			n += 1
	return n

func _done(step: String) -> bool:
	return guide.current() != step

func _tile(x: int, y: int) -> Vector2:
	return IsoUtils.tile_to_screen(x, y)

func _center(b: Building) -> Vector2:
	return b.position

func _shots() -> void:
	await wait_until(func() -> bool: return false, 3.0 if shots_dir != "" else 0.0)
	await shot("ville", _tile(112, 135), 0.42)
	await shot("maisons", _tile(112, 125), 0.8)
	await shot("armee", _tile(109, 110), 0.7)
	await shot("port", _tile(112, 162), 0.8)
	await shot("ville_ennemie", _center(game.enemy_camp.producers[0]), 0.8)

# --- La ville ------------------------------------------------------------------------
func _check_town() -> void:
	check(game.map_seed == StoryVillage.seed_value(), "la carte est toujours la même (graine %d)" % game.map_seed)
	var wanted: Dictionary = {}
	for e: Array in StoryVillage.value("batiments", []) + StoryVillage.value("ports", []):
		wanted[str(e[0])] = int(wanted.get(str(e[0]), 0)) + 1
	for id: String in wanted:
		check(_count(id) == int(wanted[id]), "%s : %d sur %d" % [id, _count(id), wanted[id]])
	var seen: Dictionary = {}
	var clash: int = 0
	for b: Building in game._buildings:
		for t: Vector2i in b.tiles:
			clash += 1 if seen.has(t) else 0
			seen[t] = true
	check(clash == 0, "aucun bâtiment n'en chevauche un autre")
	check(game._buildings.all(func(b: Building) -> bool: return b.type_id != "maison" or b.build_material == "pierre"),
		"les maisons sont en pierre")
	for id: String in ["soldat", "archer", "chevalier"]:
		check(game.units_of_class(id).size() >= 10, "au moins 10 %ss (%d)" % [id, game.units_of_class(id).size()])
	check(game.population_used() <= game.pop_capacity(), "tout le monde est logé (%d / %d)" % [game.population_used(), game.pop_capacity()])
	var kinds: Array = game.marine.boats.map(func(b: Boat) -> String: return b.class_id)
	check(kinds.count("barque") == 3 and kinds.has("transport") and kinds.has("guerre"), "trois barques, un transport, un navire de guerre")
	check(game.enemy_camp != null and game.enemy_camp.houses.size() == 4 and game.enemy_camp.compositions.is_empty(),
		"la ville ennemie a ses maisons et n'attaque pas")

func _check_life() -> void:
	var before: Dictionary = {"bois": game._wood, "pierre": game._stone, "or": game._gold, "nourriture": game._food}
	Engine.time_scale = 4.0
	var ok: bool = await wait_until(func() -> bool:
		return game._wood > before["bois"] and game._stone > before["pierre"] and game._gold > before["or"] \
			and game._food > before["nourriture"], 90.0)
	Engine.time_scale = 1.0
	check(ok, "la ville récolte d'elle-même bois, pierre, or et nourriture (%d, %d, %d, %d)" % [game._wood - before["bois"],
		game._stone - before["pierre"], game._gold - before["or"], game._food - before["nourriture"]])
	check(game.marine.boats.filter(func(b: Boat) -> bool: return b is FishingBoat and b.job != FishingBoat.Job.NONE).size() == 2,
		"deux barques pêchent, la troisième attend")

# --- Ewen ------------------------------------------------------------------------------
func _check_hero() -> void:
	hero = guide.hero()
	var others: Array = game._villagers.filter(func(h: Human) -> bool: return h is Hero)
	check(guide.puppy() != null and not guide.puppy().is_in_group(Unit.UNIT_GROUP), "son chiot est là, et ne compte pas dans la population")
	check(others.size() == 1 and hero.get_display_name() == "Ewen" and hero.get_class_label() == "Jeune guerrier" and not hero.is_female(),
		"Ewen, jeune guerrier, est seul de son espèce")
	check(LodLayer.head_for(hero) == LodLayer.HERO_HEAD, "on le reconnaît aussi de loin")
	var one: Array[Human] = [hero]
	check(game.off_class(one, "recolter").is_empty() and game.off_class(one, "construire").is_empty(), "il aide à tout sans qu'on lui demande confirmation")
	hero.take_damage(100000.0)
	check(not hero.is_dead() and hero.health.hp == 1.0, "aucun coup ne le tue")
	hero.health.heal(INF)
	_check_strength(1, 60.0, 5.0, "il débute")
	check(guide.steps.size() == 22 and guide.current() == "arrivee", "vingt-deux quêtes, la première est son arrivée")
	for id: String in guide.steps:
		check(Recits.has_section("narrateur.histoire_" + id), "le narrateur raconte la quête « %s »" % id)

func _check_strength(rank: int, pv: float, attack: float, when: String) -> void:
	check(hero.level() == rank and is_equal_approx(hero.health.max_hp, pv) and is_equal_approx(hero.health.hp, pv) and is_equal_approx(hero.stats.get_stat("attaque"), attack),
		"%s : niveau %d, %d PV et %d d'attaque (%d, %d et %.1f)" % [when, rank, pv, attack, hero.level(), hero.health.max_hp, hero.stats.get_stat("attaque")])

func _told_level(rank: int) -> bool:
	return game._toasts._toasts.any(func(t: ToastStack.Toast) -> bool: return t.text.contains("Ewen passe au niveau %d :" % rank))

## La quête suivante commence : Ewen est sélectionné et la flèche montre le but.
func _ready_for(step: String) -> void:
	check(guide.current() == step, "quête « %s »" % step)
	await _greeted_by_hero()
	await _puppy_near()
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and not game.is_gliding(), 25.0), "la vue part vers le but")
	await frames(2)

## Ewen, des pieds à la tête, n'est caché par aucun panneau.
func _hero_clear() -> bool:
	var foot: Vector2 = game.get_canvas_transform() * guide._hero_place()
	return guide._free_on_screen(foot) and guide._free_on_screen(foot - Vector2(0.0, ActionIcons.HEAD * cam.zoom.x))

## Bao a suivi Ewen : il est à ses pieds, et pas dans un mur.
func _puppy_near() -> void:
	var bao: Puppy = guide.puppy()
	check(await wait_until(func() -> bool: return not bao.is_walking() and not bao.is_aboard() \
		and bao.position.distance_to(hero.position) < Puppy.START + Puppy.STEP, 6.0) \
		and not game._buildings.any(func(b: Building) -> bool: return not b.is_walkable() and b.tiles.has(PathGrid._tile_of(bao.position))),
		"Bao est à côté de lui (à %d px, %s)" % [roundi(bao.position.distance_to(hero.position)), bao.clip()])

## La vue se pose de près sur Ewen, qui fait coucou, avant de repartir.
func _greeted_by_hero() -> void:
	var hello: bool = await wait_until(func() -> bool: return hero.is_waving(), 6.0)
	check(hello and cam.zoom.x > 1.0 and _hero_clear() and guide._glide_wait > 0.0,
		"une nouvelle quête : Ewen fait coucou, de près (zoom %.2f)" % cam.zoom.x)

## La vue au loin, « Objectif » la ramène sur le but, à ce moment de la quête.
func _goal_shown(at: Vector2, what: String) -> void:
	game._camera.position = game.clamp_camera(at + Vector2(1500.0, -900.0))
	await frames(2)
	guide.show_button.pressed.emit()
	await wait_until(func() -> bool: return not game.is_gliding(), 5.0)
	await frames(2)
	var off: float = game._camera.position.distance_to(game.clamp_camera(at))
	check(off < 90.0, "« Objectif » montre %s (à %d px)" % [what, roundi(off)])

## Ewen et son but sont tous deux à l'écran, loin des bords.
func _both_shown(at: Vector2, what: String) -> void:
	await wait_until(func() -> bool: return not game.is_gliding() and guide._zoom_to <= 0.0, 6.0)
	var view: Rect2 = game.view_rect(-40.0)
	check(view.has_point(hero.position) and view.has_point(at), "on voit à la fois Ewen et %s (zoom %.2f)" % [what, cam.zoom.x])

func _order_at(node: Node2D) -> void:
	# au doigt, comme au téléphone : l'ordre passe aussi par le clic droit
	game._handle_tap(node.position)
	await frames(2)

# --- Les quêtes ------------------------------------------------------------------------
func _check_arrival() -> void:
	# l'accueil dure un temps réel, quelle que soit la vitesse du jeu
	await wait_until(func() -> bool: return guide._hold <= 0.0, 10.0)
	check(guide._has_hero() and guide.target() == guide._flag, "Ewen est sélectionné, la flèche montre la bannière")
	game._deselect_all()
	check(guide.target() == hero and guide.phase() == StoryGuide.ASK_HERO, "désélectionné : la flèche montre Ewen")
	guide.hero_button.pressed.emit()
	check(guide._has_hero(), "« Où est Ewen ? » le reprend")
	check(await wait_until(func() -> bool: return cam.zoom.x > 1.2, 3.0) and _hero_clear(),
		"la vue se rapproche de lui")
	check(await wait_until(func() -> bool: return cam.zoom.x <= StoryGuide.WIDE_NEAR + 0.01, 8.0), "puis elle recule d'elle-même")
	await _both_shown(guide._flag.position, "la bannière")
	# le joueur zoome : son zoom reste
	cam._apply_zoom(0.35, get_viewport().get_visible_rect().size * 0.5)
	var own: float = cam.zoom.x
	await wait_until(func() -> bool: return false, 1.5)
	check(is_equal_approx(cam.zoom.x, own), "un zoom du joueur est gardé")
	await _goal_shown(guide._flag.position, "la bannière")
	# touchée en haut de son tissu, la bannière envoie Ewen à son pied
	var foot: Vector2 = guide._flag.position
	game._handle_tap(foot - Vector2(0.0, StoryFlag.POLE - 8.0))
	await frames(2)
	check(guide.target() == null and guide.phase() == 1, "il marche : la flèche s'efface")
	await wait_until(func() -> bool: return false, 1.0)
	check(is_equal_approx(cam.zoom.x, own), "même quand la vue le suit")
	var bao: Puppy = guide.puppy()
	check(bao.is_walking() and bao.clip() == &"walk", "Bao, son chiot, trotte derrière lui")
	check(await wait_until(func() -> bool: return Boar.tile_distance(hero.position, foot) < 1.5, 20.0) and not _done("arrivee") \
		and guide._flag.visible, "à une tuile et demie, il n'est pas arrivé : la bannière est toujours là")
	check(await wait_until(func() -> bool: return _done("arrivee"), 20.0) and hero.position.distance_to(foot) < 30.0,
		"il rejoint la bannière, à son pied (à %d px)" % roundi(hero.position.distance_to(foot)))
	check(game.music.current == "quete", "quête réussie : sa musique de victoire")

## Ewen arrêté, Bao saute sur le personnage à moins de deux mètres : 1 % de vie
## par saut, jamais le dernier point ; Ewen parti, il le suit.
func _check_puppy_play() -> void:
	var bao: Puppy = guide.puppy()
	var v: Human = game._villagers.filter(func(h: Human) -> bool: return h.class_id == "soldat" and h != hero and h.can_be_picked())[0]
	var from: Vector2 = v.position
	v.stop()
	v.position = bao.position + IsoUtils.tile_to_screen(1.0, 0.0) - IsoUtils.tile_to_screen(0.0, 0.0)
	await wait_until(func() -> bool: return bao.is_playing(), Puppy.POUNCE_EVERY * 2.0)
	check(not bao.is_playing() or bao._prey != v, "à trois mètres, Bao le laisse tranquille")
	v.position = bao.position + (IsoUtils.tile_to_screen(1.0, 0.0) - IsoUtils.tile_to_screen(0.0, 0.0)) * 0.5
	var hp: float = v.health.hp
	var full: float = v.health.max_hp
	check(await wait_until(func() -> bool: return v.health.hp < hp, 6.0) and bao.is_playing(), "à moins de deux mètres, il lui saute dessus")
	check(is_equal_approx(hp - v.health.hp, full * 0.01), "un saut enlève 1 %% de la vie (%.2f sur %d)" % [hp - v.health.hp, roundi(full)])
	check(not v._moving and v.get_attack_target() == null and not v.is_training(), "il ne s'enfuit pas et ne riposte pas")
	v.health.hp = 1.0 + full * 0.005
	await wait_until(func() -> bool: return v.health.hp <= 1.0, 6.0)
	check(is_equal_approx(v.health.hp, 1.0), "il lui laisse toujours son dernier point de vie")
	for i in 3:
		bao._bite(v)
	check(is_equal_approx(v.health.hp, 1.0) and not v.is_dead(), "même en insistant")
	await wait_until(func() -> bool: return bao.is_playing(), 6.0)
	hero.move_to(hero.position + Vector2(220.0, 0.0))
	await frames(2)
	check(not bao.is_playing(), "Ewen s'éloigne : il arrête aussitôt")
	check(await wait_until(func() -> bool: return not hero._moving and not bao.is_walking(), 10.0) \
		and bao.position.distance_to(hero.position) < Puppy.START + Puppy.STEP, "et le suit")
	v.health.heal(INF)
	v.position = from

func _check_training() -> void:
	await _ready_for("entrainement")
	await _check_puppy_play()
	check(not guide._own_zoom and await wait_until(func() -> bool: return cam.zoom.x <= StoryGuide.WIDE_NEAR + 0.01, 6.0),
		"à la quête suivante, la vue recule de nouveau")
	await _order_at(guide.target())
	check(await wait_until(func() -> bool: return guide.phase() == 1 and guide.target() is Button, 25.0), "arrivé, la flèche montre « S'entraîner »")
	check(guide.target() == game._selection_panel._train and (guide.target() as Button).is_visible_in_tree(), "le bouton est à l'écran")
	await _goal_shown(hero.position, "Ewen, quand il faut toucher sa fiche")
	(guide.target() as Button).pressed.emit()
	await frames(3)
	check(guide._mates.size() >= 5, "les soldats s'entraînent avec lui (%d)" % guide._mates.size())
	await shot("entrainement", hero.position, 1.0)
	var mate: Human = guide._mates[0]
	check(await wait_until(func() -> bool: return _done("entrainement"), 12.0), "l'entraînement se termine")
	check(not mate.is_training() and not hero.is_training(), "chacun s'arrête")

func _check_fishing() -> void:
	await _ready_for("peche")
	_check_strength(2, 70.0, 6.0, "l'entraînement l'a rendu plus fort")
	check(_told_level(2), "une notification le dit")
	await frames(2)
	check(game._selection_panel._class_label.text == "Jeune guerrier · niveau 2", "et sa fiche aussi")
	var boat: Variant = guide.target()
	check(boat is FishingBoat and not (boat as FishingBoat).has_crew(), "la flèche montre la barque vide")
	game._deselect_all()
	await _goal_shown(boat.position, "la barque, même sans Ewen sélectionné")
	guide._select_hero()
	await frames(2)
	# une barque pleine passe devant, sous le doigt
	var busy: Boat = game.marine.boats.filter(func(b: Boat) -> bool: return b is FishingBoat and b.has_crew())[0]
	var at: Vector2 = busy.position
	busy.position = (boat as Boat).position + Vector2(0.0, 2.0)
	check(game.marine.boat_at(boat.position) == busy and game.marine.boat_at(boat.position, true) == boat,
		"pour embarquer, la barque qui a de la place passe d'abord")
	busy.position = at
	# désélectionné en route : « Où est Ewen ? » le reprend, puis la vue
	# repart vers la barque
	game._deselect_all()
	await frames(2)
	guide.hero_button.pressed.emit()
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0 and not game.is_gliding() \
		and game.view_rect(-40.0).has_point(boat.position), 12.0), "la vue repart vers la barque")
	check(guide._has_hero(), "Ewen est sélectionné")
	await _order_at(boat)
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return hero.is_aboard(), 60.0), "Ewen monte à bord")
	Engine.time_scale = 1.0
	await frames(3)
	check(game.marine.selected.has(boat), "la barque est aussitôt sélectionnée")
	await wait_until(func() -> bool: return false, 0.6)
	var bao: Puppy = guide.puppy()
	check(bao.is_aboard() and bao.clip() == &"sit" and bao.position.distance_to(boat.position) < 50.0, "Bao s'assied à la proue")
	var shoal: ResourceNode = guide.target() as ResourceNode
	check(shoal != null and shoal.fish, "la flèche montre un banc")
	await _goal_shown(shoal.position, "le banc de poissons")
	var food: int = game._food
	await _order_at(shoal)
	await _goal_shown(boat.position, "la barque qui pêche")
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return _done("peche"), 120.0), "il pêche et rapporte son poisson")
	Engine.time_scale = 1.0
	check(game._food > food and not hero.is_aboard(), "le poisson est au port, Ewen à terre")

func _check_gold() -> void:
	await _ready_for("or")
	var rock: ResourceNode = guide.target() as ResourceNode
	check(rock != null and rock.resource_type == ResourceNode.Type.GOLD, "la flèche montre un rocher d'or")
	await _goal_shown(rock.position, "le rocher d'or")
	await _order_at(rock)
	check(hero._target_resource == rock, "Ewen y va, sans question")
	Engine.time_scale = 3.0
	await wait_until(func() -> bool: return hero._state == Unit.State.COLLECTING, 60.0)
	await _both_shown(rock.position, "l'or qu'il récolte")
	check(await wait_until(func() -> bool: return _done("or"), 90.0), "il rapporte son or")
	Engine.time_scale = 1.0

## L'histoire enregistrée reprend à la même quête, avec Ewen.
func _check_save() -> void:
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(game)))
	check(int(d.get("histoire", -5)) == guide.index and d["marine"]["bateaux"].size() == 5,
		"la sauvegarde garde la quête en cours et les bateaux")
	var saved: Array = (d["humains"] as Array).filter(func(e: Dictionary) -> bool: return bool(e.get("heros", false)))
	check(saved.size() == 1, "et Ewen")
	var twin: Human = game.restore_human(saved[0])
	check(twin is Hero and twin.first_name == "Ewen" and is_equal_approx(twin.health.max_hp, hero.health.max_hp), "il revient tel quel")
	game._villagers.erase(twin)
	twin.queue_free()
	guide.resume(int(d["histoire"]))
	check(guide.active and guide.current() == "meteorite", "on reprend à la même quête")
	# une partie d'avant la progression : il y avait déjà toute sa force
	hero.grow(8)
	check(hero.level() == 8 and hero.stats.get_stat("attaque") == 14.0, "au huitième niveau, il a toute sa force")
	hero.health.heal(INF)
	guide.resume(int(d["histoire"]))
	_check_strength(2, 70.0, 6.0, "une partie d'avant reprend au niveau de sa quête")
	check(is_equal_approx(float(hero.life.base["pv"]), 70.0), "son apprentissage part de là")

func _check_meteor() -> void:
	var people: int = game._villagers.size()
	await _goal_shown(guide._impact(), "la forêt")
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return _done("meteorite"), 60.0), "les météorites tombent sur la forêt")
	Engine.time_scale = 1.0
	check(game._villagers.size() == people, "personne n'est touché")
	check(cam.position.distance_to(guide._impact()) < 1000.0, "la vue est allée sur la forêt")
	await shot("crateres", guide._impact(), 0.7)
	check(guide._vein() != null, "elles laissent du métal céleste")

func _check_metal() -> void:
	await _ready_for("metal")
	var vein: ResourceNode = guide.target() as ResourceNode
	check(guide._has_hero() and vein != null and vein.resource_type == ResourceNode.Type.METAL, "la flèche montre le métal")
	await _goal_shown(vein.position, "le métal")
	await _order_at(vein)
	await _goal_shown(guide._vein().position, "le métal, Ewen en route")
	Engine.time_scale = 4.0
	check(await wait_until(func() -> bool: return _done("metal"), 180.0), "Ewen le rapporte (%d)" % game._metal)
	Engine.time_scale = 1.0

func _check_research() -> void:
	await _ready_for("recherche")
	var lib: Building = guide.target() as Building
	check(lib is Library, "la flèche montre la bibliothèque")
	await _order_at(lib)
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return hero.is_in_library(), 60.0), "Ewen rejoint les savants")
	check(await wait_until(func() -> bool: return not guide.puppy().is_walking() and guide.puppy().clip() == &"sit", 6.0) and guide.puppy().visible,
		"Bao l'attend assis à la porte")
	Engine.time_scale = 1.0
	await frames(2)
	check(guide.target() == lib, "la flèche montre encore la bibliothèque")
	game._select_building(lib)
	await frames(2)
	check(guide.target() == game._building_panel.get_research_button(), "puis « Recherches… »")
	await _goal_shown(lib.position, "la bibliothèque, quand il faut toucher un bouton")
	game.open_research_panel()
	await frames(2)
	var b: Button = guide.target() as Button
	check(b == game.research_panel.get_button("forge_metal") and b.is_visible_in_tree() and not b.disabled, "puis la forge du métal céleste")
	b.pressed.emit()
	await _goal_shown(lib.position, "la bibliothèque, pendant la recherche")
	Engine.time_scale = 3.0
	var t0: float = game._clock
	check(await wait_until(func() -> bool: return _done("recherche"), 90.0), "elle est découverte en %d s" % roundi(game._clock - t0))
	Engine.time_scale = 1.0
	check(not game.research_panel.visible and not hero.is_in_library(), "le panneau se ferme, Ewen ressort")

func _check_forge() -> void:
	await _ready_for("forge")
	var site: Building = guide.target() as Building
	check(site != null and site.type_id == "forge" and not site.built, "la flèche montre le chantier de la forge")
	check(game._buildings.all(func(b: Building) -> bool:
		return b == site or not site.tiles.any(func(t: Vector2i) -> bool: return b.tiles.has(t))), "la forge n'est sur aucun autre bâtiment")
	await _goal_shown(site.position, "le chantier")
	await _order_at(site)
	check(hero.get_build_target() == site, "Ewen va bâtir")
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return site.contributions.size() >= 2 or site.built, 60.0), "un artisan bâtit avec lui")
	check(await wait_until(func() -> bool: return _done("forge"), 90.0), "la forge est debout")
	Engine.time_scale = 1.0

func _check_sword() -> void:
	await _ready_for("epee")
	var forge: Forge = guide.target() as Forge
	check(forge != null, "la flèche montre la forge")
	game._select_building(forge)
	await frames(2)
	var b: Button = guide.target() as Button
	check(b == game._building_panel.get_forge_button("arme") and not b.disabled, "puis « Forger une arme »")
	await _goal_shown(forge.position, "la forge, quand il faut toucher un bouton")
	b.pressed.emit()
	await _goal_shown(forge.position, "la forge, pendant qu'on forge")
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return forge.has_stock(), 90.0), "l'artisan forge l'épée")
	Engine.time_scale = 1.0
	await frames(3)
	check(guide._has_hero() and guide.target() == forge, "Ewen est sélectionné, la flèche montre la forge")
	await _order_at(forge)
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return _done("epee"), 60.0) and hero.sky_weapon, "il porte l'épée du ciel")
	Engine.time_scale = 1.0

func _check_assault() -> void:
	_check_strength(3, 90.0, 8.0, "l'épée en main, il est prêt pour l'assaut")
	await _greeted_by_hero()
	check(await wait_until(func() -> bool: return guide._glide_wait <= 0.0, 25.0), "l'assaut")
	await frames(2)
	check(guide.target() == guide._flag, "la flèche montre la bannière, devant l'armée")
	await _goal_shown(guide._flag.position, "la bannière de l'armée")
	await _order_at(guide._flag)
	Engine.time_scale = 3.0
	check(await wait_until(func() -> bool: return guide._joined, 40.0), "Ewen prend la tête de l'armée")
	Engine.time_scale = 1.0
	await frames(2)
	check(guide.army_button.visible and guide.target() == guide.army_button, "la flèche montre « Prendre l'armée »")
	guide.army_button.pressed.emit()
	check(game._selected_units.size() >= 30 and guide._has_hero(), "toute l'armée est sélectionnée, Ewen compris (%d)" % game._selected_units.size())
	await _goal_shown(guide._next_producer().position, "la caserne ennemie")
	var t0: float = game._clock
	Engine.time_scale = 4.0
	for i in 2:
		if game.enemy_camp.finished:
			break
		game.select_army()
		game.order_siege(guide._next_producer())
		if i == 0:
			check(hero.get_siege_target() != null, "Ewen est de l'assaut")
			# la vue glisse plus vite qu'elle ne recule : on juge une fois le zoom posé
			await wait_until(func() -> bool: return guide._march_last != Vector2.INF and not game.is_gliding() and guide._zoom_to <= 0.0, 20.0)
			check(guide._following and game.view_rect(-40.0).has_point(hero.position), "la vue accompagne Ewen")
		var left: int = game.enemy_camp.producers_left()
		await wait_until(func() -> bool: return game.enemy_camp.producers_left() < left, 400.0)
		if i == 0:
			var stable: Vector2 = guide._next_producer().position
			check(await wait_until(func() -> bool: return cam.position.distance_to(game.clamp_camera(stable)) < 90.0, 60.0)
				and guide.target() == guide._next_producer(), "la caserne tombée, la vue et la flèche vont d'elles-mêmes sur l'écurie")
			await _goal_shown(stable, "l'écurie")
	Engine.time_scale = 1.0
	check(game.enemy_camp.finished, "l'armée abat la caserne et l'écurie en %d s, %d combattants debout" % [roundi(game._clock - t0),
		game._villagers.filter(func(h: Human) -> bool: return h.class_id in Forge.WEARERS).size()])
	check(await wait_until(func() -> bool: return _done("assaut"), 12.0) and guide.current() == "retour" and not game.game_over,
		"l'histoire continue : il faut rentrer")
	check(not hero.is_dead(), "Ewen est debout")
	check(guide.in_scene(), "dans les ruines, une scène commence")
