class_name UiScale
extends RefCounted

## Taille de l'interface (retour du test de la V1 sur un écran 2K).
##
## Le jeu est dessiné pour 960 × 540 et agrandi pour remplir la fenêtre
## (mode « canvas_items ») : sans réglage, un écran 2K (2560 × 1440) grossit
## tout ×2,67, et les textes et les panneaux mangent l'écran. Ici, au-delà
## d'une certaine taille, l'interface grossit moins vite que l'écran : un
## grand écran montre plus de carte, avec des textes de taille raisonnable.
##
## « Grande » : comme avant (tout l'écran à 540 pixels de haut).
## « Moyenne » (par défaut) : au moins ×4/3 (le 1280 × 720 ne change pas),
##   et au plus l'échelle qui fait 810 pixels de haut.
## « Petite » : au moins ×1, au plus l'échelle qui fait 1080 pixels de haut.

enum Size { LARGE, MEDIUM, SMALL }
const LABELS: Array[String] = ["Grande", "Moyenne", "Petite"]
const BASE: Vector2 = Vector2(960, 540)
## Hauteur visée (en pixels du jeu) et agrandissement minimal, par taille.
const TARGET_HEIGHT: Array[float] = [540.0, 810.0, 1080.0]
const MIN_SCALE: Array[float] = [1.0, 4.0 / 3.0, 1.0]

## L'agrandissement voulu pour une fenêtre de cette taille (en pixels de
## l'écran) : jamais plus que celui qui remplit la fenêtre en 960 × 540.
## `pixel_ratio` : pixels de l'écran par pixel « CSS » (2 ou 3 sur un
## téléphone) ; la règle se calcule en pixels CSS, pour qu'un téléphone
## à l'écran très fin ne prenne pas une interface minuscule.
static func scale_for(window: Vector2, size: Size, pixel_ratio: float = 1.0) -> float:
	var fill: float = minf(window.x / BASE.x, window.y / BASE.y)
	if fill <= 0.0:
		return 1.0
	var ratio: float = maxf(1.0, pixel_ratio)
	# la hauteur utile : celle d'un écran 16:9 qui tiendrait dans la fenêtre
	var useful_h: float = fill * BASE.y / ratio
	var want: float = maxf(MIN_SCALE[size], useful_h / TARGET_HEIGHT[size]) * ratio
	return minf(fill, want)

## Le facteur à donner à la fenêtre : Godot multiplie déjà par « fill ».
static func factor_for(window: Vector2, size: Size, pixel_ratio: float = 1.0) -> float:
	var fill: float = minf(window.x / BASE.x, window.y / BASE.y)
	return 1.0 if fill <= 0.0 else scale_for(window, size, pixel_ratio) / fill

static var _connected: bool = false

## Applique la taille choisie, et la réapplique quand la fenêtre change.
static func apply(tree: SceneTree) -> void:
	var root: Window = tree.root
	if not _connected:
		_connected = true
		root.size_changed.connect(func() -> void: _update(root))
	_update(root)

static func _update(root: Window) -> void:
	var ratio: float = 1.0
	if OS.has_feature("web"):
		ratio = DisplayServer.screen_get_scale()
	var f: float = factor_for(Vector2(root.size), Settings.ui_size as Size, ratio)
	if not is_equal_approx(root.content_scale_factor, f):
		root.content_scale_factor = f
