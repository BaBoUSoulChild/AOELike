extends "res://tests/base_test.gd"

## Tri en Y à la Maison commune (#35) : un villageois ne marche jamais sur le
## bâtiment. Il le contourne ; derrière, il est caché par lui ; devant, il est
## dessiné par-dessus.

## Les 8 côtés, en directions d'écran.
const SIDES: Dictionary = {
	"nord": Vector2(0, -1), "nord-est": Vector2(2, -1), "est": Vector2(1, 0), "sud-est": Vector2(2, 1),
	"sud": Vector2(0, 1), "sud-ouest": Vector2(-2, 1), "ouest": Vector2(-1, 0), "nord-ouest": Vector2(-2, -1),
}

var tc: TownCenter
## Emprise du bâtiment agrandie d'un demi-corps : un pied de villageois qui y
## entre serait dessiné sur les murs ou le toit.
var core: Vector2

func run() -> void:
	tc = game._town_center
	core = TownCenter.FOOTPRINT_HALF + Villager.BODY_HALF * 0.5
	var v: Villager = game._villagers[0]
	for other: Villager in game._villagers:
		if other != v:
			other.position = tc.position + Vector2(0, core.y * 3.0)
			other.move_to(other.position)
	check(game._units_container.y_sort_enabled and tc.get_parent() == v.get_parent(),
		"villageois et Maison commune sont triés ensemble selon leur pied (tri en Y)")
	Engine.time_scale = 4.0
	var worst_deposit: float = INF
	var worst_cross: float = INF
	var behind_ok: bool = true
	var front_ok: bool = true
	for side: String in SIDES:
		var dir: Vector2 = SIDES[side].normalized()
		# un peu hors du bâtiment, quelle que soit sa taille (#125)
		var away: float = 1.6 / (absf(dir.x) / core.x + absf(dir.y) / core.y)
		v.position = tc.position + dir * away
		v.move_to(v.position)
		await frames(1)
		v._carry_amount = 10
		v._carry_type = ResourceNode.Type.WOOD
		v.deposit_at(tc.get_deposit_position())
		var closest: float = await _follow(v, func() -> bool: return v.get_carry_amount() == 0)
		worst_deposit = minf(worst_deposit, closest)
		# au dépôt : derrière le bâtiment (caché) côté nord, devant côté sud
		if dir.y < 0.0 and v.position.y >= tc.position.y:
			behind_ok = false
			log_line("dépôt %s : pied à %s, devant la Maison commune" % [side, v.position - tc.position])
		if dir.y > 0.0 and v.position.y <= tc.position.y:
			front_ok = false
		if side in ["nord", "nord-est", "nord-ouest"]:
			await shot("depot_" + side, tc.position + Vector2(0, -30), 2.0)
		# puis il repart de l'autre côté du bâtiment
		var target: Vector2 = tc.position - dir * away
		v.move_to(target)
		closest = await _follow(v, func() -> bool: return not v._moving)
		worst_cross = minf(worst_cross, closest)
		if closest < 0.98:
			log_line("traversée depuis le %s : trop près du bâtiment (marge %.2f), parti de %s" % [side, closest, dir * away])
		if v.position.distance_to(target) > 1.0:
			log_line("traversée depuis le %s : arrivé à %s au lieu de %s" % [side, v.position, target])
			worst_cross = minf(worst_cross, -1.0)
	check(worst_deposit >= 0.98, "dépôt par les 8 côtés : jamais sur le bâtiment (marge %.2f)" % worst_deposit)
	check(behind_ok, "dépôt par le nord, le nord-est, le nord-ouest : le villageois est derrière, caché par le bâtiment")
	check(front_ok, "dépôt par le sud : le villageois est devant, dessiné par-dessus")
	check(worst_cross >= 0.98, "aller de l'autre côté : il contourne le bâtiment et arrive (marge %.2f)" % worst_cross)

	# ordre de déplacement sur la Maison commune : il s'arrête au bord, de son côté
	v.position = tc.position + Vector2(0, core.y * 1.6)
	v.move_to(tc.position)
	var closest_tc: float = await _follow(v, func() -> bool: return not v._moving)
	check(closest_tc >= 0.98 and v.position.y > tc.position.y,
		"déplacement sur la Maison commune : arrêt au bord, devant le bâtiment")
	await shot("deplacement_sur_tc", tc.position + Vector2(0, -10), 2.0)

	# un villageois posé dans le bâtiment en sort tout droit
	v.position = tc.position
	var exit_to: Vector2 = tc.position + Vector2(core.x * 1.3, 0)
	v.move_to(exit_to)
	await wait_until(func() -> bool: return not v._moving, 30.0)
	check(v.position.distance_to(exit_to) < 1.0, "un villageois posé dans le bâtiment en sort")
	Engine.time_scale = 1.0

## Suit le villageois jusqu'à `done` (60 s de jeu au plus) ; renvoie sa plus
## petite distance à l'emprise (1 = au bord, moins de 1 = sur le bâtiment).
func _follow(v: Villager, done: Callable) -> float:
	var closest: float = INF
	var t: float = 0.0
	while t < 60.0 and not done.call():
		await get_tree().process_frame
		t += get_process_delta_time()
		var d: Vector2 = v.position - tc.position
		closest = minf(closest, absf(d.x) / core.x + absf(d.y) / core.y)
	return closest
