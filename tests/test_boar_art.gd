extends "res://tests/base_test.gd"

## Dessins du sanglier (#41) : 5 directions dessinées, les 3 autres en
## miroir ; repos, marche, attaque, coup reçu, mort et carcasse.

const ACTIVITIES: Dictionary = {
	"idle": Boar.IDLE_FRAMES, "walk": Boar.WALK_FRAMES, "attack": Boar.ATTACK_FRAMES,
	"hurt": Boar.HURT_FRAMES, "death": Boar.DEATH_FRAMES, "carcass": 1, "carcass_eaten": 1,
}

func run() -> void:
	_check_files()
	await _check_in_game()
	await _check_directions()
	await _check_hurt_and_attack()

# --- Les images ---------------------------------------------------------------
func _check_files() -> void:
	var ok: bool = true
	var bad: Array[String] = []
	for activity: String in ACTIVITIES:
		var tex: Array[Texture2D] = Boar.textures(activity)
		for i in tex.size():
			var t: Texture2D = tex[i]
			var want := Vector2i(64 * int(ACTIVITIES[activity]), 48)
			if t == null or Vector2i(t.get_size()) != want:
				ok = false
				bad.append("%s_%s" % [activity, Boar.DIR_NAMES[i]])
	check(ok, "35 bandes d'images : 7 activités × 5 directions, 64 × 48 par image %s" % (str(bad) if not ok else ""))
	var probe := Boar.new()
	var anims: UnitAnimations = probe._make_animations()
	probe.free()
	var clips_ok: bool = true
	for c: StringName in [UnitAnimations.IDLE, UnitAnimations.WALK, UnitAnimations.ATTACK,
			UnitAnimations.HURT, UnitAnimations.DEATH]:
		clips_ok = clips_ok and anims.has_clip(c) and anims.get_clip(c).textures.size() == 5
	check(clips_ok, "repos, marche, attaque, coup reçu et mort : 5 directions chacun")

# --- Dans le jeu --------------------------------------------------------------
func _check_in_game() -> void:
	var boar: Boar = game.spawn_test_boar()
	boar._pause = 600.0
	await frames(2)
	check(boar._placeholder == null and boar._sprite.visible and Boar.textures("idle").has(boar._sprite.texture),
		"un sanglier s'affiche avec son dessin de repos, plus en rectangle")
	var t0: int = boar._sprite.frame
	var breathed: bool = await wait_until(func() -> bool: return boar._sprite.frame != t0, 1.5)
	check(breathed, "au repos, il respire (2 images)")
	var feet: Vector2 = boar._sprite.offset * boar._sprite.scale.y
	check(is_equal_approx(boar._sprite.scale.x, Boar.SPRITE_SCALE) and absf(feet.y + 8.8) < 0.5,
		"le dessin est posé au sol par ses pattes (échelle %s)" % str(Boar.SPRITE_SCALE))
	boar.queue_free()
	await frames(1)

## Il marche dans les 8 directions : 5 dessinées, 3 en miroir.
func _check_directions() -> void:
	var center: Vector2 = game._town_center.position + Vector2(260, 300)
	cam.position = center
	var walk: Array[Texture2D] = Boar.textures("walk")
	var boars: Array[Boar] = []
	for i in 8:
		var b: Boar = game.spawn_test_boar()
		b._pause = 600.0
		var dir := Vector2.RIGHT.rotated(i * PI / 4.0)
		b.position = center + Vector2(dir.x * 150.0, dir.y * 90.0) - dir * 40.0
		b.home = b.position
		b.move_to(b.position + dir * 120.0)
		boars.append(b)
	await wait_until(func() -> bool: return false, 0.35)
	var ok: bool = true
	var seen: Array[String] = []
	for i in 8:
		var b: Boar = boars[i]
		var m: Array = UnitAnimations.MIRROR_5[b._sector]
		var good: bool = b._sprite.texture == walk[m[0]] and b._sprite.flip_h == m[1]
		ok = ok and good
		seen.append("%s%s" % [Boar.DIR_NAMES[m[0]], "*" if m[1] else ""])
	check(ok, "il marche dans 8 directions : 5 dessinées, les autres en miroir (%s)" % ", ".join(seen))
	var flipped: int = boars.filter(func(b: Boar) -> bool: return b._sprite.flip_h).size()
	check(flipped == 3, "trois directions sont retournées (vers la gauche) : %d" % flipped)
	await shot("directions", center, 2.0)
	for b: Boar in boars:
		b.queue_free()
	await frames(1)

## Touché : il recule ; il attaque : sa charge, puis sa garde.
func _check_hurt_and_attack() -> void:
	var v: Villager = game._villagers[0]
	v.move_to(v.position)
	var boar: Boar = game.spawn_test_boar()
	boar._pause = 600.0
	boar.position = v.position + Vector2(160, 40)
	boar.home = boar.position
	await frames(2)
	boar.take_damage(1.0)
	await frames(1)
	check(Boar.textures("hurt").has(boar._sprite.texture), "touché, il joue son coup reçu")
	await wait_until(func() -> bool: return false, 0.3)
	check(Boar.textures("idle").has(boar._sprite.texture), "puis il reprend son repos")
	boar.attack(v, false)
	var struck: bool = await wait_until(func() -> bool:
		return Boar.textures("attack").has(boar._sprite.texture), 6.0)
	check(struck, "il charge : il joue son attaque")
	await shot("attaque", (v.position + boar.position) / 2.0, 2.0)
	var pos: Vector2 = boar.position
	var look: Array = boar.carcass_look()
	boar.take_damage(1000.0)
	await frames(2)
	check(Boar.textures("death").has(boar._sprite.texture), "mort : il joue sa chute")
	var id: int = boar.get_instance_id()
	var gone: bool = await wait_until(func() -> bool: return not is_instance_id_valid(id), 2.0)
	var carcass: ResourceNode = nearest_resource(ResourceNode.Type.FOOD, pos)
	check(gone and carcass != null and carcass.position == pos
		and carcass._sprite.texture == Boar.textures("carcass")[look[0]] and carcass._sprite.flip_h == look[1],
		"sa chute finie, sa carcasse le remplace, couchée comme lui sur le flanc (#52)")
	await shot("mort", pos, 2.5)
