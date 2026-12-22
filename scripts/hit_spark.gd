extends Sprite2D

class_name HitSpark

## L'éclat d'un coup d'outil (demande du PO, 21/12), façon bande dessinée :
## une étoile à l'impact, puis des étincelles qui scintillent. Un seul par
## personnage, réutilisé à chaque coup. Il reste là où le coup est tombé, même
## si le personnage s'en va. Dessins : tools/pixel-art/make_hit_sparks.py.

const TEXTURES: Dictionary = {
	&"axe": preload("res://assets/shared/fx/hit_axe.png"),
	&"hammer": preload("res://assets/shared/fx/hit_hammer.png"),
	&"pick": preload("res://assets/shared/fx/hit_hammer.png"),
	&"sword": preload("res://assets/shared/fx/hit_sword.png"),
	&"sickle": preload("res://assets/shared/fx/hit_sickle.png"),
	&"berry": preload("res://assets/shared/fx/hit_berry.png"),
	&"knife": preload("res://assets/shared/fx/hit_knife.png"),
	&"arrow": preload("res://assets/shared/fx/hit_arrow.png"),
}
## Durée de chaque image, en secondes.
const TIMES: Array[float] = [0.04, 0.09, 0.08, 0.09, 0.09, 0.09]
## Devant les arbres et les bâtiments, qu'il soit devant ou derrière eux.
const Z: int = 5

var _time: float = 0.0

func _init() -> void:
	name = "Eclat"
	top_level = true
	z_index = Z
	hframes = TIMES.size()
	visible = false
	set_process(false)

func play(tool: StringName, at: Vector2) -> void:
	texture = TEXTURES[tool]
	global_position = at
	frame = 0
	_time = 0.0
	visible = true
	set_process(true)

func is_playing() -> bool:
	return visible

func _process(delta: float) -> void:
	_time += delta
	var left: float = _time
	for i: int in TIMES.size():
		if left < TIMES[i]:
			frame = i
			return
		left -= TIMES[i]
	visible = false
	set_process(false)
