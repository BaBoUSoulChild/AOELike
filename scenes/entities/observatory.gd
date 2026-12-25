extends Workshop

class_name Observatory

## L'observatoire (#78) : une tour de pierre à coupole, d'où un astronome
## voit venir les apocalypses. Il se débloque par la technique
## « Astronomie » de la bibliothèque (#85). L'astronome y entre (clic droit)
## s'il est assez intelligent. Tant qu'il y est, l'observatoire annonce
## chaque vraie apocalypse plusieurs jours avant, avec sa force et sa zone
## exacte ; une alerte sur dix est fausse (décision du PO). Il remplace alors
## la sorcière de la forêt, qui n'annonce plus rien. Prix, places, avance,
## fausses alertes : [observatoire] de batiments.cfg.

## Dessins au nouveau style, tirés par tools/pixel-art/make_observatory_v2.py,
## à la bonne taille (emprise de 3 tuiles, échelle 1) : toile 440 × 480,
## centre de l'emprise en (220, 350).
const TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/observatory/observatory.png"),
	preload("res://assets/civilizations/bretons/buildings/observatory/observatory_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/observatory/observatory_burning.png"),
	preload("res://assets/civilizations/bretons/buildings/observatory/observatory_ruin.png"),
]
const CANVAS: Vector2 = Vector2(440, 480)
const ANCHOR: Vector2 = Vector2(220, 350)
const FIRE_SPOTS: Array[Vector2] = [Vector2(220.0, 157.0), Vector2(251.0, 123.0), Vector2(285.0, 143.0)]
const HIT_SPRITE: Array[Vector2] = [Vector2(-89.0, -237.0), Vector2(-86.7, -240.5), Vector2(0.5, -289.3), Vector2(10.0, -283.0),
	Vector2(53.3, -249.7), Vector2(64.0, -239.0), Vector2(72.0, -227.0), Vector2(193.4, 0.8), Vector2(0.5, 97.2), Vector2(-192.4, 0.8)]
const HIT_RUIN: Array[Vector2] = [Vector2(-73.0, -90.0), Vector2(-51.3, -103.7), Vector2(-9.0, -117.0), Vector2(-0.1, -118.3),
	Vector2(26.7, -115.8), Vector2(53.0, -110.0), Vector2(62.4, -105.3), Vector2(193.8, 0.6), Vector2(0.5, 97.2), Vector2(-192.8, 0.6)]

## Ce qui bouge (même script) : la lunette, quand un astronome observe ; les
## cercles de la sphère armillaire et l'éclat de l'étoile, toujours.
const TEX_LUNETTE: Texture2D = preload("res://assets/civilizations/bretons/buildings/observatory/motion_lunette.png")
const TEX_ARMILLARY: Texture2D = preload("res://assets/civilizations/bretons/buildings/observatory/motion_armillary.png")
const TEX_GLINT: Texture2D = preload("res://assets/civilizations/bretons/buildings/observatory/motion_star_glint.png")
const LUNETTE_AT: Vector2 = Vector2(122.0, 82.0)
const ARMILLARY_AT: Vector2 = Vector2(237.0, 336.0)
const GLINT_AT: Vector2 = Vector2(208.0, 59.0)
## La lunette, de la plus basse (0) à la plus haute (15).
const LUNETTE_FRAMES: int = 16
const LUNETTE_REST: int = 7
const LUNETTE_STEP: float = 0.11
const ARMILLARY_FRAMES: int = 24
const ARMILLARY_STEP: float = 0.18
const GLINT_FRAMES: int = 6
const GLINT_STEP: float = 0.09
const GLINT_PAUSE: float = 3.2

func _init() -> void:
	type_id = "observatoire"

func _state_textures() -> Array[Texture2D]:
	return TEXTURES

func _make_motions() -> Array[BuildingMotion]:
	var turn: Array[Vector2] = []
	for i: int in ARMILLARY_FRAMES:
		turn.append(Vector2(i, ARMILLARY_STEP))
	var glint: Array[Vector2] = [Vector2(0, GLINT_PAUSE)]
	for i: int in range(1, GLINT_FRAMES):
		glint.append(Vector2(i, GLINT_STEP))
	return [
		BuildingMotion.machine(TEX_LUNETTE, LUNETTE_AT, LUNETTE_FRAMES, _lunette_poses(), is_watching),
		BuildingMotion.machine(TEX_ARMILLARY, ARMILLARY_AT, ARMILLARY_FRAMES, turn),
		BuildingMotion.machine(TEX_GLINT, GLINT_AT, GLINT_FRAMES, glint),
	]

## Il cherche haut dans le ciel, s'arrête sur un astre, redescend vers
## l'horizon, puis revient au repos.
static func _lunette_poses() -> Array[Vector2]:
	var out: Array[Vector2] = [Vector2(LUNETTE_REST, 1.2)]
	var at: int = LUNETTE_REST
	for stop: Vector2 in [Vector2(LUNETTE_FRAMES - 1, 2.2), Vector2(10, 1.4), Vector2(0, 1.8), Vector2(LUNETTE_REST, 0.4)] as Array[Vector2]:
		while at != int(stop.x):
			at += signi(int(stop.x) - at)
			out.append(Vector2(at, LUNETTE_STEP))
		out[-1].y = stop.y
	return out

func _drawing_tiles() -> int:
	return 3

func _sprite_scale() -> float:
	return 1.0

func _sprite_offset() -> Vector2:
	return CANVAS / 2.0 - ANCHOR

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 300.0

func places_key() -> String:
	return "astronomes"

## Observer le ciel, c'est étudier : il y gagne de l'intelligence (#64).
func activity() -> String:
	return Life.RESEARCH

static func num(key: String, fallback: float) -> float:
	return float(BuildingCatalog.sheet("observatoire").get(key, fallback))

## L'intelligence qu'il faut pour lire le ciel.
static func min_intelligence() -> float:
	return num("intelligence_min", 5.0)

static func can_read_sky(h: Human) -> bool:
	return h != null and h.stats != null and h.stats.get_stat("intelligence") >= min_intelligence()

## Celui qui observe le ciel, ou null.
func astronomer() -> Human:
	_prune()
	return workers[0] if not workers.is_empty() else null

## Quelqu'un observe. Même quand il se repose : une vraie apocalypse n'est
## jamais ratée (décision du PO).
func is_watching() -> bool:
	return is_open() and astronomer() != null

## Ce qu'il annonce (Apocalypses.seer).
static func seer_info() -> Dictionary:
	return {"nom": "L'observatoire", "avance": num("avance", 1800.0), "fausses": num("fausses", 0.1), "precis": true}
