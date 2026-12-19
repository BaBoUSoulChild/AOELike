extends Node2D

class_name Cracks

## Les fissures du séisme (#74) : des lignes brisées dans le sol, depuis
## l'épicentre, qui s'effacent peu à peu. Le jeu y ouvre des filons d'or et
## de pierre (points_along).

const DARK: Color = Color(0.42, 0.27, 0.38, 0.9)  # prune, jamais noir (nouveau style)
const RIM: Color = Color(0.85, 0.66, 0.51, 0.6)
## Largeur du trait au cœur de la fissure, en pixels, à magnitude 5.
const WIDTH: float = 12.0
## Le temps de l'apparition, en secondes : la fissure s'ouvre.
const OPEN_TIME: float = 0.8

## Les lignes brisées, en coordonnées locales (le nœud est à l'épicentre).
var lines: Array[PackedVector2Array] = []
var magnitude: int = 3
var lifetime: float = 120.0
var age: float = 0.0

## Tire les fissures : 2 à 4 branches depuis l'épicentre, de longueur
## « reach » tuiles, brisées tous les trois quarts de tuile.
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
		var length: float = reach_tiles * rng.randf_range(0.6, 1.0)
		var pts := PackedVector2Array([Vector2.ZERO])
		var t: Vector2 = origin
		var walked: float = 0.0
		while walked < length:
			a += rng.randf_range(-0.5, 0.5)
			var step: float = rng.randf_range(0.5, 0.9)
			var next: Vector2 = t + Vector2(cos(a), sin(a)) * step
			# elle s'arrête au bord de la carte
			if next.x < 0.5 or next.y < 0.5 or next.x > map.x - 1.5 or next.y > map.y - 1.5:
				break
			t = next
			walked += step
			pts.append(IsoUtils.tile_to_screen(t.x, t.y) - center)
		lines.append(pts)
	queue_redraw()

func _process(delta: float) -> void:
	age += delta
	if age >= lifetime:
		queue_free()
		return
	queue_redraw()

## Opacité : pleine, puis s'efface sur le dernier tiers.
func opacity() -> float:
	return clampf((lifetime - age) / (lifetime / 3.0), 0.0, 1.0)

func _draw() -> void:
	var open: float = clampf(age / OPEN_TIME, 0.0, 1.0)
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

## Des points le long des fissures, en coordonnées du monde : où s'ouvrent
## les filons.
func points_along() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for pts: PackedVector2Array in lines:
		for i in range(1, pts.size()):
			out.append(position + pts[i])
	return out
