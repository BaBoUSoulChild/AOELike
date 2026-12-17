extends Control

class_name TutorialPointer

## Ce que le tutoriel montre (#149) : une flèche dorée qui rebondit au-dessus
## d'un objet de la carte (un villageois, un buisson, la Maison commune…), ou un
## cadre doré qui pulse autour d'un bouton de l'interface.

const COLOR: Color = Color(1.0, 0.82, 0.3)
const OUTLINE: Color = Color(0.12, 0.08, 0.02)
## Écart entre la pointe et le haut du dessin visé, en pixels d'écran.
const GAP: float = 6.0
## Sans dessin connu : la pointe à cette hauteur au-dessus du point visé.
const LIFT: float = 40.0
## Au-delà de cette hauteur à l'écran, un bâtiment est montré par son mur.
const BIG: float = 120.0
const BOUNCE: float = 10.0
## La hauteur de la flèche, rebond compris : elle doit tenir hors de l'interface.
const LENGTH: float = 56.0

enum Kind { NONE, WORLD, UI }

var kind: Kind = Kind.NONE
## Où pointe la flèche, en pixels d'écran (sa pointe).
var tip: Vector2 = Vector2.ZERO
var ui_target: Control = null
var _t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

func clear() -> void:
	if kind != Kind.NONE:
		kind = Kind.NONE
		ui_target = null
		queue_redraw()

## La flèche juste au-dessus du dessin de cet objet de la carte : sans
## ambiguïté entre un buisson et le villageois à côté (recette du sprint 17).
func point_world(game: Node2D, node: Node2D) -> void:
	kind = Kind.WORLD
	ui_target = null
	tip = tip_for(game, node)
	# le haut d'un grand bâtiment peut sortir de l'écran : la flèche reste
	# visible, sur son dessin (sous le bandeau des ressources)
	var view: Vector2 = get_viewport_rect().size
	tip = tip.clamp(Vector2(24.0, 110.0), view - Vector2(24.0, 60.0))
	queue_redraw()

## Où se pose la pointe de la flèche pour cet objet, à l'écran (avant d'être
## ramenée dans l'écran).
static func tip_for(game: Node2D, node: Node2D) -> Vector2:
	var canvas: Transform2D = game.get_viewport().get_canvas_transform()
	# une ressource : la pointe dans sa zone cliquable, là où le clic droit
	# la vise (recette du sprint 17 : au bord du dessin, le clic partait à côté)
	if node is ResourceNode:
		var hit: Variant = _hit_point(node as ResourceNode)
		if hit != null:
			return canvas * (hit as Vector2)
	var sprite: Sprite2D = node.get("_sprite") as Sprite2D
	if sprite == null or not is_instance_valid(sprite) or sprite.texture == null:
		return canvas * node.position - Vector2(0.0, LIFT)
	var r: Rect2 = sprite.get_global_transform() * _drawn_rect(sprite)
	var top: Vector2 = canvas * Vector2(r.get_center().x, r.position.y)
	# un grand bâtiment (la Maison commune) : la flèche sur son mur, au-dessus
	# de son pied, plutôt qu'en haut du toit, souvent caché ou hors écran
	if node is Building and (canvas * node.position).y - top.y > BIG:
		return canvas * node.position - Vector2(0.0, BIG * 0.5)
	# un grand arbre : la flèche dans son feuillage, pas au-dessus de sa cime,
	# loin de son pied et souvent sous un panneau (recette du sprint 17)
	if node is ResourceNode and (canvas * r.end).y - top.y > BIG * 0.5:
		return canvas * Vector2(r.get_center().x, r.position.y + r.size.y * 0.4)
	return top - Vector2(0.0, GAP)

## Un point de la carte où un clic vise sûrement cette ressource : au milieu
## de sa zone cliquable (dans le haut du feuillage d'un grand arbre), ou null.
static func _hit_point(r: ResourceNode) -> Variant:
	var shape: PackedVector2Array = r.get_hit_shape()
	if shape.size() < 3:
		return null
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p: Vector2 in shape:
		lo = lo.min(p)
		hi = hi.max(p)
	var h: float = hi.y - lo.y
	# au milieu d'un buisson : même au plus haut du rebond, la pointe reste
	# dessus et l'on clique au bon endroit
	var local := Vector2((lo.x + hi.x) * 0.5, lo.y + (h * 0.4 if h > BIG * 0.5 else h * 0.5))
	if not Geometry2D.is_point_in_polygon(local, shape):
		local = Vector2((lo.x + hi.x) * 0.5, (lo.y + hi.y) * 0.5)
	return r.global_position + local

## Le rectangle vraiment dessiné d'un sprite, sans ses bords transparents :
## l'image d'un buisson a du vide au-dessus, la flèche montrait l'arbre
## voisin (recette du sprint 17). Gardé par image.
static var _used: Dictionary = {}

static func _drawn_rect(sprite: Sprite2D) -> Rect2:
	var full: Rect2 = sprite.get_rect()
	var tex: Texture2D = sprite.texture
	if sprite.region_enabled or sprite.hframes * sprite.vframes > 1:
		return full
	var key: int = tex.get_instance_id()
	if not _used.has(key):
		var img: Image = tex.get_image()
		_used[key] = img.get_used_rect() if img != null and not img.is_empty() else Rect2i(Vector2i.ZERO, tex.get_size())
	var used: Rect2i = _used[key]
	if used.size.x <= 0 or used.size.y <= 0:
		return full
	var pos := Vector2(used.position)
	if sprite.flip_h:
		pos.x = tex.get_width() - used.end.x
	if sprite.flip_v:
		pos.y = tex.get_height() - used.end.y
	return Rect2(full.position + pos, Vector2(used.size))

## Le cadre autour de ce bouton.
func point_ui(target: Control) -> void:
	kind = Kind.UI
	ui_target = target
	queue_redraw()

func _process(delta: float) -> void:
	_t += delta
	if kind != Kind.NONE:
		queue_redraw()

func _draw() -> void:
	match kind:
		Kind.WORLD:
			var y: float = tip.y - absf(sin(_t * 4.0)) * BOUNCE
			var p := Vector2(tip.x, y)
			var arrow := PackedVector2Array([p, p + Vector2(-16, -22), p + Vector2(-6, -22),
				p + Vector2(-6, -46), p + Vector2(6, -46), p + Vector2(6, -22), p + Vector2(16, -22)])
			draw_colored_polygon(arrow, COLOR)
			arrow.append(p)
			draw_polyline(arrow, OUTLINE, 2.0)
		Kind.UI:
			if ui_target == null or not is_instance_valid(ui_target) or not ui_target.is_visible_in_tree():
				return
			var r: Rect2 = ui_target.get_global_rect().grow(4.0 + 3.0 * absf(sin(_t * 4.0)))
			r.position -= get_global_rect().position
			draw_rect(r, OUTLINE, false, 5.0)
			draw_rect(r, COLOR, false, 3.0)

## Pour les tests : la pointe de la flèche, ou le bouton encadré.
func is_pointing() -> bool:
	return kind != Kind.NONE
