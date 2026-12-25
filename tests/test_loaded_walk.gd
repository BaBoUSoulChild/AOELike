extends "res://tests/base_test.gd"

## La marche avec une charge (#48) : celui qui rapporte du bois, de l'or, de la
## pierre, du métal, de la viande, des baies ou du poisson marche vraiment, en
## 8 directions, au lieu de glisser sur une image fixe. Arrêté, il se tient de
## face avec sa charge ; les mains vides, il reprend sa marche ordinaire.

const WHO: Array[String] = ["villageois", "artisan", "soldat", "archer"]

func run() -> void:
	game._narrator_box.close()
	cam.position = game._town_center.position
	await _check_clips()
	await _check_walk()
	await _check_haul()

func _person(class_id: String, near: Vector2i) -> Human:
	var t: Vector2i = game._find_free_tile_near(near)
	return game._spawn_villager_at(t.x, t.y, class_id)

func _check_clips() -> void:
	var sound: bool = true
	var moving: bool = true
	for class_id: String in WHO:
		var h: Human = _person(class_id, game.TC_TILE + Vector2i(6, 6))
		for look: Variant in Villager.CARRY_NAMES:
			var clip: UnitAnimations.Clip = h.anims.get_clip(UnitAnimations.walk_with(look))
			if clip == null or clip.textures.size() != 5 or clip.frames != 8 or h.carry_textures.get(look) == null:
				sound = false
				log_line("sans marche chargée : %s %s" % [class_id, look])
				continue
			for t: Texture2D in clip.textures:
				sound = sound and t.get_size() == Vector2(512, 92)
				var im: Image = t.get_image()
				moving = moving and im.get_region(Rect2i(0, 0, 64, 92)).get_data() != im.get_region(Rect2i(128, 0, 64, 92)).get_data()
		h.queue_free()
		game._villagers.erase(h)
	await frames(1)
	check(sound, "villageois, artisan, soldat et archer : une marche pour chacune des sept charges, 5 vues de 8 images")
	check(moving, "les jambes bougent d'une image à l'autre")

func _check_walk() -> void:
	# en terrain dégagé : au pied de la Maison commune, il la contournait
	# parfois, et ne montait plus tout droit
	var start: Vector2i = game.TC_TILE + Vector2i(12, 8)
	var h: Human = _person("villageois", start)
	await frames(2)
	park_others([h])
	h._carry_amount = 10
	h._carry_type = ResourceNode.Type.WOOD
	h._carry_look = ResourceNode.Type.WOOD
	await frames(2)
	check(h._sprite.texture == h.carry_textures[ResourceNode.Type.WOOD] and h._sprite.hframes == 1, "arrêté, il se tient de face avec son bois")
	var wood: UnitAnimations.Clip = h.anims.get_clip(UnitAnimations.walk_with(ResourceNode.Type.WOOD))
	var start: Vector2 = h.position
	h.move_to(h.position + IsoUtils.tile_to_screen(6.0, -6.0))  # vers la droite de l'écran
	var seen: Dictionary = {}
	var going: bool = await wait_until(func() -> bool:
		if h._sprite.texture is AtlasTexture:
			seen[h._sprite.frame] = true
		return seen.size() == 8, 6.0)
	check(going and h._sprite.hframes == 8, "en marche, les huit images défilent")
	check(h._sprite.texture == wood.textures[0] and not h._sprite.flip_h, "vers la droite : la vue de profil")
	await shot("bois", h.position, 1.0)
	h.move_to(h.position + IsoUtils.tile_to_screen(-6.0, 6.0))
	var left: bool = await wait_until(func() -> bool: return h._sprite.texture == wood.textures[0] and h._sprite.flip_h, 4.0)
	check(left, "vers la gauche : la même, retournée")
	h.position = start  # d'où la voie est libre vers le haut
	h.move_to(h.position + IsoUtils.tile_to_screen(-5.0, -5.0))
	var back: bool = await wait_until(func() -> bool: return h._sprite.texture == wood.textures[4], 4.0)
	check(back, "vers le haut : de dos")
	h._carry_amount = 0
	await frames(2)
	check(h.velocity.length() > 1.0 and h._sprite.texture == h.anims.get_clip(UnitAnimations.WALK).textures[6],
		"les mains vides : sa marche ordinaire")
	h.stop()

## Une vraie récolte : il va, coupe, revient chargé en marchant.
func _check_haul() -> void:
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, game._town_center.position)
	var h: Human = _person("villageois", Vector2i(IsoUtils.screen_to_tile(tree.position)) + Vector2i(1, 1))
	await frames(2)
	h.carry_capacity = 2
	h.go_collect(tree, game._town_center.position)
	var walked: bool = await wait_until(func() -> bool: return h._clip_name == UnitAnimations.walk_with(ResourceNode.Type.WOOD), 60.0)
	check(walked and h.get_carry_amount() > 0, "après la coupe, il rapporte son bois en marchant")
