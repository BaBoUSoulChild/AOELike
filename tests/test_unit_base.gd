extends "res://tests/base_test.gd"

## Socle commun des personnages (#37) : une unité de test se crée sans
## recopier de code, s'affiche en rectangle de couleur tant qu'elle n'a pas
## de dessin, et reçoit les comportements de sa famille.

func run() -> void:
	_check_family_tree()
	await _check_minimal_human()
	await _check_minimal_animal()
	_check_animation_fallback()

func _check_family_tree() -> void:
	var v: Villager = game._villagers[0]
	check(v is Human and v is Unit, "le villageois est un humain, donc une unité")
	check(v.faction == Unit.Faction.PLAYER, "le villageois est dans le camp du joueur")
	check(v._placeholder == null and v._sprite.visible, "le villageois garde ses dessins (pas de rectangle)")

## Un humain sans dessin : rectangle de couleur, et il sait déjà récolter.
func _check_minimal_human() -> void:
	var tc: TownCenter = game._town_center
	var h := Human.new()
	h.placeholder_color = Color.ORANGE
	h.position = tc.position + Vector2(0, 160)
	game._units_container.add_child(h)
	await frames(2)
	check(h._placeholder != null and h._placeholder.color == Color.ORANGE and not h._sprite.visible,
		"un humain sans dessin s'affiche comme un rectangle de sa couleur")
	check(h.hit_test(h.position + Vector2(0, -20)), "on peut cliquer sur son rectangle")
	var tree: ResourceNode = nearest_resource(ResourceNode.Type.WOOD, h.position)
	var deposited: Array = [0]
	h.collected.connect(func(_type: int, amount: int) -> void: deposited[0] += amount)
	h.go_collect(tree, tc.get_deposit_position())
	Engine.time_scale = 4.0
	var ok: bool = await wait_until(func() -> bool: return deposited[0] > 0, 120.0)
	Engine.time_scale = 1.0
	check(ok, "il récolte et dépose à la Maison commune sans une ligne de code en plus")
	await shot("humain_rectangle", h.position, 2.0)
	h.queue_free()
	await frames(1)

## Un animal sans dessin : rectangle brun, camp sauvage, il erre puis fuit.
func _check_minimal_animal() -> void:
	var tc: TownCenter = game._town_center
	var a := Animal.new()
	a.wander_pause_min = 0.2
	a.wander_pause_max = 0.4
	a.position = tc.position + Vector2(320, 120)
	game._units_container.add_child(a)
	await frames(2)
	var v: Villager = game._villagers[0]
	check(a.faction == Unit.Faction.WILD and a.is_hostile_to(v) and not v.is_hostile_to(game._villagers[1]),
		"un animal est sauvage : ennemi du joueur ; deux villageois sont du même camp")
	check(a._placeholder != null and not a._sprite.visible, "un animal sans dessin s'affiche comme un rectangle brun")
	var moved: bool = await wait_until(func() -> bool: return a.position.distance_to(a.home) > 4.0, 6.0)
	check(moved, "il erre autour de son coin")
	var far: bool = await wait_until(func() -> bool:
		return a.is_settled() and a.position.distance_to(a.home) > 4.0, 10.0)
	var d: Vector2 = a.position - a.home
	var r: float = a.wander_radius
	check(far and pow(d.x / r, 2.0) + pow(d.y / (r * 0.5), 2.0) <= 1.05, "ses pas restent dans son coin")
	await shot("animal_rectangle", a.position, 2.0)
	a._pause = 60.0
	var threat := Node2D.new()
	threat.position = a.position + Vector2(-40, 0)
	var start: Vector2 = a.position
	a.react_to_threat(threat)
	var fled: bool = await wait_until(func() -> bool: return a.is_settled(), 5.0)
	check(fled and a.position.x - start.x > 120.0, "menacé, le lapin ou le cerf s'enfuit à l'opposé")
	threat.free()
	a.queue_free()
	await frames(1)

## Une activité sans dessin prend l'image de repos ; 5 directions + miroir.
func _check_animation_fallback() -> void:
	var v: Villager = game._villagers[0]
	check(v._available_clip(UnitAnimations.HURT) == UnitAnimations.IDLE,
		"une activité sans dessin (coup reçu) prend l'image de repos")
	var five: Array[Texture2D] = []
	for i in 5:
		five.append(Villager.WALK_TEXTURES[i])
	var anims := UnitAnimations.new().add_clip(UnitAnimations.WALK, five, 4)
	var clip: UnitAnimations.Clip = anims.get_clip(UnitAnimations.WALK)
	var west: Array = UnitAnimations.pick(clip, 4, false)
	var south: Array = UnitAnimations.pick(clip, 2, true)
	check(west[0] == five[0] and west[1] and south[0] == five[2] and not south[1],
		"5 directions dessinées : l'ouest est l'est en miroir, le sud reste tel quel")
	check(UnitAnimations.frame_at(clip, 0.6) == 0 and UnitAnimations.frame_at(clip, 0.4) == 3,
		"l'animation boucle sur ses 4 images")
