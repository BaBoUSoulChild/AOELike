class_name Pixels

## Les formes que le jeu trace lui-même, en pixel art (demande du PO, 25/12 :
## « la chasse aux courbes lisses »). Les cercles, les arcs et les
## traits de Godot suivent les pixels de l'écran : de près, leurs bords sont lisses à côté des
## dessins. Ici, tout tombe sur la grille du monde, en cases de `grain` pixels
## (1 comme les personnages, 2 comme le sol et l'eau), sans demi-teinte au
## bord. Une couleur transparente reste permise : c'est le bord qui compte.
##
## Disques et anneaux sont des images gardées, une par taille : les redessiner
## ne coûte pas plus qu'une icône.

## Au-delà, on oublie les images gardées : jamais de mémoire sans fin.
const MAX_KEPT: int = 600

static var _kept: Dictionary = {}

## Le point de la grille du monde le plus proche, vu de ce nœud.
static func snap(on: CanvasItem, at: Vector2, grain: int = 1) -> Vector2:
	var from: Vector2 = on.get_global_transform().origin
	return ((from + at) / grain).round() * grain - from

# --- Disques et anneaux ---------------------------------------------------------------
## Un disque (ou une ellipse) plein, posé sur la grille.
static func disc(on: CanvasItem, at: Vector2, rx: float, ry: float, color: Color, grain: int = 1) -> void:
	_stamp(on, disc_texture(_cells(rx, grain), _cells(ry, grain)), at, color, grain)

## Un anneau de `width` pixels d'épaisseur.
static func ring(on: CanvasItem, at: Vector2, rx: float, ry: float, width: float, color: Color, grain: int = 1) -> void:
	var thick: int = maxi(1, roundi(width / grain))
	_stamp(on, disc_texture(_cells(rx, grain), _cells(ry, grain), thick), at, color, grain)

## Un disque dont les cases ont la taille d'un pixel de l'interface, quel que
## soit le zoom (médaillons et pastilles) ; k : l'inverse du zoom.
static func disc_far(on: CanvasItem, at: Vector2, radius: float, color: Color, k: float) -> void:
	# toujours impair : deux disques l'un sur l'autre ont le même centre
	var across: int = roundi(radius * 2.0) | 1
	var tex: Texture2D = disc_texture(across, across)
	var size: Vector2 = tex.get_size() * k
	on.draw_texture_rect(tex, Rect2(at - size * 0.5, size), false, color)

## Le diamètre en cases ; les grands grandissent de deux en deux, pour garder
## peu d'images pendant une explosion.
static func _cells(radius: float, grain: int) -> int:
	var d: int = maxi(1, roundi(radius * 2.0 / grain))
	return d if d < 40 else d - d % 4

static func _stamp(on: CanvasItem, tex: Texture2D, at: Vector2, color: Color, grain: int) -> void:
	var size: Vector2 = tex.get_size() * grain
	on.draw_texture_rect(tex, Rect2(snap(on, at - size * 0.5, grain), size), false, color)

## Une ellipse blanche de w × h cases, à teinter ; creuse si `thick` n'est pas nul.
static func disc_texture(w: int, h: int, thick: int = 0) -> Texture2D:
	var key := Vector3i(w, h, thick)
	if not _kept.has(key):
		if _kept.size() >= MAX_KEPT:
			_kept.clear()
		var im: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
		_fill_ellipse(im, w, h, 0, Color.WHITE)
		if thick > 0 and w > thick * 2 and h > thick * 2:
			_fill_ellipse(im, w, h, thick, Color(1.0, 1.0, 1.0, 0.0))
		_kept[key] = ImageTexture.create_from_image(im)
	return _kept[key]

## Un disque bordé, tout fait : la pastille des icônes d'action.
static func medal_texture(across: int, rim: int, fill: Color, border: Color) -> ImageTexture:
	var im: Image = Image.create(across, across, false, Image.FORMAT_RGBA8)
	_fill_ellipse(im, across, across, 0, border)
	_fill_ellipse(im, across, across, rim, border.blend(fill))
	return ImageTexture.create_from_image(im)

static func _fill_ellipse(im: Image, w: int, h: int, inset: int, color: Color) -> void:
	var a: float = w * 0.5 - inset
	var b: float = h * 0.5 - inset
	for y in range(inset, h - inset):
		var v: float = (y + 0.5 - h * 0.5) / b
		var half: int = roundi(a * sqrt(maxf(0.0, 1.0 - v * v)) - (0.5 if w % 2 == 1 else 0.0))
		var left: int = w / 2 - half
		var right: int = w - left
		if right > left:
			im.fill_rect(Rect2i(left, y, right - left, 1), color)

# --- Traits ------------------------------------------------------------------------------
static func line(on: CanvasItem, a: Vector2, b: Vector2, color: Color, width: float = 1.0, grain: int = 1) -> void:
	path(on, PackedVector2Array([a, b]), color, width, grain)

## Une ligne brisée, en escalier, faite de bouts droits ; chaque bout est un
## seul rectangle. La jointure n'est peinte qu'une fois.
static func path(on: CanvasItem, pts: PackedVector2Array, color: Color, width: float = 1.0, grain: int = 1) -> void:
	var from: Vector2 = on.get_global_transform().origin
	var thick: int = maxi(1, roundi(width / grain))
	for i in pts.size() - 1:
		var last: bool = i == pts.size() - 2
		for r: Rect2i in steps(cell(pts[i] + from, grain), cell(pts[i + 1] + from, grain), thick, last):
			on.draw_rect(Rect2(Vector2(r.position * grain) - from, r.size * grain), color)

static func cell(at: Vector2, grain: int) -> Vector2i:
	return Vector2i((at / grain).floor())

## Les marches entre deux cases ; sans la dernière case si `last` est faux.
static func steps(a: Vector2i, b: Vector2i, thick: int, last: bool = true) -> Array[Rect2i]:
	var out: Array[Rect2i] = []
	var d: Vector2i = b - a
	var flat: bool = absi(d.x) >= absi(d.y)
	var n: int = maxi(absi(d.x), absi(d.y))
	var way: int = signi(d.x if flat else d.y)
	var slope: float = float(d.y if flat else d.x) / maxf(1.0, n)
	var count: int = n + 1 if last else n
	var i: int = 0
	while i < count:
		var off: int = roundi(slope * i)
		var j: int = i
		while j + 1 < count and roundi(slope * (j + 1)) == off:
			j += 1
		var near: int = mini(way * i, way * j)
		if flat:
			out.append(Rect2i(a.x + near, a.y + off - thick / 2, j - i + 1, thick))
		else:
			out.append(Rect2i(a.x + off - thick / 2, a.y + near, thick, j - i + 1))
		i = j + 1
	return out

# --- Formes pleines -------------------------------------------------------------------------
## Un polygone plein, rangée par rangée.
static func fill(on: CanvasItem, pts: PackedVector2Array, color: Color, grain: int = 1) -> void:
	var from: Vector2 = on.get_global_transform().origin
	paint(on, spans([pts] as Array[PackedVector2Array], from, grain), from, color, grain)

## Peint des rangées de cases (spans) ; `down` les décale vers le bas.
static func paint(on: CanvasItem, rows: Dictionary, from: Vector2, color: Color, grain: int, down: int = 0) -> void:
	for y: int in rows:
		for s: Vector2i in rows[y]:
			on.draw_rect(Rect2(Vector2(s.x, y + down) * grain - from, Vector2(s.y - s.x, 1) * grain), color)

## Les cases couvertes par ces polygones réunis : rangée → [début, fin exclue],
## sans chevauchement. Une case compte si son centre est dedans.
static func spans(polys: Array[PackedVector2Array], from: Vector2, grain: int) -> Dictionary:
	var rows: Dictionary = {}
	for poly: PackedVector2Array in polys:
		var n: int = poly.size()
		var hits: Dictionary = {}
		for i in n:
			var a: Vector2 = (poly[i] + from) / grain
			var b: Vector2 = (poly[(i + 1) % n] + from) / grain
			if a.y > b.y:
				var t: Vector2 = a
				a = b
				b = t
			var slope: float = (b.x - a.x) / (b.y - a.y) if b.y > a.y else 0.0
			for y in range(ceili(a.y - 0.5), ceili(b.y - 0.5)):
				if not hits.has(y):
					hits[y] = PackedFloat32Array()
				hits[y].append(a.x + (y + 0.5 - a.y) * slope)
		for y: int in hits:
			var xs: PackedFloat32Array = hits[y]
			xs.sort()
			for k in range(0, xs.size() - 1, 2):
				var s := Vector2i(ceili(xs[k] - 0.5), ceili(xs[k + 1] - 0.5))
				if s.y > s.x:
					if not rows.has(y):
						rows[y] = []
					rows[y].append(s)
	for y: int in rows:
		rows[y] = _merge(rows[y])
	return rows

static func _merge(list: Array) -> Array:
	if list.size() < 2:
		return list
	list.sort()
	var out: Array = [list[0]]
	for i in range(1, list.size()):
		var s: Vector2i = list[i]
		var top: Vector2i = out[-1]
		if s.x <= top.y:
			out[-1] = Vector2i(top.x, maxi(top.y, s.y))
		else:
			out.append(s)
	return out

## La part de `rows`, décalée de `down` rangées, qui tombe dans `inside`.
static func clipped(rows: Dictionary, inside: Dictionary, down: int) -> Dictionary:
	var out: Dictionary = {}
	for y: int in rows:
		if not inside.has(y + down):
			continue
		var kept: Array = []
		for s: Vector2i in rows[y]:
			for w: Vector2i in inside[y + down]:
				var c := Vector2i(maxi(s.x, w.x), mini(s.y, w.y))
				if c.y > c.x:
					kept.append(c)
		if not kept.is_empty():
			out[y + down] = kept
	return out
