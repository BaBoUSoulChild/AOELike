extends Node2D

class_name ActionIcons

## Icône d'action (#151, bilan avant la V1) : au-dessus de chacun de vos
## humains, une petite pastille dit ce qu'il fait : hache (bois), panier
## (nourriture), pioche (or, pierre), marteau (construire, réparer,
## entretenir), zzz (repos), épée (combat, entraînement). Rien pour un humain
## sans ordre ou qui marche. Elle garde la même taille à l'écran à tous les
## zooms, vue de loin comprise (au-dessus de la pastille du personnage).
## Le réglage « Icônes d'action » (écran titre et menu de la partie) la cache.

## Rayon de la pastille et taille de l'icône, en pixels d'écran.
const BADGE_RADIUS: float = 13.0
const ICON_SIZE: float = 20.0
## Écart entre le haut de la tête et la pastille, en pixels d'écran.
const LIFT: float = 6.0
## Hauteur d'un humain à l'écran au zoom 1 (1,65 m, #124).
const HEAD: float = 50.0
const BADGE_COLOR: Color = Color(0.08, 0.07, 0.06, 0.78)
const BADGE_BORDER: Color = Color(0.85, 0.7, 0.35, 0.9)

const TEXTURES: Dictionary = {
	"hache": preload("res://assets/shared/ui/action_hache.png"),
	"panier": preload("res://assets/shared/ui/action_panier.png"),
	"pioche": preload("res://assets/shared/ui/action_pioche.png"),
	"marteau": preload("res://assets/shared/ui/action_marteau.png"),
	"repos": preload("res://assets/shared/ui/action_repos.png"),
	"epee": preload("res://assets/shared/ui/action_epee.png"),
}

var game: Node = null

func _ready() -> void:
	z_index = 60  # au-dessus de la vue de loin (50)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(_delta: float) -> void:
	visible = Settings.action_icons
	if visible:
		queue_redraw()

## L'icône de ce que fait cet humain, ou null.
static func icon_for(h: Human) -> Texture2D:
	return TEXTURES.get(h.activity(), null)

## Où se pose le centre de la pastille, au-dessus de la tête (ou de la
## pastille de la vue de loin), pour ce zoom.
static func badge_center(h: Human, zoom: float) -> Vector2:
	var k: float = 1.0 / zoom
	var above_head: float = HEAD + (LIFT + BADGE_RADIUS) * k
	var above_dot: float = (LodLayer.DOT_RADIUS * 2.0 + LIFT + BADGE_RADIUS) * k
	return h.position - Vector2(0.0, maxf(above_head, above_dot))

func _draw() -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	if cam == null or game == null:
		return
	var k: float = 1.0 / cam.zoom.x
	var view: Rect2 = Rect2(cam.get_screen_center_position() - get_viewport_rect().size * 0.5 * k,
		get_viewport_rect().size * k).grow(40.0 * k)
	for h: Human in game._villagers:
		if not is_instance_valid(h) or h.is_dead() or not h.visible or h.faction != Unit.Faction.PLAYER \
				or not view.has_point(h.position):
			continue
		var tex: Texture2D = icon_for(h)
		if tex == null:
			continue
		var at: Vector2 = badge_center(h, cam.zoom.x)
		draw_circle(at, (BADGE_RADIUS + 1.5) * k, BADGE_BORDER)
		draw_circle(at, BADGE_RADIUS * k, BADGE_COLOR)
		var size: Vector2 = Vector2(ICON_SIZE, ICON_SIZE) * k
		draw_texture_rect(tex, Rect2(at - size * 0.5, size), false)
