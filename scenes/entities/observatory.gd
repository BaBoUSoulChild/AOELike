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
	preload("res://assets/shared/buildings/observatory.png"),
	preload("res://assets/shared/buildings/observatory_damaged.png"),
	preload("res://assets/shared/buildings/observatory_burning.png"),
	preload("res://assets/shared/buildings/observatory_ruin.png"),
]
const CANVAS: Vector2 = Vector2(440, 480)
const ANCHOR: Vector2 = Vector2(220, 350)
const FIRE_SPOTS: Array[Vector2] = [Vector2(220.0, 157.0), Vector2(251.0, 123.0), Vector2(285.0, 143.0)]
const HIT_SPRITE: Array[Vector2] = [Vector2(-89.0, -237.0), Vector2(-84.0, -242.0), Vector2(0.5, -289.3), Vector2(10.0, -283.0),
	Vector2(53.3, -249.7), Vector2(64.0, -239.0), Vector2(72.0, -227.0), Vector2(193.4, 0.8), Vector2(0.5, 97.2), Vector2(-192.4, 0.8)]
const HIT_RUIN: Array[Vector2] = [Vector2(-73.0, -90.0), Vector2(-51.3, -103.7), Vector2(-9.0, -117.0), Vector2(-0.1, -118.3),
	Vector2(26.7, -115.8), Vector2(53.0, -110.0), Vector2(62.4, -105.3), Vector2(193.8, 0.6), Vector2(0.5, 97.2), Vector2(-192.8, 0.6)]

func _init() -> void:
	type_id = "observatoire"

func _state_textures() -> Array[Texture2D]:
	return TEXTURES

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
