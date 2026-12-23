extends StoryQuest

class_name QuestIslet

## Quête 6, sur place, « Le camp vide » : six gardes qui se sauvent, quatre
## tentes à abattre, des pierres numérotées, un petit mur de bois. Puis la
## fumée, du côté de la ville.

## Marque du camp pris, dans la sauvegarde (Narrator).
const TAKEN: String = "ilot_pris"

func enter() -> void:
	guide._to_fell = islet().left()

func islet() -> HeronIslet:
	return guide.islet()

func leave() -> void:
	guide.mark(TAKEN)
	for b: Building in islet().tents:
		if is_instance_valid(b) and not b.is_ruined():
			b.health.kill()
	islet().flee()

func holds_view() -> bool:
	return islet().smoke != null

func needs_army() -> bool:
	return true

func total() -> int:
	return islet().tents.size()

func count() -> int:
	return islet().left()

func _fighting() -> bool:
	return guide._is_marching()

func is_busy() -> bool:
	return _fighting() or hero()._moving

func phase() -> int:
	if is_busy():
		return 2
	return 0 if game._selected_units.size() < StoryGuide.SQUAD else 1

func goal(p: int) -> Variant:
	return [guide.army_button, islet().next_tent(hero().position), null][clampi(p, 0, 2)]

func place() -> Vector2:
	var tent: Building = islet().next_tent(hero().position)
	return tent.position if tent != null else hero().position

func run(_delta: float) -> void:
	var left: int = islet().left()
	if left == 0:
		islet().flee()
		guide._play_scene("scene_camp")
	elif left < guide._to_fell and not _fighting():
		guide._to_fell = left
		guide.show_goal()  # la tente suivante

func gesture(what: String) -> Callable:
	var isle: HeronIslet = islet()
	match what:
		"blocs":
			_stroll(HeronCamp.place(HeronIslet.value("blocs")[0]) + Vector2(20.0, 62.0))
			return _look(HeronCamp.place(HeronIslet.value("blocs")[0]), 1.15)
		"maquette":
			_stroll(HeronIslet.spot("maquette") + Vector2(-46.0, 34.0))
			return _look(HeronIslet.spot("maquette"), 1.4)
		"fumee":
			isle.raise_smoke()
			hero()._face(isle.smoke.position - hero().position)
			return _look(isle.smoke.position + Vector2(60.0, -150.0), 0.8, 3.2)
	return Callable()

## Ewen et le soldat s'approchent de ce qu'ils regardent.
func _stroll(to: Vector2) -> void:
	hero().order_move(to)
	var him: Human = guide._cast("soldier")
	if him != null:
		him.order_move(to + Vector2(-52.0, 20.0))

func _look(at: Vector2, zoom: float, seconds: float = 2.0) -> Callable:
	guide.scene.zoom = zoom
	guide.scene.look = func() -> Vector2: return at
	return guide._after(seconds)

func is_done() -> bool:
	return guide._seen.has("scene_camp") and not guide.in_scene()
