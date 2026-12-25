extends "res://tests/base_test.gd"

## Les démarches (#300) : la marche calme, la course (fuite, ordre lointain) et
## la charge vers l'ennemi ; le galop du chevalier. L'entraînement (#299) :
## quatre exercices qui s'enchaînent en 30 secondes, plus doux en souffrance.

const WHO: Array[String] = ["villageois", "artisan", "intellectuel", "soldat", "archer", "sorciere", "chevalier"]

## La souffrance vient avec les jauges.
func wants_gauges() -> bool:
	return true

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	await _check_clips()
	await _check_order()
	await _check_charge()
	await _check_flee()
	await _check_training()

func _person(class_id: String, near: Vector2i) -> Human:
	var t: Vector2i = game._find_free_tile_near(near)
	return game._spawn_villager_at(t.x, t.y, class_id)

func _remove(h: Human) -> void:
	game._villagers.erase(h)
	h.queue_free()

# --- Les dessins ---------------------------------------------------------------------------
func _check_clips() -> void:
	var gaits: bool = true
	var training: bool = true
	for class_id: String in WHO:
		var h: Human = _person(class_id, game.TC_TILE + Vector2i(6, 6))
		for gait: StringName in [UnitAnimations.RUN, UnitAnimations.CHARGE]:
			var clip: UnitAnimations.Clip = h.anims.get_clip(gait)
			gaits = gaits and clip != null and clip.textures.size() == 5 and clip.frames == 8 and clip.loop
			if clip != null:
				for t: Texture2D in clip.textures:
					gaits = gaits and int(t.get_width()) % 8 == 0 and t.get_height() == h.anims.get_clip(UnitAnimations.WALK).textures[0].get_height()
		for e: StringName in UnitAnimations.TRAINING:
			training = training and h.anims.has_clip(e) == (class_id != "chevalier")
		_remove(h)
	await frames(1)
	check(gaits, "les six métiers ont une course et une charge : 5 vues de 8 images")
	check(training, "tous s'entraînent avec leurs quatre exercices, sauf le chevalier, en selle")

# --- L'ordre du joueur ---------------------------------------------------------------------
func _check_order() -> void:
	var h: Human = _person("villageois", Vector2i(4, 24))
	await frames(2)
	park_others([h])
	h.direct_walk = true
	var near: Vector2 = h.position + IsoUtils.tile_to_screen(3.0, 0.0)
	h.order_move(near)
	await frames(3)
	check(h._clip_name == UnitAnimations.WALK, "envoyé à 9 mètres : il marche calmement")
	h.stop()
	var far: Vector2 = h.position + IsoUtils.tile_to_screen(9.0, 0.0)
	h.order_move(far)
	await frames(3)
	check(h._clip_name == UnitAnimations.RUN and h._sprite.hframes == 8, "envoyé à 27 mètres : il part en courant")
	var speed: float = h.velocity.length()
	var walks: bool = await wait_until(func() -> bool: return h._clip_name == UnitAnimations.WALK, 15.0)
	var left: float = Echelle.ground_distance(h.position, h._target)
	check(walks and left <= Unit.RUN_UNTIL_METRES + 0.5 and left > 0.5, "et finit en marchant (à %.1f m du but)" % left)
	check(absf(h.velocity.length() - speed) < speed * 0.05, "seul le dessin change : sa vitesse est la même")
	_remove(h)

# --- L'attaque -------------------------------------------------------------------------------
func _check_charge() -> void:
	var s: Human = _person("soldat", Vector2i(4, 24))
	await frames(2)
	var boar: Boar = game.spawn_test_boar()
	boar.position = s.position + IsoUtils.tile_to_screen(4.0, 0.0)
	await frames(1)
	check(s.attack(boar), "le soldat attaque un sanglier à quatre tuiles")
	await frames(2)
	check(s._clip_name == UnitAnimations.CHARGE, "il charge, l'épée pointée")
	await shot("charge", s.position, 2.0)
	var struck: bool = await wait_until(func() -> bool: return s._clip_name == UnitAnimations.ATTACK, 10.0)
	check(struck, "au contact, il frappe")
	s.stop()
	boar.queue_free()
	_remove(s)
	await frames(1)

# --- La fuite ----------------------------------------------------------------------------------
func _check_flee() -> void:
	var v: Human = _person("villageois", Vector2i(4, 24))
	await frames(2)
	var boar: Boar = game.spawn_test_boar()
	boar.position = v.position + Vector2(40.0, 0.0)
	v._flee(boar)
	await frames(2)
	check(v._clip_name == UnitAnimations.RUN, "il fuit en courant")
	boar.queue_free()
	_remove(v)
	await frames(1)

# --- L'entraînement ------------------------------------------------------------------------
func _check_training() -> void:
	var v: Human = _person("villageois", game.TC_TILE + Vector2i(0, 5))
	await frames(2)
	v.start_training()
	var seen: Array[StringName] = []
	for second: int in 30:
		v._train_time = second + 0.5
		var clip: StringName = v.training_clip()
		if seen.is_empty() or seen[-1] != clip:
			seen.append(clip)
	var t: Array[StringName] = UnitAnimations.TRAINING
	var circuit: Array[StringName] = [t[0], t[1], t[0], t[2], t[3], t[2]]
	check(seen == circuit,
		"en 30 secondes : pas de côté, sauts en étoile, pas de côté, marche, genoux hauts, marche")
	v._train_time = 5.0
	await frames(2)
	check(v._clip_name == t[1] and v._sprite.hframes == 8 and v._sprite.position.y == 0.0, "on le voit faire ses sauts en étoile")
	await shot("entrainement", v.position, 2.0)
	v.life.hp_ratio = 0.3
	v._train_time = 5.0
	check(v.training_clip() == t[0], "en souffrance, il s'en tient aux exercices doux")
	v.stop()
	await frames(2)
	check(v._clip_name == UnitAnimations.IDLE, "un autre ordre l'arrête")
	_remove(v)
	var k: Human = _person("chevalier", game.TC_TILE + Vector2i(0, 5))
	k.start_training()
	k._train_time = 0.2
	check(k.training_bounce() > 0.0, "le chevalier, sans dessin d'exercice, sautille en selle")
	_remove(k)
