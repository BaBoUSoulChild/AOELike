extends Node2D

class_name LodLayer

## Vue de loin (#128) : sous LOD_ZOOM, un personnage ne fait plus que
## quelques pixels. Chacun reçoit une pastille de couleur (bleue pour les
## siens, plus claire pour les sélectionnés ; brune pour le gibier, rouge pour
## les sangliers et l'ennemi), et les petites ressources (or, pierre, baies)
## une icône. Pastilles et icônes gardent la même taille à l'écran.

## Zoom sous lequel la vue de loin s'affiche. 0,3 depuis la recette du
## sprint 14 : à 0,45, un seul cran de molette depuis le zoom de départ (0,5)
## basculait déjà en pastilles, alors qu'un villageois y mesure encore 20 px.
const LOD_ZOOM: float = 0.3
## Rayon d'une pastille et taille d'une icône, en pixels d'écran.
const DOT_RADIUS: float = 5.0
const ICON_SIZE: float = 16.0
const COLOR_OWN: Color = Color(0.3, 0.6, 1.0)
const COLOR_SELECTED: Color = Color(0.85, 0.95, 1.0)
const COLOR_GAME: Color = Color(0.72, 0.55, 0.3)
const COLOR_HOSTILE: Color = Color(0.95, 0.25, 0.2)
const COLOR_OUTLINE: Color = Color(0.05, 0.05, 0.08, 0.9)

var game: Node = null

func _ready() -> void:
	z_index = 50
	visible = false

## Vrai si la vue de loin s'affiche à ce zoom.
static func is_far(zoom: float) -> bool:
	return zoom < LOD_ZOOM

func _process(_delta: float) -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	visible = cam != null and is_far(cam.zoom.x)
	if visible:
		queue_redraw()

## Couleur de la pastille d'un personnage.
static func dot_color(u: Unit) -> Color:
	if u.faction == Unit.Faction.PLAYER:
		return COLOR_SELECTED if u.is_selected else COLOR_OWN
	if u.faction == Unit.Faction.ENEMY or u is Boar:
		return COLOR_HOSTILE
	return COLOR_GAME

## Icône d'une ressource vue de loin ; null pour un arbre (assez grand pour
## se voir) ou un champ.
static func icon_for(n: ResourceNode) -> Texture2D:
	if n.is_depleted() or n.farm != null:
		return null
	match n.resource_type:
		ResourceNode.Type.GOLD:
			return preload("res://assets/shared/ui/icon_gold.png")
		ResourceNode.Type.STONE:
			return preload("res://assets/shared/ui/icon_stone.png")
		ResourceNode.Type.FOOD:
			return preload("res://assets/shared/ui/icon_food.png") if n.berries else null
	return null

func _draw() -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	if cam == null:
		return
	var k: float = 1.0 / cam.zoom.x
	# seulement ce qui est à l'écran (index spatial, #130)
	var view: Rect2 = Rect2(cam.get_screen_center_position() - get_viewport_rect().size * 0.5 * k,
		get_viewport_rect().size * k).grow(ICON_SIZE * 2.0 * k)
	var res: Array = ResourceNode.index.in_rect(view) if ResourceNode.index != null \
		else get_tree().get_nodes_in_group(ResourceNode.GROUP)
	for node: Variant in res:
		if not is_instance_valid(node) or not view.has_point((node as Node2D).position):
			continue
		var n := node as ResourceNode
		var icon: Texture2D = icon_for(n) if n != null else null
		if icon != null:
			var size: Vector2 = Vector2(ICON_SIZE, ICON_SIZE) * k
			draw_texture_rect(icon, Rect2(n.position - Vector2(size.x * 0.5, size.y * 1.2), size), false)
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		var u := node as Unit
		if u == null or u.is_dead() or not u.visible or not view.has_point(u.position):
			continue
		var at: Vector2 = u.position + Vector2(0.0, -DOT_RADIUS * k)
		draw_circle(at, (DOT_RADIUS + 1.5) * k, COLOR_OUTLINE)
		draw_circle(at, DOT_RADIUS * k, dot_color(u))
