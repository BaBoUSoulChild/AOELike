extends Node2D

class_name PlacementGhost

## Fantôme d'un bâtiment à poser (#53) : il suit la souris (ou le doigt),
## calé sur les tuiles. Son emprise est verte si l'emplacement est libre,
## rouge sinon (ressource, autre bâtiment, bord de carte).

const OK_COLOR: Color = Color("8fc46e")  # charte § 12.7
const BAD_COLOR: Color = Charte.ALERTE
const FILL_ALPHA: float = 0.28
const SPRITE_ALPHA: float = 0.55

var type_id: String = ""
var valid: bool = true
var half: Vector2 = Vector2(64.0, 32.0)
var _sprite: Sprite2D = null

func _init() -> void:
	z_index = 20  # au-dessus de tout : on voit toujours où l'on pose

func setup(id: String) -> void:
	type_id = id
	var tiles: float = float(BuildingCatalog.footprint_tiles(id))
	half = Vector2(64.0, 32.0) * tiles
	if _sprite == null:
		_sprite = Sprite2D.new()
		add_child(_sprite)
	var n: int = BuildingCatalog.footprint_tiles(id)
	_sprite.texture = Building.site_texture(n, false)
	_sprite.scale = Vector2.ONE * Building.site_scale(n)
	_sprite.offset = Building.site_offset(n)
	set_valid(true)

func set_valid(value: bool) -> void:
	valid = value
	var c: Color = OK_COLOR if valid else BAD_COLOR
	_sprite.modulate = Color(c.lerp(Color.WHITE, 0.5), SPRITE_ALPHA)
	queue_redraw()

## Une ligne de tronçons (#193) : le centre de chaque case (à l'écran) -> vrai si
## l'on y bâtit, faux si elle est prise. Vide : le fantôme seul.
var _line: Dictionary = {}

func set_line(marks: Dictionary) -> void:
	if marks.is_empty() and _line.is_empty():
		return
	_line = marks
	if _sprite != null:
		_sprite.visible = _line.is_empty()
	queue_redraw()

## Combien de tronçons la ligne poserait.
func line_count() -> int:
	return _line.values().count(true)

func _draw() -> void:
	if _line.is_empty():
		_draw_tile(Vector2.ZERO, valid)
	for at: Vector2 in _line:
		_draw_tile(at - position, _line[at])

func _draw_tile(at: Vector2, ok: bool) -> void:
	var c: Color = OK_COLOR if ok else BAD_COLOR
	var pts := PackedVector2Array([at + Vector2(-half.x, 0.0), at + Vector2(0.0, -half.y),
		at + Vector2(half.x, 0.0), at + Vector2(0.0, half.y)])
	Pixels.fill(self, pts, Color(c, FILL_ALPHA), 2)
	var closed: PackedVector2Array = pts.duplicate()
	closed.append(pts[0])
	Pixels.path(self, closed, c, 2.0, 2)
