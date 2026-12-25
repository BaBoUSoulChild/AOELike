extends StoryQuest

class_name QuestSailing

## Quête 6, « L'îlot aux pierres » : Ewen emmène toute l'armée au port, malgré
## Nolwenn. Arrivé au quai, la carte du monde s'ouvre : on part.

var _fleet: Array[Node2D] = []

func enter() -> void:
	guide.house_corentin()
	guide._joined = false
	guide._gather(["nolwenn"])
	# de quoi embarquer tout le monde
	for t: Array in value("navires", []):
		var s := Sprite2D.new()
		s.texture = load("res://assets/civilizations/bretons/boats/transport/transport_monte_se.png")
		s.offset = RaidBoat.SPRITE_OFFSET
		s.position = HeronCamp.place(t)
		game._units_container.add_child(s)
		_fleet.append(s)

func leave() -> void:
	clear()

func clear() -> void:
	for s: Node2D in _fleet:
		if is_instance_valid(s):
			s.queue_free()
	_fleet.clear()

func opening() -> String:
	return "scene_port"

func needs_army() -> bool:
	return true

func run(_delta: float) -> void:
	if game._selected_units.size() >= StoryGuide.SQUAD:
		guide._joined = true
	# l'armée se range autour de la bannière ; lui, il va à son pied
	var h: Hero = hero()
	var at: Vector2 = guide._flag.position
	if h.is_move_ordered() and h._target != at and Boar.tile_distance(h._target, at) < StoryGuide.FRIENDS_TILES:
		h.order_move(at)

func is_busy() -> bool:
	return guide._joined and hero()._moving

func phase() -> int:
	if is_busy():
		return 2
	return 0 if not guide._joined else (1 if guide.ask() == 0 else StoryGuide.ASK_HERO)

func goal(p: int) -> Variant:
	return [guide.army_button, guide._flag, null][clampi(p, 0, 2)]

func place() -> Vector2:
	return guide._flag.position

func is_done() -> bool:
	return guide._joined and guide._near_flag() and not hero()._moving
