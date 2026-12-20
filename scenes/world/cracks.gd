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
		map: Vector2i, forbidden: Callable = Callable()) -> void:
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
	queue_redraw()

## Une faille reprise d'une sauvegarde : déjà ouverte.
func restore_fault(center: Vector2, saved_lines: Array, mag: int, width: float) -> void:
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
	queue_redraw()

## Un bras : il part de « from » (en tuiles) dans la direction « a », pas à
## pas ; « wobble » tord la direction à chaque pas, « pull » la ramène vers
## le cap de départ (un chemin, pas une pelote). Devant une tuile interdite,
## elle tourne pour la contourner.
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
	if persistent and age > OPEN_TIME + 0.1:
		set_process(false)  # ouverte : plus rien ne bouge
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
			draw_line(shown[i] + Vector2(0, -2.0), shown[i + 1] + Vector2(0, -2.0), rim, maxf(1.5, w * k + 3.0))
			draw_line(shown[i], shown[i + 1], dark, maxf(1.0, w * k))

## La faille en profondeur (demande du PO du 20/12 : « un peu plus de
## réalisme, un effet de profondeur ») : vue en biais, comme le reste du
## monde, on voit la paroi du fond descendre en strates de terre, de plus en
## plus sombres, jusqu'au noir prune du gouffre ; la paroi de devant est
## cachée par la lèvre. Le trou se dessine une fois (le masque) ; ses copies
## décalées vers le bas, chacune d'une strate plus profonde, n'apparaissent
## que dans le trou (clip_children).
func _draw_fault(open: float) -> void:
	_ensure_depth_nodes()
	# l'ombre de la lèvre sur l'herbe, la lèvre de terre éboulée, ses cailloux
	for poly: PackedVector2Array in _hole(open, 0.22):
		draw_colored_polygon(poly, LIP_SHADOW)
	for poly: PackedVector2Array in _hole(open, 0.1):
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
	for poly: PackedVector2Array in _hole(_open_fraction(), 0.0):
		_mask.draw_colored_polygon(poly, STRATA[0])

func _draw_walls() -> void:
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

## Le trou, en polygones à l'écran (coordonnées locales) : un quadrilatère
## par tronçon et un rond à chaque jointure, élargis de « grow » tuiles.
func _hole(open: float, grow: float) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var hw: float = half_width_tiles()
	for pts: PackedVector2Array in tile_lines:
		var n: int = mini(pts.size(), maxi(2, ceili(pts.size() * open)))
		for i in n - 1:
			var ra: float = hw * _taper(i, pts.size()) + grow
			var rb: float = hw * _taper(i + 1, pts.size()) + grow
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
	for pts: PackedVector2Array in tile_lines:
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
					+ nrm * side * (hw * _taper(i, pts.size()) + rng.randf_range(0.08, 0.3))
				out.append([_screen(c), rng.randf_range(1.5, 3.2)])
	return out

func _taper(i: int, count: int) -> float:
	var left: float = float(count - 1 - i) / maxf(1.0, float(count - 1))
	return clampf(0.35 + left * 2.0, 0.35, 1.0)

func _screen(t: Vector2) -> Vector2:
	return IsoUtils.tile_to_screen(t.x, t.y) - position

# --- Sauvegarde ------------------------------------------------------------------------------
func to_dict() -> Dictionary:
	var out: Array = []
	for pts: PackedVector2Array in tile_lines:
		var line: Array = []
		for p: Vector2 in pts:
			line.append([snappedf(p.x, 0.001), snappedf(p.y, 0.001)])
		out.append(line)
	return {"x": position.x, "y": position.y, "magnitude": magnitude, "largeur": width_m, "lignes": out}
