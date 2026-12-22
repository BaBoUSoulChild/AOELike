extends Node2D

class_name SelectionRing

## L'anneau de sélection, posé au sol sous un personnage, un bâtiment ou un
## bateau : un filet d'or fin, bordé de prune, aux couleurs de la charte.
##
## Il est tracé, et non plus agrandi depuis une image : le trait garde la même
## finesse sous un lapin, un navire ou la Maison commune, et reste lisible
## quand la vue s'éloigne (son épaisseur suit la racine carrée du zoom).

## Épaisseur du filet d'or et de sa bordure de chaque côté, en pixels au zoom 1.
const GOLD_WIDTH: float = 1.8
const EDGE_WIDTH: float = 1.0
const EDGE_ALPHA: float = 0.8
## Le voile clair à l'intérieur : il détache l'anneau du sol sans le cacher.
const FILL_ALPHA: float = 0.12
## À l'apparition, l'anneau se resserre autour de son sujet.
const APPEAR_TIME: float = 0.18
const APPEAR_GROW: float = 0.22
## Vitesse à laquelle il tourne avec une coque.
const TURN_SPEED: float = 16.0
## Un segment tous les tant de pixels du monde.
const STEP: float = 5.0

## Demi-axes au sol, en pixels du monde : sur la longueur, puis sur la largeur.
## Un cercle au sol (demi-axes égaux) se voit deux fois plus large que haut.
var radii: Vector2 = Vector2(25.0, 25.0)
## La direction de la longueur, en radians, vue de dessus.
var heading: float = 0.0

var _shown_heading: float = 0.0
var _appear: float = 1.0
var _zoom: float = 1.0
var _was_shown: bool = false

func _init() -> void:
	visible = false
	# en pause aussi, on sélectionne : l'anneau doit finir de se poser
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	# Godot allume _process à l'entrée en scène : caché, l'anneau dort
	set_process(is_visible_in_tree())

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		var shown: bool = is_visible_in_tree()
		if shown and not _was_shown:
			_appear = 0.0
			_shown_heading = heading
			_zoom = _view_zoom()
			queue_redraw()
		_was_shown = shown
		set_process(shown)

## Ne redessine que si quelque chose a changé : une grande troupe choisie ne
## coûte rien une fois ses anneaux posés.
func _process(delta: float) -> void:
	var zoom: float = _view_zoom()
	var turning: bool = absf(_turn_left()) > 0.005
	if _appear >= 1.0 and not turning and is_equal_approx(zoom, _zoom):
		return
	_zoom = zoom
	_appear = minf(1.0, _appear + delta / APPEAR_TIME)
	_shown_heading += _turn_left() * (1.0 - exp(-TURN_SPEED * delta))
	queue_redraw()

## Ce qu'il lui reste à tourner. Une ellipse n'a ni proue ni poupe : après un
## demi-tour, elle est déjà en place.
func _turn_left() -> float:
	return wrapf(heading - _shown_heading, -PI / 2.0, PI / 2.0)

func _view_zoom() -> float:
	return maxf(0.05, get_viewport().get_canvas_transform().get_scale().x)

## Le contour à l'écran, fermé, élargi de `grow` (1 : la taille exacte).
func outline(grow: float = 1.0) -> PackedVector2Array:
	var count: int = clampi(ceili(TAU * maxf(radii.x, radii.y) / STEP), 32, 160)
	var pts := PackedVector2Array()
	for i in count + 1:
		var t: float = TAU * (i % count) / count
		var p := Vector2(cos(t) * radii.x, sin(t) * radii.y) * grow
		pts.append(p.rotated(_shown_heading) * Vector2(1.0, 0.5))
	return pts

func _draw() -> void:
	var settle: float = ease(_appear, 0.4)
	var pts: PackedVector2Array = outline(1.0 + APPEAR_GROW * (1.0 - settle))
	var thin: float = 1.0 / sqrt(_zoom)
	# la lumière vient d'en haut à gauche, comme sur les dessins
	var gold := PackedColorArray()
	for p: Vector2 in pts:
		var lit: float = 0.5 - 0.5 * p.normalized().dot(Vector2(0.8, 0.6))
		var c: Color = Charte.OR.lerp(Charte.OR_CLAIR, (lit - 0.5) * 2.0) if lit > 0.5 \
			else Charte.OR_SOMBRE.lerp(Charte.OR, lit * 2.0)
		gold.append(Color(c, settle))
	var inside: PackedVector2Array = pts.slice(0, pts.size() - 1)
	draw_colored_polygon(inside, Color(Charte.OR_CLAIR, FILL_ALPHA * settle))
	draw_polyline(pts, Color(Charte.PRUNE, EDGE_ALPHA * settle), (GOLD_WIDTH + 2.0 * EDGE_WIDTH) * thin, true)
	draw_polyline_colors(pts, gold, GOLD_WIDTH * thin, true)
