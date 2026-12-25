extends Node2D

class_name Cave

## Une grotte (#133) : une colline rocheuse de 10 × 8 tuiles, vue de
## l'extérieur (on n'entre pas dedans), avec une entrée de 2 tuiles sur sa
## face avant. Elle bouche toute son emprise pour la recherche de chemin.
##
## - Repaire : une meute de sangliers peut y vivre (plus tard des loups, des
##   ours) ; elle tourne devant l'entrée.
## - Pierre : la génération pose des rochers de pierre autour de la colline.
## - Abri : des humains y entrent par l'entrée et y sont hors d'atteinte,
##   jusqu'à CAPACITY. Une grotte habitée par une meute vivante refuse les
##   humains. Elle servira pendant les apocalypses (#60), sauf le séisme.

const GROUP: StringName = &"grottes"
const TEXTURE: Texture2D = preload("res://assets/shared/world/cave.png")
## La neige de l'hiver sur la grotte (tools/pixel-art/make_snow_caps.py),
## qui suit la neige du décor (ResourceNode.set_snow).
const TEXTURE_SNOW: Texture2D = preload("res://assets/shared/world/cave_snow.png")
## Emprise, en tuiles : 10 de large (x), 8 de profondeur (y).
const SIZE: Vector2i = Vector2i(10, 8)
## L'entrée : de x = 4 à x = 6 de l'emprise, sur la face y = 8.
const MOUTH_X: Vector2 = Vector2(4.0, 6.0)
## Le point de l'image qui tombe au centre de l'emprise
## (tools/pixel-art/make_cave.py).
const ANCHOR: Vector2 = Vector2(580, 552)
## Humains à l'abri, au plus (validé par le PO, 16/12).
const CAPACITY: int = 20

signal sheltered_changed(cave: Cave)

## Coin du haut de l'emprise (tuile).
var origin: Vector2i = Vector2i.ZERO
## La meute qui vit là, ou null.
var pack: BoarPack = null
## Les humains à l'abri.
var occupants: Array[Human] = []
var is_selected: bool = false
var _sprite: Sprite2D = null
static var _image: Image = null
var _outline: Node2D = null

func _ready() -> void:
	add_to_group(GROUP)
	_sprite = Sprite2D.new()
	_sprite.texture = TEXTURE
	_sprite.centered = false
	_sprite.offset = -ANCHOR
	add_child(_sprite)
	var snow := Sprite2D.new()
	snow.name = "Neige"
	snow.texture = TEXTURE_SNOW
	snow.centered = false
	snow.offset = -ANCHOR
	snow.material = ResourceNode.snow_material()
	_sprite.add_child(snow)
	_outline = Node2D.new()
	_outline.draw.connect(func() -> void:
		var edge: PackedVector2Array = _footprint_diamond()
		edge.append(edge[0])
		Pixels.path(_outline, edge, Color(1.0, 0.95, 0.55, 0.9), 3.0))
	_outline.visible = false
	add_child(_outline)

## Pose la grotte : son coin du haut, en tuiles.
func place(top: Vector2i) -> void:
	origin = top
	position = IsoUtils.tile_to_screen(origin.x + SIZE.x / 2.0 - 0.5, origin.y + SIZE.y / 2.0 - 0.5)

## Les tuiles de l'emprise.
func tiles() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dx in SIZE.x:
		for dy in SIZE.y:
			out.append(origin + Vector2i(dx, dy))
	return out

## Les deux tuiles devant l'entrée, que rien ne doit boucher.
func mouth_front_tiles() -> Array[Vector2i]:
	return [origin + Vector2i(int(MOUTH_X.x), SIZE.y), origin + Vector2i(int(MOUTH_X.x) + 1, SIZE.y)]

## Le point où l'on entre : devant l'ouverture, au milieu.
func entrance() -> Vector2:
	return IsoUtils.tile_to_screen(origin.x + (MOUTH_X.x + MOUTH_X.y) / 2.0 - 0.5, origin.y + SIZE.y - 0.5 + 0.6)

func display_name() -> String:
	return "Grotte"

## Une meute vivante y habite.
func is_den() -> bool:
	return pack != null and is_instance_valid(pack) and not pack.alive().is_empty()

func has_room() -> bool:
	_prune()
	return occupants.size() < CAPACITY

## Combien d'humains sont à l'abri.
func sheltered_count() -> int:
	_prune()
	return occupants.size()

## Les abrités morts ou partis ne comptent plus.
func _prune() -> void:
	occupants.assign(occupants.filter(func(h: Human) -> bool: return is_instance_valid(h) and not h.is_dead()))

## Le centre du territoire d'une meute qui vit là : devant l'entrée, assez
## loin pour que les sangliers tournent dans l'avancée dégagée.
func lair() -> Vector2:
	return IsoUtils.tile_to_screen(origin.x + (MOUTH_X.x + MOUTH_X.y) / 2.0 - 0.5, origin.y + SIZE.y + 1.5)

## Peut-on s'y abriter ? Pas tant qu'une meute y vit, et pas au-delà des places.
func can_shelter() -> bool:
	return not is_den() and has_room()

## Un humain arrivé à l'entrée y entre : invisible et hors d'atteinte.
func admit(h: Human) -> bool:
	if not can_shelter() or occupants.has(h) or h.is_dead():
		return false
	occupants.append(h)
	sheltered_changed.emit(self)
	return true

## Tout le monde ressort, devant l'entrée. Renvoie le nombre de sortants.
func release_all() -> int:
	var out: Array[Human] = occupants.duplicate()
	occupants.clear()
	for i in out.size():
		var h: Human = out[i]
		if is_instance_valid(h) and not h.is_dead():
			h.leave_cave(entrance() + Vector2((i % 5 - 2) * 22.0, (i / 5) * 14.0 + 8.0))
	sheltered_changed.emit(self)
	return out.size()

## Un abrité qui sort de lui-même (un ordre, la mort) quitte la liste.
func forget(h: Human) -> void:
	if occupants.has(h):
		occupants.erase(h)
		sheltered_changed.emit(self)

func set_selected(value: bool) -> void:
	is_selected = value
	_outline.visible = value

# --- Toucher ---------------------------------------------------------------------
## Vrai si le point de l'écran touche la colline (pixel opaque du dessin) ou
## son emprise au sol.
func contains_point(world_pos: Vector2) -> bool:
	var local: Vector2 = world_pos - position
	if Geometry2D.is_point_in_polygon(local, _footprint_diamond()):
		return true
	if _image == null:
		_image = TEXTURE.get_image()
	var p: Vector2i = Vector2i((local + ANCHOR).floor())
	if p.x < 0 or p.y < 0 or p.x >= _image.get_width() or p.y >= _image.get_height():
		return false
	return _image.get_pixelv(p).a > 0.5

func _footprint_diamond() -> PackedVector2Array:
	var c := Vector2(SIZE) / 2.0
	var pts := PackedVector2Array()
	for corner: Vector2 in [Vector2(0, 0), Vector2(SIZE.x, 0), Vector2(SIZE), Vector2(0, SIZE.y)]:
		var t: Vector2 = corner - c
		pts.append(IsoUtils.tile_to_screen(t.x, t.y))
	return pts
