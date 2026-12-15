extends "res://tests/base_test.gd"

## Étapes de coupe de l'arbre (#44) : entaillé, penché, secousse à chaque
## coup de hache, chute, souche ; le bûcheron donne des coups de hache et
## prévient quand l'arbre tombe.

var _saved_bubbles: Settings.BubbleMode

func run() -> void:
	_saved_bubbles = Settings.bubbles
	Settings.bubbles = Settings.BubbleMode.ALL
	game._narrator_box.close()
	await _check_stages_by_hand()
	await _check_real_harvest()
	Settings.bubbles = _saved_bubbles

# --- Les étapes, une prise de bois à la fois -------------------------------------
func _check_stages_by_hand() -> void:
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, game._town_center.position + Vector2(900.0, 300.0))
	var sprite: Sprite2D = tree._sprite
	var per_take: int = 10
	# après 40, 30, 20, 10, 0 bois (sur 50) : chaque étape dure deux coups (#104)
	var expected: Array[int] = [1, 1, 2, 2, 3]
	var textures: Array[Texture2D] = [ResourceNode.TEX_WOOD_NOTCHED, ResourceNode.TEX_WOOD_NOTCHED,
		ResourceNode.TEX_WOOD_LEANING, ResourceNode.TEX_WOOD_LEANING, ResourceNode.TEX_WOOD_EMPTY]
	var stages: Array[int] = []
	var ok_tex: bool = true
	cam.position = tree.position
	check(tree.initial_quantity() == 50 and tree.cut_stage() == 0 and sprite.texture == ResourceNode.TEX_WOOD,
		"un arbre neuf : 50 bois, intact")

	# 1re prise : il tremble, un peu après le début du coup (l'impact), puis s'arrête
	tree.collect(per_take)
	stages.append(tree.cut_stage())
	ok_tex = ok_tex and sprite.texture == textures[0]
	var still_at_start: bool = is_zero_approx(sprite.position.x)
	var moved: bool = await wait_until(func() -> bool: return absf(sprite.position.x) > 0.5, 0.6)
	var settled: bool = await wait_until(func() -> bool:
		return not tree.is_shaking() and is_zero_approx(sprite.position.x), 1.0)
	check(still_at_start and moved and settled,
		"à chaque coup de hache, l'arbre tremble au moment de l'impact, puis se calme")

	for i in range(1, 4):
		tree.collect(per_take)
		stages.append(tree.cut_stage())
		ok_tex = ok_tex and sprite.texture == textures[i]
		if i == 1:
			await shot("entaille", tree.position, 2.0)
		if i == 2:
			await shot("penche", tree.position, 2.0)
		await wait_until(func() -> bool: return not tree.is_shaking(), 1.0)
	check(stages.slice(0, 4) == expected.slice(0, 4) and ok_tex,
		"entaillé dès le premier coup, penché à la moitié : deux coups chacun (étapes %s)" % [stages])

	# dernier coup : la souche, et le haut qui bascule depuis l'entaille
	tree.collect(per_take)
	stages.append(tree.cut_stage())
	var falling: Sprite2D = tree._falling
	var aligned: bool = falling != null and _same_place(tree, falling)
	check(tree.is_depleted() and tree.cut_stage() == 3 and sprite.texture == ResourceNode.TEX_WOOD_EMPTY
		and tree.is_falling() and falling.texture == ResourceNode.TEX_WOOD_FALLING and aligned,
		"au dernier coup : la souche, et le haut de l'arbre exactement à sa place, prêt à tomber")
	var tipped: bool = await wait_until(func() -> bool:
		return is_instance_valid(falling) and falling.rotation > 0.5, ResourceNode.FALL_TIME)
	if tipped:
		await shot("chute", tree.position, 2.0)
	var gone: bool = await wait_until(func() -> bool: return not tree.is_falling(), ResourceNode.FALL_TIME + 0.5)
	check(tipped and gone and not tree.contains_point(tree.position + Vector2(0.0, -30.0)),
		"il bascule de plus en plus vite, s'efface, et la souche n'est plus ciblable")

## Le haut qui tombe, avant de basculer, recouvre exactement l'arbre penché.
func _same_place(tree: ResourceNode, falling: Sprite2D) -> bool:
	var half: Vector2 = ResourceNode.TEX_WOOD_FALLING.get_size() / 2.0
	for px: Vector2 in [Vector2(30.0, 20.0), Vector2(60.0, 70.0), ResourceNode.FALL_HINGE]:
		var in_tree: Vector2 = (px - half + ResourceNode.OFFSET_WOOD) * ResourceNode.SPRITE_SCALE
		var in_fall: Vector2 = falling.position + (px - half + falling.offset) * falling.scale.x
		if in_tree.distance_to(in_fall) > 0.01:
			return false
	return absf(falling.rotation) < 0.05

# --- Une vraie récolte ------------------------------------------------------------
func _check_real_harvest() -> void:
	var tc: TownCenter = game._town_center
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, tc.position)
	var v: Villager = game._villagers[0]
	for other: Villager in game._villagers:
		if other != v:
			other.stop()
	v.go_collect(tree, tc.get_deposit_position())
	cam.position = tree.position
	var stages: Array[int] = []
	var swung: Array[bool] = [false]
	var toward: Array[bool] = [true]
	var done: bool = await wait_until(func() -> bool:
		var s: int = tree.cut_stage()
		if stages.is_empty() or stages[-1] != s:
			stages.append(s)
		if v._state == Unit.State.COLLECTING and v._current_clip() == UnitAnimations.ATTACK:
			swung[0] = true
			toward[0] = toward[0] and v._strike_dir.dot((tree.position - v.position).normalized()) > 0.9
		return tree.is_depleted(), 90.0)
	var bubble: SpeechBubble = game._bubbles.bubble_of(v)
	var said: bool = bubble != null and bubble.kind == "arbre_tombe"
	check(done and swung[0] and toward[0],
		"le bûcheron donne des coups de hache, tourné vers l'arbre")
	check(stages == [0, 1, 2, 3], "pendant la récolte, l'arbre passe par toutes les étapes (%s)" % [stages])
	check(said, "au dernier coup, le bûcheron prévient (« %s »)" % (bubble.text() if bubble != null else ""))
	await shot("ca_tombe", tree.position, 1.5)
