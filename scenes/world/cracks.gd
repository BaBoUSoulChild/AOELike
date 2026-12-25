extends Node2D

class_name Cracks

## Les fissures du séisme (#74).
##
## Le choc principal ouvre une **faille** (demande du PO du 20/12 : « un
## cataclysme, il ne faut pas hésiter à faire fort ») : un chemin tiré au
## hasard qui traverse l'épicentre, large de 2 à 3,5 m selon la magnitude,
## qui ne se referme jamais. Ce qui s'y trouve est détruit, et plus personne
## n'y passe (le jeu bloque ses cases : Game._open_fault). Les répliques, elles,
## ne font que des fissures fines qui s'effacent.
##
## La géométrie se pense dans l'espace des tuiles (une tuile = 3 m), où les
## distances au sol sont les mêmes dans toutes les directions ; le dessin la
## projette à l'écran.
##
## Une faille qui touche l'eau (la mer, un lac) se remplit (demande du PO du
## 21/12 : « si ça touche l'eau, il faut pouvoir la remplir, ça fera une
## gorge, telle une rivière ») : elle coupe la rive au lieu de la longer,
## l'eau entre par là et avance dans le trou ; une gorge pleine d'eau, que
## personne ne traverse non plus.

## Les cases du dessin, comme le sol (Pixels).
const GRAIN: int = 2
const DARK: Color = Color(0.42, 0.27, 0.38, 0.9)  # prune, jamais noir (nouveau style)
const RIM: Color = Color(0.85, 0.66, 0.51, 0.6)
## La lèvre de la faille : la terre claire éboulée sur l'herbe.
const LIP: Color = Color(0.86, 0.72, 0.56, 1.0)
## Largeur du trait au cœur d'une fissure fine, en pixels, à magnitude 5.
const WIDTH: float = 12.0
## Le temps de l'apparition, en secondes : la fissure s'ouvre.
const OPEN_TIME: float = 0.8

## Les lignes brisées, en coordonnées locales (le nœud est à l'épicentre).
var lines: Array[PackedVector2Array] = []
## Les mêmes, en coordonnées de tuiles (pour les distances au sol).
var tile_lines: Array[PackedVector2Array] = []
var magnitude: int = 3
## Durée de vie, en secondes ; négative pour une faille, qui reste.
var lifetime: float = 120.0
var age: float = 0.0
## Une faille (le choc principal) ou des fissures fines (une réplique).
var persistent: bool = false
## Largeur de la faille, en mètres.
var width_m: float = 0.0
## Vrai sur une tuile d'eau (Game.is_water_tile) ; invalide sans eau.
var water: Callable = Callable()
## Vrai si la faille touche l'eau : elle se remplit.
var wet: bool = false
## Secondes depuis que l'eau entre (elle entre une fois la faille ouverte).
var fill_age: float = 0.0

## Tire des fissures fines (une réplique) : 2 à 4 branches depuis
## l'épicentre, de longueur « reach » tuiles, brisées tous les trois quarts
## de tuile.
func setup(center: Vector2, reach_tiles: float, mag: int, seconds: float, rng: RandomNumberGenerator,
		map: Vector2i = Vector2i(1 << 20, 1 << 20)) -> void:
	position = center
	magnitude = mag
	lifetime = seconds
	var origin: Vector2 = IsoUtils.screen_to_tile(center)
	var count: int = clampi(1 + mag / 2, 2, 4)
	var a0: float = rng.randf() * TAU
	for i in count:
		var a: float = a0 + TAU * float(i) / float(count) + rng.randf_range(-0.4, 0.4)
		_walk(origin, a, reach_tiles * rng.randf_range(0.6, 1.0), 0.5, 0.0, rng, map, Callable())
	queue_redraw()

## Tire une faille : un chemin qui traverse l'épicentre (deux bras opposés,
## de « arm_tiles » tuiles chacun), plus des branches pour les forts séismes.
## Le chemin serpente sans se replier. Il s'arrête au bord de la carte, et
## devant une tuile interdite (« forbidden », la Maison commune).
func setup_fault(center: Vector2, arm_tiles: float, mag: int, width: float, rng: RandomNumberGenerator,
		map: Vector2i, forbidden: Callable = Callable(), water_check: Callable = Callable()) -> void:
	water = water_check
	position = center
	magnitude = mag
	persistent = true
	lifetime = -1.0
	width_m = width
	var origin: Vector2 = IsoUtils.screen_to_tile(center)
	var a0: float = rng.randf() * TAU
	_walk(origin, a0, arm_tiles * rng.randf_range(0.8, 1.0), 0.35, 0.2, rng, map, forbidden)
	_walk(origin, a0 + PI, arm_tiles * rng.randf_range(0.8, 1.0), 0.35, 0.2, rng, map, forbidden)
	# les branches : à partir de magnitude 4, une ou deux, plus courtes, qui
	# partent d'un point du chemin principal
	var branches: int = clampi(mag - 3, 0, 2)
	for i in branches:
		if tile_lines.is_empty():
			break
		var trunk: PackedVector2Array = tile_lines[i % tile_lines.size()]
		if trunk.size() < 4:
			continue
		var from: Vector2 = trunk[rng.randi_range(1, trunk.size() / 2)]
		var side: float = 1.0 if rng.randf() < 0.5 else -1.0
		var a: float = a0 + (PI if i % 2 == 1 else 0.0) + side * rng.randf_range(0.7, 1.2)
		_walk(from, a, arm_tiles * rng.randf_range(0.35, 0.55), 0.35, 0.2, rng, map, forbidden)
	_init_water()
	queue_redraw()

## Une faille reprise d'une sauvegarde : déjà ouverte.
func restore_fault(center: Vector2, saved_lines: Array, mag: int, width: float,
		water_check: Callable = Callable()) -> void:
	water = water_check
	position = center
	magnitude = mag
	persistent = true
	lifetime = -1.0
	width_m = width
	age = OPEN_TIME
	for v: Variant in saved_lines:
		var pts := PackedVector2Array()
		var screen := PackedVector2Array()
		for p: Variant in v:
			var t := Vector2(float(p[0]), float(p[1]))
			pts.append(t)
			screen.append(IsoUtils.tile_to_screen(t.x, t.y) - center)
		if pts.size() >= 2:
			tile_lines.append(pts)
			lines.append(screen)
	_init_water()
	fill_age = INF  # déjà pleine
	queue_redraw()

## Un bras : il part de « from » (en tuiles) dans la direction « a », pas à
## pas ; « wobble » tord la direction à chaque pas, « pull » la ramène vers
## le cap de départ (un chemin, pas une pelote). Devant une tuile interdite,
## elle tourne pour la contourner. Dans l'eau, elle s'arrête : elle entame
## la rive (un pas dans l'eau), l'eau la remplira.
func _walk(from: Vector2, a: float, length: float, wobble: float, pull: float, rng: RandomNumberGenerator,
		map: Vector2i, forbidden: Callable) -> void:
	var heading: float = a
	var pts := PackedVector2Array([from])
	var screen := PackedVector2Array([IsoUtils.tile_to_screen(from.x, from.y) - position])
	var t: Vector2 = from
	var walked: float = 0.0
	while walked < length:
		a += rng.randf_range(-wobble, wobble)
		a = lerp_angle(a, heading, pull)
		var step: float = rng.randf_range(0.5, 0.9)
		var next: Vector2 = t + Vector2(cos(a), sin(a)) * step
		# elle s'arrête au bord de la carte
		if next.x < 0.5 or next.y < 0.5 or next.x > map.x - 1.5 or next.y > map.y - 1.5:
			break
		if water.is_valid() and water.call(IsoUtils.round_tile(next)):
			pts.append(next)
			screen.append(IsoUtils.tile_to_screen(next.x, next.y) - position)
			break
		if forbidden.is_valid() and forbidden.call(IsoUtils.round_tile(next)):
			# elle contourne ce qu'elle ne doit pas toucher, ou s'arrête
			var turned: bool = false
			for da: float in [0.6, -0.6, 1.2, -1.2, 1.8, -1.8, 2.4, -2.4]:
				var b: float = a + da
				var alt: Vector2 = t + Vector2(cos(b), sin(b)) * step
				if not forbidden.call(IsoUtils.round_tile(alt)) and alt.x >= 0.5 and alt.y >= 0.5 \
						and alt.x <= map.x - 1.5 and alt.y <= map.y - 1.5:
					a = b
					heading = b  # elle longe l'obstacle au lieu d'y revenir
					next = alt
					turned = true
					break
			if not turned:
				break
		t = next
		walked += step
		pts.append(t)
		screen.append(IsoUtils.tile_to_screen(t.x, t.y) - position)
	if pts.size() < 2:
		return  # arrêtée dès le premier pas (le bord, la Maison commune)
	tile_lines.append(pts)
	lines.append(screen)

func _process(delta: float) -> void:
	age += delta
	if not persistent and age >= lifetime:
		queue_free()
		return
	if wet and age > OPEN_TIME and fill_age < fill_duration():
		fill_age += delta
	elif persistent and age > OPEN_TIME + 0.1:
		set_process(false)  # ouverte (et pleine) : plus rien ne bouge
	queue_redraw()
	if _mask != null:
		_mask.queue_redraw()
		_deep.queue_redraw()

## Opacité : pleine, puis s'efface sur le dernier tiers (une faille reste).
func opacity() -> float:
	if persistent:
		return 1.0
	return clampf((lifetime - age) / (lifetime / 3.0), 0.0, 1.0)

# --- La géométrie de la faille ------------------------------------------------------------
## Demi-largeur, en tuiles.
func half_width_tiles() -> float:
	return Echelle.tiles(width_m) / 2.0

## Distance au sol (en tuiles) d'un point (en tuiles) au chemin de la faille.
func tile_distance(t: Vector2) -> float:
	var best: float = INF
	for pts: PackedVector2Array in tile_lines:
		for i in pts.size() - 1:
			var q: Vector2 = Geometry2D.get_closest_point_to_segment(t, pts[i], pts[i + 1])
			best = minf(best, t.distance_to(q))
	return best

## Vrai si ce point de l'écran est dans la faille, à « margin » mètres près.
func contains(world_pos: Vector2, margin: float = 0.0) -> bool:
	if not persistent:
		return false
	return tile_distance(IsoUtils.screen_to_tile(world_pos)) <= half_width_tiles() + Echelle.tiles(margin)

## Les cases de la recherche de chemin que la faille rend infranchissables :
## celles dont le centre est dans la faille. Au moins 0,4 tuile de chaque
## côté, pour qu'aucun passage en diagonale ne reste entre deux cases.
func blocked_cells() -> Array[Vector2i]:
	if not _cells.is_empty() or not persistent:
		return _cells
	var r: float = maxf(half_width_tiles(), 0.4)
	var per: float = float(PathGrid.CELLS_PER_TILE)
	var seen: Dictionary = {}
	# chaque tronçon ne regarde que les cases autour de lui
	for pts: PackedVector2Array in tile_lines:
		for i in pts.size() - 1:
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var lo := Vector2i(floori((minf(a.x, b.x) - r + 0.5) * per) - 1, floori((minf(a.y, b.y) - r + 0.5) * per) - 1)
			var hi := Vector2i(floori((maxf(a.x, b.x) + r + 0.5) * per) + 1, floori((maxf(a.y, b.y) + r + 0.5) * per) + 1)
			for cx in range(lo.x, hi.x + 1):
				for cy in range(lo.y, hi.y + 1):
					var c := Vector2i(cx, cy)
					if seen.has(c):
						continue
					var centre: Vector2 = (Vector2(c) + Vector2(0.5, 0.5)) / per - Vector2(0.5, 0.5)
					if centre.distance_to(Geometry2D.get_closest_point_to_segment(centre, a, b)) <= r:
						seen[c] = true
						_cells.append(c)
	return _cells

var _cells: Array[Vector2i] = []

## Les tuiles que touche la faille : on n'y bâtit plus, rien n'y repousse.
func tiles() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var seen: Dictionary = {}
	for c: Vector2i in blocked_cells():
		var t := Vector2i(floori(c.x / float(PathGrid.CELLS_PER_TILE)), floori(c.y / float(PathGrid.CELLS_PER_TILE)))
		if not seen.has(t):
			seen[t] = true
			out.append(t)
	return out

## Le point du bord de la faille le plus proche (à « gap » mètres de la
## lèvre), en coordonnées du monde.
func nearest_edge(world_pos: Vector2, gap: float = 1.0) -> Vector2:
	var t: Vector2 = IsoUtils.screen_to_tile(world_pos)
	var best: Vector2 = t
	var best_d: float = INF
	var along: Vector2 = Vector2.RIGHT
	for pts: PackedVector2Array in tile_lines:
		for i in pts.size() - 1:
			var q: Vector2 = Geometry2D.get_closest_point_to_segment(t, pts[i], pts[i + 1])
			if t.distance_to(q) < best_d:
				best_d = t.distance_to(q)
				best = q
				along = pts[i + 1] - pts[i]
	var away: Vector2 = t - best
	if away.length() < 0.01:
		# en plein milieu : sur le côté, à angle droit du chemin
		away = Vector2(-along.y, along.x)
	var out: Vector2 = best + away.normalized() * (half_width_tiles() + Echelle.tiles(gap))
	return IsoUtils.tile_to_screen(out.x, out.y)

## Des points le long des fissures, en coordonnées du monde : où s'ouvrent
## les filons.
func points_along() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for pts: PackedVector2Array in lines:
		for i in range(1, pts.size()):
			out.append(position + pts[i])
	return out

## Des points de part et d'autre de la faille, à « gap » mètres de ses lèvres
## (les filons, les débris) : un côté puis l'autre, en suivant le chemin.
## Des tuiles tous les trois quarts de tuile, sur deux rangs.
func points_beside(gap: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var off: float = half_width_tiles() + Echelle.tiles(gap)
	for row in 2:
		var k: int = 0
		for pts: PackedVector2Array in tile_lines:
			for i in range(1, pts.size()):
				var d: Vector2 = pts[i] - pts[i - 1]
				if d.length() < 0.001:
					continue
				var n := Vector2(-d.y, d.x).normalized()
				var steps: int = maxi(1, ceili(d.length() / 0.75))
				for j in steps:
					var c: Vector2 = pts[i - 1] + d * (float(j + 1) / float(steps))
					var side: float = 1.0 if k % 2 == 0 else -1.0
					var p: Vector2 = c + n * side * (off + float(row))
					out.append(IsoUtils.tile_to_screen(p.x, p.y))
					k += 1
	return out

# --- Le dessin -------------------------------------------------------------------------------
func _draw() -> void:
	var open: float = clampf(age / OPEN_TIME, 0.0, 1.0)
	if persistent:
		_draw_fault(open)
		return
	var alpha: float = opacity()
	var w: float = WIDTH * (0.4 + 0.12 * magnitude)
	for pts: PackedVector2Array in lines:
		var n: int = maxi(2, ceili(pts.size() * open))
		var shown: PackedVector2Array = pts.slice(0, n)
		# plus large près de l'épicentre, effilée au bout
		for i in shown.size() - 1:
			var k: float = 1.0 - float(i) / float(pts.size())
			var rim := Color(RIM, RIM.a * alpha)
			var dark := Color(DARK, DARK.a * alpha)
			# la lèvre éclairée au-dessus, l'ombre de la faille dessous
			Pixels.line(self, shown[i] + Vector2(0, -2.0), shown[i + 1] + Vector2(0, -2.0), rim, maxf(2.0, w * k + 3.0), GRAIN)
			Pixels.line(self, shown[i], shown[i + 1], dark, maxf(2.0, w * k), GRAIN)

## La faille en profondeur (demande du PO du 20/12 : « un peu plus de
## réalisme, un effet de profondeur ») : vue en biais, comme le reste du
## monde, on voit la paroi du fond descendre en strates de terre, de plus en
## plus sombres, jusqu'au noir prune du gouffre ; la paroi de devant est
## cachée par la lèvre. Le trou se dessine une fois (le masque) ; ses copies
## décalées vers le bas, chacune d'une strate plus profonde, n'apparaissent
## que dans le trou (clip_children).
##
## Ce dessin-là, aux bords lisses, ne sert que pendant l'ouverture (moins
## d'une seconde, le sol tremble). Ouverte, la faille est peinte une fois pour
## toutes en pixel art dans une image (_bake).
func _draw_fault(open: float) -> void:
	if open >= 1.0:
		_draw_baked()
		return
	_ensure_depth_nodes()
	# l'ombre de la lèvre sur l'herbe, la lèvre de terre éboulée, ses cailloux
	for poly: PackedVector2Array in _hole(open, 0.22, true):
		draw_colored_polygon(poly, LIP_SHADOW)
	for poly: PackedVector2Array in _hole(open, 0.1, true):
		draw_colored_polygon(poly, LIP)
	for p: Array in _pebbles(open):
		draw_circle(p[0], p[1], PEBBLE_DARK)
		draw_circle(p[0] + Vector2(-0.6, -0.8), p[1] * 0.6, PEBBLE)

## Les strates de la paroi, du haut (terre éclairée) au fond (prune sombre).
const STRATA: Array[Color] = [Color("#e0b48c"), Color("#d3a482"), Color("#c49478"), Color("#cf9f7e"),
	Color("#b88a72"), Color("#a97c6a"), Color("#b4866e"), Color("#9a6f64"), Color("#8a6260"),
	Color("#93685f"), Color("#7a5559"), Color("#684953"), Color("#583e4d"), Color("#4a3446"),
	Color("#3e2b40"), Color("#35243a")]
## Une strate tous les DEPTH_STEP pixels (au zoom 1) vers le bas.
const DEPTH_STEP: float = 5.0
const LIP_SHADOW: Color = Color(0.36, 0.24, 0.34, 0.28)
const PEBBLE: Color = Color("#e6cfae")
const PEBBLE_DARK: Color = Color("#a8806e")

## La faille ouverte, peinte en cases, et la place de son coin.
var _baked: ImageTexture = null
var _baked_at: Vector2 = Vector2.ZERO
## Les cases visibles du trou (Pixels.spans).
var _seen: Dictionary = {}
## Les cases d'eau, l'écume puis la surface, et l'âge où on les a comptées.
var _water_rows: Array[Dictionary] = []
var _water_step: int = -1

func _draw_baked() -> void:
	if _mask != null:
		_mask.queue_free()
		_mask = null
		_deep = null
	if _baked == null:
		_bake()
	if _baked == null:
		return
	draw_texture_rect(_baked, Rect2(_baked_at, _baked.get_size() * GRAIN), false)
	if wet and (fill_age > 0.0 or is_full()):
		_draw_water()

func _bake() -> void:
	var from: Vector2 = global_position
	_seen = Pixels.spans(_hole(1.0, 0.0, true), from, GRAIN)
	var whole: Dictionary = Pixels.spans(_hole(1.0, 0.0), from, GRAIN)
	var shadow: Dictionary = Pixels.spans(_hole(1.0, 0.22, true), from, GRAIN)
	if shadow.is_empty():
		return
	var area := Rect2i()
	for y: int in shadow:
		for s: Vector2i in shadow[y]:
			var r := Rect2i(s.x, y, s.y - s.x, 1)
			area = r if area.size == Vector2i.ZERO else area.merge(r)
	area = area.grow(3)  # les cailloux dépassent un peu
	var im: Image = Image.create(area.size.x, area.size.y, false, Image.FORMAT_RGBA8)
	_stain(im, area, shadow, LIP_SHADOW)
	_stain(im, area, Pixels.spans(_hole(1.0, 0.1, true), from, GRAIN), LIP)
	for p: Array in _pebbles(1.0):
		var c: Vector2i = Pixels.cell((p[0] as Vector2) + from, GRAIN) - area.position
		var big: int = 2 if float(p[1]) > 2.3 else 1
		im.fill_rect(Rect2i(c, Vector2i(big + 1, big)), PEBBLE_DARK)
		im.fill_rect(Rect2i(c, Vector2i(big, 1)), PEBBLE)
	_stain(im, area, _seen, STRATA[0])
	for i in range(1, STRATA.size() + 1):
		_stain(im, area, Pixels.clipped(whole, _seen, roundi(DEPTH_STEP * i / GRAIN)), STRATA[mini(i, STRATA.size() - 1)])
	_baked = ImageTexture.create_from_image(im)
	_baked_at = Vector2(area.position * GRAIN) - from

func _stain(im: Image, area: Rect2i, rows: Dictionary, color: Color) -> void:
	for y: int in rows:
		for s: Vector2i in rows[y]:
			im.fill_rect(Rect2i(s.x - area.position.x, y - area.position.y, s.y - s.x, 1), color)

var _mask: Node2D = null
var _deep: Node2D = null

func _ensure_depth_nodes() -> void:
	if _mask != null:
		return
	_mask = Node2D.new()
	_mask.name = "Trou"
	_mask.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_mask.draw.connect(_draw_mask)
	add_child(_mask)
	_deep = Node2D.new()
	_deep.name = "Parois"
	_deep.draw.connect(_draw_walls)
	_mask.add_child(_deep)

func _open_fraction() -> float:
	return clampf(age / OPEN_TIME, 0.0, 1.0)

func _draw_mask() -> void:
	if _mask == null:
		return  # ouverte entre-temps : elle est peinte
	for poly: PackedVector2Array in _hole(_open_fraction(), 0.0, true):
		_mask.draw_colored_polygon(poly, STRATA[0])

func _draw_walls() -> void:
	if _deep == null:
		return
	var polys: Array[PackedVector2Array] = _hole(_open_fraction(), 0.0)
	for i in range(1, STRATA.size()):
		_deep.draw_set_transform(Vector2(0.0, DEPTH_STEP * i))
		for poly: PackedVector2Array in polys:
			_deep.draw_colored_polygon(poly, STRATA[i])
	# le fond : tout ce qui est plus bas encore
	_deep.draw_set_transform(Vector2(0.0, DEPTH_STEP * STRATA.size()))
	for poly: PackedVector2Array in polys:
		_deep.draw_colored_polygon(poly, STRATA[-1])
	_deep.draw_set_transform(Vector2.ZERO)

## L'eau dans la gorge : une surface à WATER_STRATA strates sous la lèvre
## (on voit encore le haut de la paroi du fond), un liseré d'écume contre la
## paroi, des reflets ; la couleur de l'eau du sol (ground.gdshader).
func _draw_water() -> void:
	var from: Vector2 = global_position
	# l'eau avance par à-coups, WATER_FPS fois par seconde, comme ses reflets
	var step: int = floori(minf(fill_age, fill_duration()) * WATER_FPS)
	if step != _water_step:
		_water_step = step
		var polys: Array[PackedVector2Array] = _hole(1.0, 0.0) if is_full() else _water_polys(fill_age * fill_speed())
		var rows: Dictionary = Pixels.spans(polys, from, GRAIN)
		var down: int = roundi(DEPTH_STEP * WATER_STRATA / GRAIN)
		_water_rows = [Pixels.clipped(rows, _seen, down - 1), Pixels.clipped(rows, _seen, down)]
	Pixels.paint(self, _water_rows[0], from, WATER_FOAM, GRAIN)
	Pixels.paint(self, _water_rows[1], from, WATER_COLOR, GRAIN)
	var y: float = DEPTH_STEP * WATER_STRATA
	var front: float = fill_age * fill_speed()
	for li in tile_lines.size():
		var pts: PackedVector2Array = tile_lines[li]
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(pts[0]) + 7
		var hw: float = half_width_tiles()
		for i in pts.size() - 1:
			var d: Vector2 = pts[i + 1] - pts[i]
			var nrm := Vector2(-d.y, d.x).normalized() if d.length() > 0.001 else Vector2.ZERO
			for k in 3:
				var f: float = rng.randf()
				var c: Vector2 = pts[i].lerp(pts[i + 1], f) + nrm * rng.randf_range(-0.6, 0.6) * hw * _taper(i, pts.size(), li)
				var len: float = rng.randf_range(2.0, 5.0)
				if _flow_at(li, i, f) > front:
					continue
				var p: Vector2 = _screen(c) + Vector2(0.0, y)
				if _is_seen(p - Vector2(len, 0.0)) and _is_seen(p + Vector2(len, 0.0)):
					Pixels.line(self, p - Vector2(len, 0.0), p + Vector2(len, 0.0), WATER_GLINT, 2.0, GRAIN)

## Ce point est dans la partie visible du trou.
func _is_seen(p: Vector2) -> bool:
	var c: Vector2i = Pixels.cell(p + global_position, GRAIN)
	return _seen.has(c.y) and _seen[c.y].any(func(s: Vector2i) -> bool: return c.x >= s.x and c.x < s.y)

## Le trou, en polygones à l'écran (coordonnées locales) : un quadrilatère
## par tronçon et un rond à chaque jointure, élargis de « grow » tuiles.
func _hole(open: float, grow: float, clip: bool = false) -> Array[PackedVector2Array]:
	if clip and wet and open >= 1.0:
		if not _land_holes.has(grow):
			_land_holes[grow] = _clip_land(_hole(open, grow))
		return _land_holes[grow]
	var out: Array[PackedVector2Array] = []
	var hw: float = half_width_tiles()
	for li in tile_lines.size():
		var pts: PackedVector2Array = tile_lines[li]
		var n: int = mini(pts.size(), maxi(2, ceili(pts.size() * open)))
		for i in n - 1:
			var ra: float = hw * _taper(i, pts.size(), li) + grow
			var rb: float = hw * _taper(i + 1, pts.size(), li) + grow
			var d: Vector2 = pts[i + 1] - pts[i]
			if d.length() < 0.001:
				continue
			var nrm := Vector2(-d.y, d.x).normalized()
			out.append(PackedVector2Array([_screen(pts[i] + nrm * ra), _screen(pts[i + 1] + nrm * rb),
				_screen(pts[i + 1] - nrm * rb), _screen(pts[i] - nrm * ra)]))
			var ring := PackedVector2Array()
			for k in 12:
				var ang: float = TAU * float(k) / 12.0
				ring.append(_screen(pts[i + 1] + Vector2(cos(ang), sin(ang)) * rb))
			out.append(ring)
			if i == 0:
				var start := PackedVector2Array()
				for k in 12:
					var ang: float = TAU * float(k) / 12.0
					start.append(_screen(pts[0] + Vector2(cos(ang), sin(ang)) * ra))
				out.append(start)
	return out

## Les cailloux éboulés sur la lèvre : [position, rayon], tirés toujours
## pareil (la graine est la forme de la faille).
func _pebbles(open: float) -> Array:
	var out: Array = []
	var rng := RandomNumberGenerator.new()
	var hw: float = half_width_tiles()
	for li in tile_lines.size():
		var pts: PackedVector2Array = tile_lines[li]
		rng.seed = hash(pts[0])
		var n: int = mini(pts.size(), maxi(2, ceili(pts.size() * open)))
		for i in n - 1:
			var d: Vector2 = pts[i + 1] - pts[i]
			if d.length() < 0.001:
				continue
			var nrm := Vector2(-d.y, d.x).normalized()
			for k in 2:
				var side: float = 1.0 if rng.randf() < 0.5 else -1.0
				var c: Vector2 = pts[i].lerp(pts[i + 1], rng.randf()) \
					+ nrm * side * (hw * _taper(i, pts.size(), li) + rng.randf_range(0.08, 0.3))
				var r: float = rng.randf_range(1.5, 3.2)
				if water.is_valid() and water.call(IsoUtils.round_tile(c)):
					continue  # pas de cailloux sur l'eau
				out.append([_screen(c), r])
	return out

func _taper(i: int, count: int, line: int = -1) -> float:
	if line >= 0 and line < _wet_end.size() and _wet_end[line]:
		return 1.0  # elle débouche dans l'eau à pleine largeur
	var left: float = float(count - 1 - i) / maxf(1.0, float(count - 1))
	return clampf(0.35 + left * 2.0, 0.35, 1.0)

func _screen(t: Vector2) -> Vector2:
	return IsoUtils.tile_to_screen(t.x, t.y) - position

# --- L'eau dans la faille (demande du PO du 21/12) ----------------------------------------------
## L'eau à cette profondeur, en strates sous la lèvre : une gorge presque
## pleine, comme le lit d'une rivière.
const WATER_STRATA: int = 3
const WATER_FPS: float = 10.0
const WATER_COLOR: Color = Color(0.43, 0.59, 0.78)
const WATER_FOAM: Color = Color(0.86, 0.92, 0.97)
const WATER_GLINT: Color = Color(0.86, 0.92, 0.97, 0.85)

## Pour chaque ligne, la distance (en tuiles, le long de la faille) de
## chaque point à l'eau ; INF sans eau.
var _flow: Array[PackedFloat32Array] = []
## Les lignes qui débouchent dans l'eau : pas effilées au bout.
var _wet_end: Array[bool] = []
var _flow_max: float = 0.0
## Les trous découpés au bord de l'eau, par élargissement (une fois ouverte).
var _land_holes: Dictionary = {}

## La vitesse de l'eau qui entre, en tuiles par seconde (réglage
## [seisme] remplissage, en mètres par seconde).
func fill_speed() -> float:
	return maxf(0.01, Echelle.tiles(Apocalypses.num("seisme", "remplissage", 15.0)))

## Le temps que met la faille à se remplir, en secondes.
func fill_duration() -> float:
	return _flow_max / fill_speed() if wet else 0.0

## Vrai si la faille est pleine d'eau.
func is_full() -> bool:
	return wet and fill_age >= fill_duration()

## Les points où l'eau entre : ceux d'où le trou touche une tuile d'eau.
func _touches_water(p: Vector2, r: float) -> bool:
	if water.call(IsoUtils.round_tile(p)):
		return true
	for k in 8:
		var a: float = TAU * float(k) / 8.0
		if water.call(IsoUtils.round_tile(p + Vector2(cos(a), sin(a)) * r)):
			return true
	return false

## Cherche où la faille touche l'eau, puis la distance de chaque point à
## l'eau en suivant la faille (ses bras et ses branches se rejoignent).
func _init_water() -> void:
	_flow.clear()
	_wet_end.clear()
	_land_holes.clear()
	wet = false
	_flow_max = 0.0
	if not persistent or not water.is_valid():
		return
	var ids: Dictionary = {}
	var where: Array[Vector2] = []
	var links: Array = []
	var line_ids: Array[PackedInt32Array] = []
	for pts: PackedVector2Array in tile_lines:
		var row := PackedInt32Array()
		for i in pts.size():
			var key := Vector2i(roundi(pts[i].x * 1000.0), roundi(pts[i].y * 1000.0))
			if not ids.has(key):
				ids[key] = where.size()
				where.append(pts[i])
				links.append([])
			var id: int = ids[key]
			if i > 0:
				var prev: int = row[i - 1]
				var w: float = pts[i].distance_to(pts[i - 1])
				links[id].append([prev, w])
				links[prev].append([id, w])
			row.append(id)
		line_ids.append(row)
	var dist := PackedFloat32Array()
	dist.resize(where.size())
	var hw: float = half_width_tiles()
	for id in where.size():
		dist[id] = 0.0 if _touches_water(where[id], hw) else INF
		if dist[id] == 0.0:
			wet = true
	if wet:
		# Dijkstra, sur quelques centaines de points
		var done := PackedByteArray()
		done.resize(where.size())
		for _n in where.size():
			var best: int = -1
			for id in where.size():
				if done[id] == 0 and dist[id] < INF and (best < 0 or dist[id] < dist[best]):
					best = id
			if best < 0:
				break
			done[best] = 1
			for l: Array in links[best]:
				var nd: float = dist[best] + float(l[1])
				if nd < dist[int(l[0])]:
					dist[int(l[0])] = nd
	for row: PackedInt32Array in line_ids:
		var f := PackedFloat32Array()
		for id in row:
			f.append(dist[id])
			if dist[id] < INF:
				_flow_max = maxf(_flow_max, dist[id])
		_flow.append(f)
		_wet_end.append(wet and dist[row[row.size() - 1]] == 0.0)

## La distance à l'eau, le long de la faille, d'un point du tronçon i de la
## ligne li (f de 0 à 1 le long du tronçon).
func _flow_at(li: int, i: int, f: float) -> float:
	if li >= _flow.size():
		return INF
	var pts: PackedVector2Array = tile_lines[li]
	var len: float = pts[i].distance_to(pts[i + 1])
	return minf(_flow[li][i] + f * len, _flow[li][i + 1] + (1.0 - f) * len)

## Le trou déjà rempli quand l'eau a parcouru « front » tuiles : les bouts
## de tronçons qu'elle a atteints, et les jointures.
func _water_polys(front: float) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var hw: float = half_width_tiles()
	for li in mini(tile_lines.size(), _flow.size()):
		var pts: PackedVector2Array = tile_lines[li]
		for i in pts.size() - 1:
			var d: Vector2 = pts[i + 1] - pts[i]
			var len: float = d.length()
			if len < 0.001:
				continue
			var d0: float = _flow[li][i]
			var d1: float = _flow[li][i + 1]
			var ra: float = hw * _taper(i, pts.size(), li)
			var rb: float = hw * _taper(i + 1, pts.size(), li)
			# depuis chaque bout, l'eau a avancé de « front - d » sur le tronçon
			var spans: Array = []
			var a: float = clampf(front - d0, 0.0, len) if front >= d0 else -1.0
			var b: float = clampf(front - d1, 0.0, len) if front >= d1 else -1.0
			if a >= 0.0 and b >= 0.0 and a + b >= len:
				spans.append([0.0, 1.0])
			else:
				if a > 0.0:
					spans.append([0.0, a / len])
				if b > 0.0:
					spans.append([1.0 - b / len, 1.0])
			var nrm := Vector2(-d.y, d.x) / len
			for sp: Array in spans:
				var s0: float = sp[0]
				var s1: float = sp[1]
				var p0: Vector2 = pts[i] + d * s0
				var p1: Vector2 = pts[i] + d * s1
				var r0: float = lerpf(ra, rb, s0)
				var r1: float = lerpf(ra, rb, s1)
				out.append(PackedVector2Array([_screen(p0 + nrm * r0), _screen(p1 + nrm * r1),
					_screen(p1 - nrm * r1), _screen(p0 - nrm * r0)]))
			for end: int in [i, i + 1]:
				if (end == i and i != 0) or _flow[li][end] > front:
					continue
				var r: float = ra if end == i else rb
				var ring := PackedVector2Array()
				for k in 12:
					var ang: float = TAU * float(k) / 12.0
					ring.append(_screen(pts[end] + Vector2(cos(ang), sin(ang)) * r))
				out.append(ring)
	return out

## Les polygones du trou, sans ce qui déborde sur l'eau (le bord de l'eau
## suit la limite des tuiles) : la faille débouche dans le lac, sa lèvre ne
## flotte pas dessus.
func _clip_land(polys: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for poly: PackedVector2Array in polys:
		var pieces: Array[PackedVector2Array] = [poly]
		var lo := Vector2i(1 << 30, 1 << 30)
		var hi := Vector2i(-(1 << 30), -(1 << 30))
		for v: Vector2 in poly:
			var t: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(v + position))
			lo = Vector2i(mini(lo.x, t.x), mini(lo.y, t.y))
			hi = Vector2i(maxi(hi.x, t.x), maxi(hi.y, t.y))
		for x in range(lo.x - 1, hi.x + 2):
			for y in range(lo.y - 1, hi.y + 2):
				if not water.call(Vector2i(x, y)):
					continue
				var tile := PackedVector2Array([_screen(Vector2(x - 0.5, y - 0.5)), _screen(Vector2(x + 0.5, y - 0.5)),
					_screen(Vector2(x + 0.5, y + 0.5)), _screen(Vector2(x - 0.5, y + 0.5))])
				var next: Array[PackedVector2Array] = []
				for piece: PackedVector2Array in pieces:
					var inside: bool = true
					for v: Vector2 in tile:
						if not Geometry2D.is_point_in_polygon(v, piece):
							inside = false
							break
					if inside:
						next.append(piece)  # une tuile d'eau au milieu : on garde
					else:
						next.append_array(Geometry2D.clip_polygons(piece, tile))
				pieces = next
		for piece: PackedVector2Array in pieces:
			# des miettes que le découpage laisse : on ne sait pas les dessiner
			if piece.size() >= 3 and not Geometry2D.triangulate_polygon(piece).is_empty():
				out.append(piece)
	return out

# --- Sauvegarde ------------------------------------------------------------------------------
func to_dict() -> Dictionary:
	var out: Array = []
	for pts: PackedVector2Array in tile_lines:
		var line: Array = []
		for p: Vector2 in pts:
			line.append([snappedf(p.x, 0.001), snappedf(p.y, 0.001)])
		out.append(line)
	return {"x": position.x, "y": position.y, "magnitude": magnitude, "largeur": width_m, "lignes": out}
