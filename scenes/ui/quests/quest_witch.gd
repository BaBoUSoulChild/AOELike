extends StoryQuest

class_name QuestWitch

## Quête 8, « La cabane dans la fumée » : de nuit, Ewen suit une fumée violette
## dans la forêt de l'est. La sorcière dit où est Kevin, et trois choses dont
## une fausse. Au retour, la terre tremble un instant, et Bao grogne vers la
## mer.

const NIGHT: float = 0.72

var _shook: bool = false
var _way: float = 0.0

func enter() -> void:
	guide.house_corentin()
	if not game.clock.is_night():
		game.clock.skip_to(NIGHT)
	cabin()

func cabin() -> WitchCabin:
	return guide.cabin()

func leave() -> void:
	guide._puppy_free()

func _told() -> bool:
	return guide._seen.has("scene_cabane")

func phase() -> int:
	return (1 if _told() else 0) if guide.ask() == 0 or is_busy() else StoryGuide.ASK_HERO

func run(_delta: float) -> void:
	if not _told():
		if guide._near_flag() and not hero()._moving:
			guide._play_scene("scene_cabane")
		return
	if guide._flag.position != spot("porte"):
		guide._flag.position = spot("porte")
		_way = Boar.tile_distance(hero().position, spot("porte"))
	# sorti de la forêt, la ville en vue
	if not _shook and Boar.tile_distance(hero().position, spot("porte")) < _way * 0.42:
		_shook = true
		hero().stop()
		guide._play_scene("scene_terre")

func gesture(what: String) -> Callable:
	match what:
		"sort":
			cabin().come_out()
			guide._face(hero(), cabin().witch.position)
			guide.scene.zoom = 1.05
			guide.scene.look = func() -> Vector2: return (cabin().witch.position + hero().position) * 0.5
			return guide._after(1.6)
		"rentre":
			cabin().go_in()
			return guide._after(1.0)
		"tremble":
			game._camera_shake(hero().position, 0.6, 2.6)
			game.play_sfx("grondement")
			for i in 3:
				game._ambience.spawn_flock()
			guide.scene.zoom = 0.95
			guide.scene.look = guide._hero_place
			return guide._after(2.8)
		"grogne_mer":
			guide._puppy.act(&"growl", hero().position + IsoUtils.tile_to_screen(0.0, 14.0), 9.0)
			guide.scene.zoom = 1.35
			guide.scene.look = func() -> Vector2: return guide._puppy.position
			return guide._after(1.8)
	return Callable()

func is_done() -> bool:
	return _shook and not guide.in_scene() and guide._flag.position == spot("porte") and guide._near_flag() and not hero()._moving
