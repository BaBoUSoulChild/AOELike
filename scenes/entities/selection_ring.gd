extends Node2D

class_name SelectionRing

## L'anneau de sélection, posé au sol sous un personnage, un bâtiment ou un
## bateau : un trait d'or bordé de prune, aux couleurs de la charte.
##
## C'est du pixel art (retour du PO du 22/12) : ses pixels ont la taille de
## ceux des dessins, sans lissage, et le crantage se voit. Il est calculé à sa
## vraie taille (selection_ring.gdshader), jamais agrandi depuis une image :
## agrandi, il aurait de plus gros pixels que le bateau qu'il entoure.

const SHADER: Shader = preload("res://scenes/entities/selection_ring.gdshader")
## Épaisseur de l'or, en pixels, sans la bordure d'un pixel de chaque côté :
## sous un personnage, puis sous un bateau ou un bâtiment.
const THIN: float = 3.0
const THICK: float = 5.0
## À l'apparition, l'anneau se resserre autour de son sujet, en quelques images.
const APPEAR_TIME: float = 0.18
const APPEAR_GROW: float = 0.22
const APPEAR_STEPS: int = 4

## Demi-axes au sol, en pixels du monde : sur la longueur, puis sur la largeur.
## Un cercle au sol (demi-axes égaux) se voit deux fois plus large que haut.
var radii: Vector2 = Vector2(25.0, 25.0)
var band: float = THIN
## La direction de la longueur, en radians, vue de dessus. Il tourne d'un coup,
## comme le dessin du bateau.
var heading: float = 0.0:
	set(value):
		if value != heading:
			heading = value
			queue_redraw()

var _appear: float = 1.0
var _was_shown: bool = false

func _init() -> void:
	visible = false
	# en pause aussi, on sélectionne : l'anneau doit finir de se poser
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	# Godot allume _process à l'entrée en scène : l'anneau posé ou caché dort
	set_process(is_visible_in_tree() and _appear < 1.0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		var shown: bool = is_visible_in_tree()
		if shown and not _was_shown:
			_appear = 0.0
			queue_redraw()
		_was_shown = shown
		set_process(shown and _appear < 1.0)

func _process(delta: float) -> void:
	_appear = minf(1.0, _appear + delta / APPEAR_TIME)
	queue_redraw()
	if _appear >= 1.0:
		set_process(false)

## Les demi-axes de ce moment, le resserrement compris.
func shown_radii() -> Vector2:
	var step: float = floorf(_appear * APPEAR_STEPS) / APPEAR_STEPS
	return (radii * (1.0 + APPEAR_GROW * (1.0 - step))).round()

## La demi-taille de l'ellipse à l'écran, au milieu du trait.
func half_size() -> Vector2:
	var r: Vector2 = shown_radii()
	var c: float = cos(heading)
	var s: float = sin(heading)
	return Vector2(Vector2(r.x * c, r.y * s).length(), Vector2(r.x * s, r.y * c).length() * 0.5)

func _draw() -> void:
	var mat := material as ShaderMaterial
	if mat == null:
		mat = ShaderMaterial.new()
		mat.shader = SHADER
		mat.set_shader_parameter("light", Charte.OR_CLAIR)
		mat.set_shader_parameter("mid", Charte.OR)
		mat.set_shader_parameter("dark", Charte.OR_SOMBRE)
		mat.set_shader_parameter("edge", Charte.PRUNE)
		material = mat
	mat.set_shader_parameter("radii", shown_radii())
	mat.set_shader_parameter("heading", heading)
	mat.set_shader_parameter("band", band)
	var half: Vector2 = (half_size() + Vector2.ONE * (band + 3.0)).ceil()
	draw_rect(Rect2(-half, half * 2.0), Color.WHITE)
