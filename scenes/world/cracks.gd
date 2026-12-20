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
## La faille : ses lèvres de terre claire, ses parois prune, son fond.
const LIP: Color = Color(0.80, 0.62, 0.50, 1.0)
const WALL: Color = Color(0.48, 0.30, 0.42, 1.0)
const DEPTH: Color = Color(0.30, 0.19, 0.30, 1.0)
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

## La faille : trois bandes projetées depuis l'espace des tuiles (la lèvre
## claire, la paroi prune, le fond), effilées sur leur dernier tiers.
func _draw_fault(open: float) -> void:
	var hw: float = half_width_tiles()
	for layer: Array in [[LIP, hw + 0.12, 0.0], [WALL, hw, 0.0], [DEPTH, hw * 0.55, 0.06]]:
		for pts: PackedVector2Array in tile_lines:
			var n: int = mini(pts.size(), maxi(2, ceili(pts.size() * open)))
			for i in n - 1:
				var r0: float = float(layer[1]) * _taper(i, pts.size())
				var r1: float = float(layer[1]) * _taper(i + 1, pts.size())
				_band(pts[i], pts[i + 1], r0, r1, layer[0], float(layer[2]))

func _taper(i: int, count: int) -> float:
	var left: float = float(count - 1 - i) / maxf(1.0, float(count - 1))
	return clampf(0.35 + left * 2.0, 0.35, 1.0)

## Un tronçon de bande entre deux points (en tuiles), et le rond qui joint
## au suivant ; « drop » l'abaisse un peu (en tuiles), pour la profondeur.
func _band(a: Vector2, b: Vector2, ra: float, rb: float, color: Color, drop: float) -> void:
	var d: Vector2 = b - a
	if d.length() < 0.001:
		return
	var nrm := Vector2(-d.y, d.x).normalized()
	var off := Vector2(drop, drop)
	var quad := PackedVector2Array([_screen(a + nrm * ra + off), _screen(b + nrm * rb + off),
		_screen(b - nrm * rb + off), _screen(a - nrm * ra + off)])
	draw_colored_polygon(quad, color)
	var ring := PackedVector2Array()
	for k in 10:
		var ang: float = TAU * float(k) / 10.0
		ring.append(_screen(b + Vector2(cos(ang), sin(ang)) * rb + off))
	draw_colored_polygon(ring, color)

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
