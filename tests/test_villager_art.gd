extends "res://tests/base_test.gd"

## Dessins de combat du villageois (#40) : coup de hache dans les 8
## directions, garde entre deux coups, recul quand il est touché, chute.

func run() -> void:
	_check_clips()
	await _check_swing_and_guard()
	await _check_death_drawing()

func _check_clips() -> void:
	var v: Villager = game._villagers[0]
	var attack: UnitAnimations.Clip = v.anims.get_clip(UnitAnimations.ATTACK)
	check(attack != null and attack.textures.size() == 8 and attack.frames == 4 and not attack.loop,
		"attaque : 8 directions de 4 images, jouées une fois par coup")
	var sizes_ok: bool = true
	for tex in Villager.ATTACK_TEXTURES:
		sizes_ok = sizes_ok and tex.get_size() == Vector2(64 * 4, 92)
	check(sizes_ok, "chaque bande d'attaque fait 4 images de 64x92, comme la marche")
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
	check(struck and v._sprite.texture == Villager.ATTACK_TEXTURES[v._sector] and v._sprite.hframes == 4
		and v._sprite.frame <= 1, "un coup porté : le dessin d'attaque de sa direction, depuis le début")
	await shot("attaque", v.position, 2.0)
	await wait_until(func() -> bool: return false, 0.6)
	check(v._state == Unit.State.ATTACKING and v._sprite.texture == Villager.ATTACK_TEXTURES[v._sector]
		and v._sprite.frame == 3, "entre deux coups, il reste en garde (dernière image)")
	await shot("garde", v.position, 2.0)
	var again: bool = await wait_until(func() -> bool: return hits[0] >= 2, 3.0)
	await frames(1)
	check(again and v._sprite.frame <= 1, "le coup suivant rejoue le geste depuis la hache levée")
	# coup reçu : recul à l'opposé de l'attaquant
	v.take_damage(1.0, boar)
	await frames(1)
	check(v._sprite.position.dot(v.position - boar.position) > 0.5 and v._sprite.modulate != Color.WHITE,
		"touché, il clignote et recule à l'opposé du sanglier")
	v.stop()
	boar.queue_free()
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
