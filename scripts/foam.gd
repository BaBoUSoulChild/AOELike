class_name Foam

## Les ronds dans l'eau et l'écume du sillage, en pixel art (25/12) : les
## pixels ont la taille de ceux de l'eau (2 × 2, ground.gdshader) et tombent
## sur la même grille ; pas de trait lissé, pas de fondu. Un rond s'efface en
## se trouant, une bouffée d'écume en se défaisant.

const GRAIN: int = 2
## Les tons de l'écume du rivage et des reflets de l'eau.
const LIGHT: Color = Color(0.91, 0.95, 0.98)
const SOFT: Color = Color(0.64, 0.77, 0.87)
## Les temps d'un rond : clair, puis plus doux, troué, presque parti ; la part
## du tour qui manque à chacun.
const STEPS: int = 4
const HOLES: Array[float] = [0.15, 0.25, 0.5, 0.76]

## Une bouffée d'écume, de la proue à l'oubli : # clair, + doux.
const PUFFS: Array[PackedStringArray] = [
	["......", "..##..", ".####.", "..+#..", "......"],
	["..##..", ".####.", "+####+", ".+##+.", "......"],
	["..##..", "+#..#+", "#...+#", "+#.##.", "..++.."],
	[".+..+.", "+....#", "......", "#....+", ".+.+.."],
	["+.....", "....+.", "......", ".+....", "....+."],
]

## Les ronds déjà calculés, par rayon et par temps.
static var _rings: Dictionary = {}
static var _puffs: Array[Texture2D] = []

## Un rond posé sur l'eau, vu de biais ; age va de 0 (il naît) à 1 (effacé).
## faint : jamais clair, pour les grands ronds autour d'une coque.
static func ring(on: Node2D, at: Vector2, radius: float, age: float, faint: bool = false) -> void:
	if age >= 1.0:
		return
	var tex: Texture2D = ring_texture(maxi(1, roundi(radius / GRAIN)), clampi(floori(age * STEPS), 1 if faint else 0, STEPS - 1))
	_stamp(on, tex, at)

static func puff(on: Node2D, at: Vector2, age: float) -> void:
	if age >= 1.0:
		return
	if _puffs.is_empty():
		for rows: PackedStringArray in PUFFS:
			_puffs.append(_puff_texture(rows))
	_stamp(on, _puffs[clampi(floori(age * PUFFS.size()), 0, PUFFS.size() - 1)], at)

## Pose l'image sur la grille de l'eau, celle du monde et non celle du bateau :
## l'écume ne tremble pas quand il avance.
static func _stamp(on: Node2D, tex: Texture2D, at: Vector2) -> void:
	var size: Vector2 = tex.get_size() * GRAIN
	var corner: Vector2 = ((on.global_position + at - size / 2.0) / GRAIN).round() * GRAIN - on.global_position
	on.draw_texture_rect(tex, Rect2(corner, size), false)

static func ring_texture(cells: int, step: int) -> Texture2D:
	var key := Vector2i(cells, step)
	if not _rings.has(key):
		_rings[key] = _make_ring(cells, step)
	return _rings[key]

static func _make_ring(cells: int, step: int) -> Texture2D:
	var half := Vector2(cells + 0.5, maxf(1.0, cells * 0.5) + 0.5)
	var size := Vector2i(cells * 2 + 1, ceili(half.y) * 2 + 1)
	var im: Image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var mid := Vector2(size / 2)
	var inside := func(x: int, y: int) -> bool: return ((Vector2(x, y) - mid) / half).length_squared() <= 1.0
	# les trous suivent le tour : des arcs, pas des pixels perdus
	var arcs: int = maxi(6, roundi(cells * 0.9))
	for y in size.y:
		for x in size.x:
			if not inside.call(x, y) or (inside.call(x - 1, y) and inside.call(x + 1, y) and inside.call(x, y - 1) and inside.call(x, y + 1)):
				continue
			var arc: int = floori(fposmod(((Vector2(x, y) - mid) / half).angle() / TAU, 1.0) * arcs)
			if fposmod(sin(arc * 12.9898 + 4.1) * 43758.5453, 1.0) < HOLES[step]:
				continue
			im.set_pixel(x, y, LIGHT if step == 0 else SOFT)
	return ImageTexture.create_from_image(im)

static func _puff_texture(rows: PackedStringArray) -> Texture2D:
	var im: Image = Image.create(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] != ".":
				im.set_pixel(x, y, LIGHT if rows[y][x] == "#" else SOFT)
	return ImageTexture.create_from_image(im)
