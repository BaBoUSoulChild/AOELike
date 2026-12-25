extends StoryQuest

class_name QuestBearer

## Quête 5, « Le porte-bannière » : Corentin est resté sur le sable. Ewen va le
## chercher, le soutient jusqu'à l'hôpital, cueille des baies pour le remède,
## et le vieux marin parle un peu trop. Bao s'endort à côté de lui.

enum Part { BEACH, STREET, BERRIES, BACK, CARE }

## Corentin marche à tant de pixels derrière Ewen, appuyé sur lui.
const LEAN: float = 34.0
const LIMP: float = 1.0

var part: int = Part.BEACH
var him: Extra = null
var _cared: float = 0.0

func enter() -> void:
	guide._dismiss_assault()
	him = guide.corentin()
	him.arrive()
	him.position = HeronAssault.spot("corentin")
	him.sit_down(load("res://assets/story/corentin/corentin_assis.png"))
	guide._puppy.hold_stick(true, load("res://assets/story/bao/bao_banniere.png"))
	for t: Array in value("baies", []):
		var tile := Vector2i(int(t[0]), int(t[1]))
		if not game._occupied_tiles.has(tile):
			game._add_resource(ResourceNode.Type.FOOD, tile, true)

func leave() -> void:
	hero().move_speed = hero().stats.get_stat("vitesse")
	guide._puppy_free()
	guide.house_corentin()

func total() -> int:
	return int(value("remede", 10))

func _carried() -> int:
	return hero().get_carry_amount() if hero().get_carry_type() == ResourceNode.Type.FOOD else 0

func count() -> int:
	return mini(_carried(), total()) if part < Part.CARE else mini(100, floori(100.0 * _cared / float(value("soin", 9.0))))

func is_busy() -> bool:
	var h: Hero = hero()
	if part == Part.BERRIES:
		return h._gather_type == ResourceNode.Type.FOOD and h._state in [Unit.State.GOING_TO_RES, Unit.State.COLLECTING]
	return part != Part.CARE and h._moving

func phase() -> int:
	if part == Part.CARE:
		return 4
	return part if is_busy() else (part if guide.ask() == 0 else StoryGuide.ASK_HERO)

func goal(_p: int) -> Variant:
	match part:
		Part.BEACH:
			return him
		Part.BERRIES:
			return guide._resource_target([hero()], func(r: ResourceNode) -> bool:
				return r.berries and Boar.tile_distance(r.position, spot("porte")) < 12.0)
		Part.CARE:
			return null
	return _hospital()

func place() -> Vector2:
	return him.position if part == Part.CARE else Vector2.INF

func _hospital() -> Building:
	return guide._finished("hopital")

func takes_order(at: Vector2) -> bool:
	if part == Part.BEACH and him.touch_test(at):
		hero().order_move(him.position + Vector2(-46.0, -14.0))
		return true
	if part in [Part.STREET, Part.BACK] and game._building_at(at) == _hospital():
		hero().order_move(spot("porte"))
		return true
	return false

func run(_delta: float) -> void:
	match part:
		Part.BEACH:
			if is_at(him.position, 1.2):
				him.stand_up()
				him.look = "corentin_libre"
				part = Part.STREET
				hero().move_speed = float(value("pas", 4.5))
				guide._select_hero()
		Part.STREET:
			_lean()
			if is_at(spot("porte")):
				part = Part.BERRIES
				hero().move_speed = hero().stats.get_stat("vitesse")
				guide._puppy.hold_stick(false)
				_lie_down()
				guide._play_scene("scene_hopital")
		Part.BERRIES:
			if _carried() >= total() or (_carried() > 0 and hero()._state == Unit.State.GOING_TO_DEPOT):
				hero().stop()
				part = Part.BACK
				guide._select_hero()
		Part.BACK:
			if is_at(spot("porte")):
				hero()._carry_amount = 0
				part = Part.CARE
				guide._puppy.act(&"sleep", him.position, 60.0)
				guide._glide_wait = StoryGuide.LINGER
		Part.CARE:
			_cared += _delta
			if _cared >= float(value("soin", 9.0)) and not guide._seen.has("scene_gueri"):
				guide._play_scene("scene_gueri")

## Il s'appuie sur Ewen : il marche juste derrière lui.
func _lean() -> void:
	var gap: float = him.position.distance_to(hero().position)
	if gap > LEAN:
		var speed: float = clampf(gap * 2.6, 60.0, 260.0)
		him.walk(PackedVector2Array([hero().position + (him.position - hero().position).normalized() * LEAN * 0.8]), speed)

func _lie_down() -> void:
	him.arrive()
	him.position = spot("lit")
	him.sit_down(load("res://assets/story/corentin/corentin_assis.png"))

func gesture(what: String) -> Callable:
	if what == "debout":
		him.stand_up()
		him.face(hero().position)
		return guide._after(0.8)
	return Callable()

func is_done() -> bool:
	return guide._seen.has("scene_gueri") and not guide.in_scene()
