extends Node2D

class_name ActionIcons

## Icône d'action (#151, bilan avant la V1) : au-dessus de chacun de vos
## humains, une petite pastille dit ce qu'il fait. Depuis le 19/12/2026 (choix
## du PO), elle montre ce qu'il vise plutôt que son outil : planches (bois),
## briques (pierre), pépites (or), panier (baies), gerbe (champ), cuisse
## (chasse), charpente (chantier), maison rapiécée (réparer, entretenir), écu
## fendu (combat), mur en feu (assaut d'un bâtiment), mannequin
## (entraînement), zzz (repos). Rien pour un humain sans ordre ou qui marche.
## Elle garde la même taille à l'écran à tous les zooms ; en vue de loin, elle
## se pose en haut à droite du médaillon du personnage (LodLayer).
## Le réglage « Icônes d'action » (écran titre et menu de la partie) la cache.

## Rayon de la pastille et taille de l'icône (18 × 18, montrée à l'échelle 1),
## en pixels de la fenêtre de jeu.
const BADGE_RADIUS: float = 12.0
const ICON_SIZE: float = 18.0
## Écart entre le haut de la tête et la pastille, en pixels d'écran.
const LIFT: float = 6.0
## Hauteur d'un humain à l'écran au zoom 1 (1,65 m, #124).
const HEAD: float = 50.0
## Pastille crème bordée de bois rosé, au nouveau style (pas de noir).
const BADGE_COLOR: Color = Color(0.98, 0.95, 0.89, 0.94)
const BADGE_BORDER: Color = Color(0.68, 0.46, 0.39, 1.0)

const TEXTURES: Dictionary = {
	"bois": preload("res://assets/shared/ui/action_bois.png"),
	"pierre": preload("res://assets/shared/ui/action_pierre.png"),
	"or": preload("res://assets/shared/ui/action_or.png"),
	"metal": preload("res://assets/shared/ui/action_metal.png"),
	"baies": preload("res://assets/shared/ui/action_baies.png"),
	"poisson": preload("res://assets/shared/ui/action_poisson.png"),
	"ble": preload("res://assets/shared/ui/action_ble.png"),
	"viande": preload("res://assets/shared/ui/action_viande.png"),
	"chantier": preload("res://assets/shared/ui/action_chantier.png"),
	"reparation": preload("res://assets/shared/ui/action_reparation.png"),
	"ennemi": preload("res://assets/shared/ui/action_ennemi.png"),
	"siege": preload("res://assets/shared/ui/action_siege.png"),
	"entrainement": preload("res://assets/shared/ui/action_entrainement.png"),
	"repos": preload("res://assets/shared/ui/action_repos.png"),
}

## Le bord de la pastille, en pixels de la fenêtre de jeu.
const BORDER: float = 1.5
## La pastille toute faite (Pixels) : redessinée à chaque image.
static var _badge: ImageTexture = null

var game: Node = null

func _ready() -> void:
	if _badge == null:
		_badge = Pixels.medal_texture(roundi((BADGE_RADIUS + BORDER) * 2.0), 1, BADGE_COLOR, BADGE_BORDER)
	z_index = 60  # au-dessus de la vue de loin (50)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(_delta: float) -> void:
	visible = Settings.action_icons
	if visible:
		queue_redraw()

## L'icône de ce que fait cet humain, ou null.
static func icon_for(h: Human) -> Texture2D:
	return TEXTURES.get(h.activity(), null)

## Où se pose le centre de la pastille pour ce zoom : au-dessus de la tête ;
## en vue de loin, en haut à droite du médaillon.
static func badge_center(h: Human, zoom: float) -> Vector2:
	var k: float = 1.0 / zoom
	if LodLayer.is_far(zoom) and LodLayer.head_for(h) != null:
		return LodLayer.medal_center(h, zoom) + Vector2(LodLayer.MEDAL_RADIUS + 4.0, -LodLayer.MEDAL_RADIUS) * k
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
		var disc: Vector2 = Vector2.ONE * (BADGE_RADIUS + BORDER) * 2.0 * k
		draw_texture_rect(_badge, Rect2(at - disc * 0.5, disc), false)
		var size: Vector2 = Vector2(ICON_SIZE, ICON_SIZE) * k
		draw_texture_rect(tex, Rect2(at - size * 0.5, size), false)
