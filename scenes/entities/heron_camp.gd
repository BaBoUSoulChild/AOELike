extends Node

class_name HeronCamp

## Le camp de Kevin sur l'îlot aux pierres (mode Histoire, quêtes 3 et
## suivantes) : ses navires au mouillage, ses guetteurs tournés vers le large,
## et lui, qui regarde la ville. Que des figurants.
## Les places : resources/histoire.cfg, [ilot].

var game: Node2D = null
var ships: Array[Node2D] = []
var sentries: Array[Extra] = []
var talkers: Array[Extra] = []

static func value(key: String) -> Array:
	return StoryVillage.cfg().get_value("ilot", key, [])

static func place(t: Array) -> Vector2:
	return IsoUtils.tile_to_screen(float(t[0]), float(t[1]))

func setup(g: Node2D) -> void:
	game = g
	for t: Array in value("navires"):
		var s := Node2D.new()
		s.position = place(t)
		var hull := Sprite2D.new()
		hull.texture = HeronLanding._ship_art("vide0")
		hull.offset = RaidBoat.SPRITE_OFFSET
		s.add_child(hull)
		game._units_container.add_child(s)
		ships.append(s)
	for t: Array in value("guetteurs"):
		sentries.append(_post("lancier", place(t), IsoUtils.tile_to_screen(0.0, 1.0)))
	for who: String in ["kevin", "corentin", "guide"]:
		talkers.append(_post(who, place(value(who)), IsoUtils.tile_to_screen(1.0, -0.5)))

func _post(who: String, at: Vector2, toward: Vector2) -> Extra:
	var e := Extra.new(who)
	e.position = at
	game._units_container.add_child(e)
	e.face_along(toward)
	return e

## Kevin et les siens sont là, ou partis à l'assaut avec leurs navires.
func show_people(on: bool) -> void:
	for n: Node2D in (ships as Array) + (talkers as Array):
		n.visible = on

func clear() -> void:
	for n: Variant in (ships as Array) + (sentries as Array) + (talkers as Array):
		if is_instance_valid(n):
			(n as Node).queue_free()
	queue_free()
