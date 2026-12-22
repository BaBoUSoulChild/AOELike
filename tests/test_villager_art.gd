extends "res://tests/base_test.gd"

## Dessins de combat du villageois (#40) : coup de hache dans les 8
## directions, garde entre deux coups, recul quand il est touché, chute.

func run() -> void:
	_check_clips()
	await _check_swing_and_guard()
	await _check_mining()
	await _check_hammer()
	await _check_food_gestures()
	await _check_metal_load()
	await _check_knight_wave()
	await _check_death_drawing()

func _check_clips() -> void:
	var v: Villager = game._villagers[0]
	var attack: UnitAnimations.Clip = v.anims.get_clip(UnitAnimations.ATTACK)
	check(attack != null and attack.textures.size() == 8 and attack.frames == 6 and not attack.loop,
		"attaque : 8 directions de 6 images, jouées une fois par coup")
	var sizes_ok: bool = true
	for tex in Villager.ATTACK_TEXTURES:
		sizes_ok = sizes_ok and tex.get_size() == Vector2(96 * 6, 92)
	check(sizes_ok, "chaque bande d'attaque fait 6 images de 96x92, la place de l'outil et de sa traînée")
	var death: UnitAnimations.Clip = v.anims.get_clip(UnitAnimations.DEATH)
	check(death != null and death.textures.size() == 1 and death.frames == 4 and not death.loop
		and Villager.DEATH_TEXTURE.get_size() == Vector2(64 * 4, 92),
		"mort : une bande de 4 images de profil, la dernière reste affichée")
	check(not v.anims.has_clip(UnitAnimations.HURT), "coup reçu : pas de dessin, le code fait clignoter et reculer")

## Un sanglier immobile (longue pause d'errance) et costaud, au contact.
func _boar_next_to(v: Villager) -> Animal:
	var b := Animal.new()
	b.class_id = "sanglier"
	b.wander_pause_min = 600.0
	b.wander_pause_max = 600.0
	b.position = v.position + Vector2(44, 10)
	game._units_container.add_child(b)
	await frames(1)
	b.health.setup(1000.0)
	return b

func _check_swing_and_guard() -> void:
	var v: Villager = game._villagers[0]
	v.stats.brave = true
	v.move_to(v.position)
	await frames(1)
	var boar: Animal = await _boar_next_to(v)
	var hits: Array = [0]
	boar.health.hurt.connect(func(_a: float, s: Node) -> void: hits[0] += 1 if s == v else 0)
	v.attack(boar)
	var struck: bool = await wait_until(func() -> bool: return hits[0] >= 1, 3.0)
	await frames(1)
	check(struck and v._sprite.texture == Villager.ATTACK_TEXTURES[v._sector] and v._sprite.hframes == 6
		and v._sprite.frame in [2, 3], "un coup porté : le dessin d'attaque de sa direction, depuis le coup lancé")
	var flashed: bool = await wait_until(func() -> bool: return v._spark != null and v._spark.is_playing(), 0.5)
	check(flashed and v._sprite.frame == 3 and v._spark.texture == HitSpark.TEXTURES[&"axe"]
		and v._spark.global_position.distance_to(v.global_position) < 60.0, "à l'impact, l'éclat scintille au bout de la hache")
	await shot("attaque", v.position, 2.0)
	await wait_until(func() -> bool: return false, 0.6)
	check(v._state == Unit.State.ATTACKING and v._sprite.texture == Villager.ATTACK_TEXTURES[v._sector]
		and v._sprite.frame == 5, "entre deux coups, il reste en garde (dernière image)")
	await shot("garde", v.position, 2.0)
	var wound: bool = await wait_until(func() -> bool: return v._sprite.frame <= 1, 2.0)
	check(wound and hits[0] == 1, "juste avant le coup suivant, il prend son élan, hache levée")
	var again: bool = await wait_until(func() -> bool: return hits[0] >= 2, 3.0)
	await frames(1)
	check(again and v._sprite.frame in [2, 3], "le coup suivant part de la hache levée")
	# coup reçu : recul à l'opposé de l'attaquant
	v.take_damage(1.0, boar)
	await frames(1)
	check(v._sprite.position.dot(v.position - boar.position) > 0.5 and v._sprite.modulate != Color.WHITE,
		"touché, il clignote et recule à l'opposé du sanglier")
	v.stop()
	boar.queue_free()
	await frames(1)

## La pioche (21/12) : un vrai geste sur la pierre, tourné vers elle, et
## l'éclat à chaque coup ; il ne revient pas de face entre deux coups.
func _check_mining() -> void:
	var v: Villager = game._villagers[2]
	var rock: ResourceNode = nearest_resource(ResourceNode.Type.STONE, v.position)
	v.go_collect(rock, game._town_center.get_deposit_position())
	var arrived: bool = await wait_until(func() -> bool: return v._state == Unit.State.COLLECTING, 60.0)
	var seen: Dictionary = {}
	var always: Array[bool] = [true]
	var sparked: Array[bool] = [false]
	await wait_until(func() -> bool:
		if v._state == Unit.State.COLLECTING and v._anim_time > 0.0:
			seen[v._sprite.frame] = true
			always[0] = always[0] and v._clip_name == UnitAnimations.MINE
		sparked[0] = sparked[0] or (v._spark != null and v._spark.is_playing()
			and v._spark.texture == HitSpark.TEXTURES[&"pick"])
		return v._state != Unit.State.COLLECTING, 3.2)
	check(arrived and always[0] and seen.size() == 6 and sparked[0],
		"à la pierre, il donne de vrais coups de pioche, avec leur éclat (images %s)" % [seen.keys()])
	v.stop()

## Le marteau (22/12) : le villageois et le soldat bâtissent au marteau, pas
## à la hache ni à l'épée ; le dernier coup garde son marteau.
func _check_hammer() -> void:
	game._wood = 500
	var v: Villager = game._villagers[2]
	var s: Soldier = Soldier.new()
	s.position = v.position
	game._units_container.add_child(s)
	await frames(1)
	var tile: Vector2i = free_site("maison", Vector2i(IsoUtils.screen_to_tile(v.position)))
	var site: Building = game.place_building("maison", tile)
	for h: Human in [v, s]:
		h.go_build(site)
		await wait_until(func() -> bool: return h.is_building() and h._swing > 0.0, 60.0)
		var hammer: bool = h._current_clip() == UnitAnimations.BUILD
		var lit: bool = await wait_until(func() -> bool: return h._spark != null and h._spark.is_playing() and h._spark.texture == HitSpark.TEXTURES[&"hammer"], 1.5)
		await wait_until(func() -> bool: return h._swing > 0.2, 1.5)
		h.stop_build()
		check(hammer and lit and h._current_clip() == UnitAnimations.BUILD,
			"%s : il bâtit au marteau, jusqu'au bout du dernier coup" % h.class_id)
	s.queue_free()
	await frames(1)

## La nourriture (22/12) : la main aux baies, la faucille au champ, avec leurs
## étincelles ; le chevalier, sans dessin, n'y donne pas de coup d'épée.
func _check_food_gestures() -> void:
	var v: Villager = game._villagers[2]
	var k: Knight = Knight.new()
	game._units_container.add_child(k)
	var bush := ResourceNode.new()
	bush.resource_type = ResourceNode.Type.FOOD
	bush.berries = true
	var field := ResourceNode.new()
	field.resource_type = ResourceNode.Type.FOOD
	field.farm = game._town_center
	var meat := ResourceNode.new()
	meat.resource_type = ResourceNode.Type.FOOD
	for work: Array in [[bush, UnitAnimations.GATHER, &"berry"], [field, UnitAnimations.REAP, &"sickle"],
			[meat, UnitAnimations.BUTCHER, &"knife"]]:
		var res: ResourceNode = work[0]
		v._target_resource = res
		v._gather_type = ResourceNode.Type.FOOD
		v._state = Unit.State.COLLECTING
		check(v._is_striking() and v._work_clip() == work[1], "%s : le villageois a son geste" % work[1])
		v._start_swing(Vector2(40, 0))
		check(v._swing_tool() == work[2] and HitSpark.TEXTURES.has(work[2]) and v._impact_points().size() == 5,
			"%s : et ses étincelles" % work[1])
		v._chop(res)
		check(v._step == Vector2.ZERO, "%s : le corps reste en place, sans va-et-vient" % work[1])
		k._target_resource = res
		k._gather_type = ResourceNode.Type.FOOD
		k._state = Unit.State.COLLECTING
		check(not k._is_striking(), "%s : le chevalier récolte sans coup d'épée" % work[1])
	for h: Human in [v, k]:
		h._swing = 0.0
		h.stop()
	k.queue_free()
	bush.free()
	field.free()
	meat.free()
	await frames(1)

## Le métal céleste porté (22/12) : son panier de blocs bleutés, et non plus
## celui de l'or, pour tous les humains à pied.
func _check_metal_load() -> void:
	var v: Villager = game._villagers[2]
	v._carry_type = ResourceNode.Type.METAL
	v._carry_look = ResourceNode.Type.METAL
	v._carry_amount = 10
	await frames(2)
	check(v._sprite.texture == Villager.TEX_CARRY_METAL, "il porte du métal céleste : son dessin à lui")
	await shot("metal", v.position, 2.5)
	v._carry_amount = 0
	for h: Human in [v, Artisan.new(), Soldier.new(), Witch.new()]:
		var metal: Texture2D = h.carry_textures.get(ResourceNode.Type.METAL)
		check(metal != null and metal != h.carry_textures[ResourceNode.Type.GOLD] and metal.get_size() == Vector2(64, 92),
			"%s : le métal céleste ne se confond pas avec l'or" % h.class_id)
		if h != v:
			h.free()

## Le coucou du chevalier (22/12) : dessiné, en selle, au lieu des petits sauts.
func _check_knight_wave() -> void:
	var k := Knight.new()
	k.position = game._villagers[2].position + Vector2(80, 0)
	game._units_container.add_child(k)
	await frames(1)
	k.wave()
	await frames(2)
	check(k._sprite.texture == Knight.WAVE_TEXTURE and k._sprite.hframes == 4
		and Knight.WAVE_TEXTURE.get_size() == Vector2(96 * 4, 100), "le chevalier fait coucou de la main, en selle")
	check(k._sprite.position == Vector2.ZERO, "sans petits sauts : le cheval reste en place")
	await shot("coucou_chevalier", k.position, 2.5)
	k.wave_left = 0.0
	await frames(2)
	check(k._sprite.texture != Knight.WAVE_TEXTURE, "le coucou fini, il reprend sa pose")
	k.queue_free()
	await frames(1)

func _check_death_drawing() -> void:
	var v: Villager = game._villagers[1]
	v.take_damage(1000.0)
	await frames(2)
	check(v._sprite.texture == Villager.DEATH_TEXTURE and v._sprite.frame <= 1
		and is_zero_approx(v._sprite.rotation), "il meurt : le dessin de chute remplace la bascule du code")
	await wait_until(func() -> bool: return false, 0.7)
	check(v._sprite.frame == 3 and v._sprite.position == Vector2.ZERO and v._sprite.flip_h == v._facing_left,
		"puis le corps reste allongé (dernière image), tourné du côté où il regardait")
	await shot("mort", v.position, 2.0)
