extends Node2D

class_name Flames

## Flammes animées d'un bâtiment en feu (#45) : une petite boucle de 4 images
## (assets/shared/buildings/fire.png, tirée par
## tools/pixel-art/make_town_center_damage.py), posée à quelques endroits du
## toit. Chaque foyer est décalé d'une image pour qu'ils ne battent pas
## ensemble.

const TEXTURE: Texture2D = preload("res://assets/shared/buildings/fire.png")
const FRAMES: int = 4
const FPS: float = 8.0
## Cadrage d'une image (lu aussi par l'atelier, tools/pixel-editor) : le
## pied de la flamme, 4 pixels au-dessus du bas de l'image (28 de haut), est
## posé sur le foyer ; échelle de celle de la Maison commune.
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -10.0)
const SPRITE_SCALE: float = 0.6

var _sprites: Array[Sprite2D] = []
var _time: float = 0.0

## Pose un foyer à chaque endroit (coordonnées du parent, pied de la flamme),
## à l'échelle du dessin du bâtiment.
func setup(spots: Array[Vector2], sprite_scale: float = SPRITE_SCALE) -> void:
	for spot: Vector2 in spots:
		var s := Sprite2D.new()
		s.texture = TEXTURE
		s.hframes = FRAMES
		s.scale = Vector2(sprite_scale, sprite_scale)
		s.offset = SPRITE_OFFSET
		s.position = spot
		add_child(s)
		_sprites.append(s)
	_show_frame()

func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	_show_frame()

func _show_frame() -> void:
	var f: int = int(_time * FPS)
	for i in _sprites.size():
		_sprites[i].frame = (f + i) % FRAMES

## L'image affichée par chaque foyer (pour les tests).
func frames_shown() -> Array[int]:
	var out: Array[int] = []
	for s: Sprite2D in _sprites:
		out.append(s.frame)
	return out

func spot_count() -> int:
	return _sprites.size()
