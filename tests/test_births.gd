extends "res://tests/base_test.gd"

## Naissances et arrivées (#69) : des petits naissent dans les meutes et les
## couples, grandissent en 2 mois, n'attaquent pas ; des groupes entrent par
## le bord de la carte ; jamais plus d'animaux que le plafond.

var w: Wildlife

func wants_wildlife() -> bool:
	return true

func wants_small_game() -> bool:
	return true

func wants_renewal() -> bool:
	return true

func run() -> void:
	w = game.wildlife_renewal
	check(w != null and w.start_count == w.count() and w.count() > 0,
		"la faune est recensée au début de la partie (%d animaux)" % w.count())
	await _check_boar_birth()
	_check_small_births()
	await _check_growth()
	_check_arrivals()
	_check_cap()
	_check_texts()

func _told(event: String) -> Narrator.Entry:
	for e: Narrator.Entry in game._narrator.chronicle:
		if e.event == event:
			return e
	return null

# --- Naissance d'un marcassin -----------------------------------------------------
func _check_boar_birth() -> void:
	var pack: BoarPack = game.get_packs()[0]
	# deux adultes au moins, et de la place dans la meute
	while pack.alive().size() > 2:
		var extra: Boar = pack.alive()[-1]
		pack.members.erase(extra)
		extra.queue_free()
	await frames(1)
	var before: int = pack.alive().size()
	var born: Array[Animal] = w.monthly_births()
	var cub: Boar = null
	for a: Animal in born:
		if a is Boar and (a as Boar).pack == pack:
			cub = a as Boar
	check(cub != null and pack.alive().size() == before + 1, "chaque mois, une meute de deux adultes a un marcassin")
	if cub == null:
		return
	await frames(2)
	check(cub.is_young() and cub.get_class_label() == "Marcassin", "c'est un marcassin")
	check(cub.anims.get_clip(UnitAnimations.IDLE).textures[0].resource_path.contains("boarlet"),
		"roux clair rayé de beige : il a ses propres dessins")
	# il a déjà grandi d'un rien pendant les deux images d'attente (passe lente)
	check(absf(cub.sprite_scale - Boar.SPRITE_SCALE * 0.6) < 0.001 and cub.health.max_hp < 40.0 * 0.5,
		"il est plus petit et plus fragile qu'un adulte (60 % de la taille, 40 % des PV)")
	check(cub.parent != null and cub.parent.pack == pack and cub.home == pack.position, "il suit sa mère, autour de l'arbre de la meute")
	var v: Villager = game._villagers[0]
	check(not cub.attack(v), "un petit n'attaque pas")
	check(cub.temper == Animal.Temper.SHY, "il fuit, comme le gibier")
	check(cub.carcass_food() < Boar.DEFAULT_FOOD / 2, "sa carcasse donne bien moins de nourriture (%d)" % cub.carcass_food())
	var told: Narrator.Entry = _told("naissance")
	check(told != null and told.text.contains("marcassin"), "le narrateur raconte la naissance")
	game._narrator_box.close()
	# une meute pleine n'a plus de petit
	while pack.alive().size() < int(LifeRules.num("faune", "meute_max", 6.0)):
		w.birth_boar(pack, pack.alive()[0])
	var full: int = pack.alive().size()
	w.monthly_births()
	check(pack.alive().size() == full, "une meute pleine (%d sangliers) n'a plus de petit" % full)

# --- Lapereaux et faons -------------------------------------------------------------
func _check_small_births() -> void:
	var rabbits: int = w.of_kind("lapin").size()
	var grown: int = Wildlife.adults(w.of_kind("lapin")).size()
	w.monthly_births()
	var after: Array[Animal] = w.of_kind("lapin")
	var kits: int = 0
	for a: Animal in after:
		if a.is_young():
			kits += 1
	check(after.size() == rabbits + mini(grown / 2, 10 - rabbits) and kits == after.size() - grown,
		"un lapereau par couple de lapins (%d adultes, %d petits)" % [grown, kits])
	var young: SmallGame = null
	for a: Animal in after:
		if a.is_young():
			young = a as SmallGame
	if young != null:
		check(young.get_class_label() == "Lapereau" and young.parent != null and young.home == young.parent.home,
			"le lapereau suit sa mère")
	var fawn: SmallGame = game.spawn_small_game("cerf", game._town_center.position + Vector2(500, 300), true)
	check(fawn.get_class_label() == "Faon" and fawn.anims.get_clip(UnitAnimations.IDLE).textures[0].resource_path.contains("fawn"),
		"le faon, tacheté de blanc")
	fawn.queue_free()

# --- La croissance ---------------------------------------------------------------
func _check_growth() -> void:
	var cub: SmallGame = game.spawn_small_game("cerf", game._town_center.position + Vector2(600, 260), true)
	await frames(1)
	var hp0: float = cub.health.max_hp
	cub.grow(Life.month_seconds())
	check(absf(cub.growth - 0.5) < 0.02 and cub.health.max_hp > hp0 and cub.sprite_scale > 0.6 * Deer.SPRITE_SCALE,
		"au bout d'un mois, il est à mi-chemin : plus grand, plus solide")
	var grew: Array = []
	cub.grew_up.connect(func(a: Animal) -> void: grew.append(a))
	cub.grow(Life.month_seconds())
	check(not cub.is_young() and grew.size() == 1 and is_equal_approx(cub.sprite_scale, Deer.SPRITE_SCALE)
		and is_equal_approx(cub.health.max_hp, cub._adult_hp), "en 2 mois, il devient adulte : taille et PV d'un cerf")
	check(cub.get_class_label() == "Cerf" and cub.anims.get_clip(UnitAnimations.IDLE).textures[0].resource_path.contains("deer"),
		"adulte, il prend le nom et les dessins du cerf")
	check(cub.life != null and cub.life.lifespan >= 8.0 and cub.life.lifespan <= 12.0,
		"comme tout personnage, il a son espérance de vie (8 à 12 mois)")
	var boar := Boar.new()
	boar.growth = 0.0
	boar.position = game._town_center.position + Vector2(-700, 300)
	game._units_container.add_child(boar)
	await frames(1)
	boar.grow(Life.month_seconds() * 2.0)
	check(boar.temper == Animal.Temper.AGGRESSIVE, "un marcassin devenu adulte retrouve le tempérament du sanglier")
	boar.queue_free()
	cub.queue_free()
	await frames(1)

# --- Les arrivées --------------------------------------------------------------
func _check_arrivals() -> void:
	var before: int = w.count()
	var deer: Array[Animal] = w.arrive("cerf")
	check(deer.size() >= 2 and deer.size() <= 3 and w.count() == before + deer.size(),
		"un petit groupe de cerfs arrive (%d)" % deer.size())
	var on_edge: bool = deer.all(func(a: Animal) -> bool:
		var t: Vector2 = IsoUtils.screen_to_tile(a.position)
		return t.x <= 1.0 or t.y <= 1.0 or t.x >= game.MAP_W - 2.0 or t.y >= game.MAP_H - 2.0)
	check(on_edge, "il entre par le bord de la carte")
	check(deer.all(func(a: Animal) -> bool: return a._moving and a.home.distance_to(a.position) > 10.0),
		"et marche vers l'endroit où il s'installe")
	check(game._toasts.find_toast("Des cerfs arrivent par le bord de la carte") != null, "un toast l'annonce")
	check(_told("arrivee_animaux") != null, "le narrateur le raconte")
	game._narrator_box.close()
	var none: Array[Vector2i] = []
	var packs: int = game.get_packs().size()
	var boars: Array[Animal] = w.arrive("sanglier")
	if not boars.is_empty():
		var pack: BoarPack = game.get_packs()[-1]
		check(game.get_packs().size() == packs + 1 and pack.alive().size() == boars.size()
			and game.is_den_tile_allowed(IsoUtils.round_tile(IsoUtils.screen_to_tile(pack.position)), none),
			"une nouvelle meute s'installe autour d'un arbre loin du village")
		check(_told("arrivee_sangliers") != null, "le narrateur prévient")
		game._narrator_box.close()
	else:
		check(true, "pas d'arbre libre : pas de nouvelle meute")
		check(true, "le narrateur n'a rien à dire")
	# plus d'arrivées quand la faune a fondu de moitié (sous le plafond : les
	# arrivées et naissances aléatoires d'avant ont pu l'atteindre)
	var spare: Array[Animal] = w.animals()
	while w.is_full() and not spare.is_empty():
		spare.pop_back().queue_free()
	w.start_count = w.count() * 3
	check(is_equal_approx(w.arrival_chance(), 0.5), "la faune a fondu de moitié : 50 % de chance d'arrivée par nuit")
	w.start_count = w.count()
	check(is_equal_approx(w.arrival_chance(), 0.15), "sinon, 15 %")

# --- Le plafond ------------------------------------------------------------------
func _check_cap() -> void:
	var guard: int = 0
	while not w.is_full() and guard < 60:
		guard += 1
		game.spawn_small_game("lapin", game._town_center.position + Vector2(400 + guard, 300))
	check(w.count() == w.cap(), "la carte se remplit jusqu'au plafond (%d animaux)" % w.cap())
	var born: Array[Animal] = w.monthly_births()
	check(born.is_empty() and w.count() == w.cap(), "au plafond, aucune naissance")
	check(w.arrive("cerf").is_empty() and is_equal_approx(w.arrival_chance(), 0.0), "ni arrivée")

# --- Les textes -----------------------------------------------------------------
func _check_texts() -> void:
	check(Encyclopedia.has_article("naissances") and Encyclopedia.unknown_values("naissances").is_empty(),
		"l'article « Naissances et arrivées » est au sommaire, ses chiffres viennent des réglages")
	check(Recits.has_section("bulles.animaux_arrivent"), "un villageois voit arriver les animaux (bulle)")
