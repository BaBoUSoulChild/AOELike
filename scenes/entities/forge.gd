extends Workshop

class_name Forge

## La forge (#86) : on y forge des armes et des armures en métal céleste
## pour les soldats, les archers et les chevaliers. Elle se débloque par la technique
## « Forge du métal céleste » de la bibliothèque (#85). Un forgeron y entre
## (clic droit) ; il travaille selon sa force de construction (#62). Chaque
## pièce commandée (fiche de la forge) est payée tout de suite, en métal
## céleste et en or, puis forgée à son tour. Les pièces finies attendent à la
## forge : un soldat, un archer ou un chevalier vient prendre ce qui lui manque (clic
## droit sur la forge). Prix, travail, bonus : [forge] de batiments.cfg.

signal item_forged(forge: Forge, kind: String)

## Les pièces : l'arme et l'armure.
const KINDS: Array[String] = ["arme", "armure"]
## Ceux qui portent l'équipement de la forge.
const WEARERS: Array[String] = ["soldat", "archer", "chevalier"]
const NAMES: Dictionary = {"arme": "arme", "armure": "armure"}

## Dessins au nouveau style, tirés par tools/pixel-art/make_forge_v2.py, à la
## bonne taille (emprise de 3 tuiles, échelle 1) : toile 440 × 400, centre de
## l'emprise en (220, 270).
const TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/forge/forge.png"),
	preload("res://assets/civilizations/bretons/buildings/forge/forge_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/forge/forge_burning.png"),
	preload("res://assets/civilizations/bretons/buildings/forge/forge_ruin.png"),
]
const CANVAS: Vector2 = Vector2(440, 400)
const ANCHOR: Vector2 = Vector2(220, 270)
const FIRE_SPOTS: Array[Vector2] = [Vector2(224.0, 113.0), Vector2(263.0, 142.0)]
const HIT_SPRITE: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(-21.0, -243.0), Vector2(6.4, -265.3), Vector2(9.0, -264.0),
	Vector2(35.0, -243.0), Vector2(129.0, -113.0), Vector2(193.0, 0.0), Vector2(193.0, 1.0), Vector2(0.5, 97.2), Vector2(-192.0, 1.0)]
const HIT_RUIN: Array[Vector2] = [Vector2(-192.0, 0.0), Vector2(-17.0, -107.0), Vector2(-7.0, -112.0), Vector2(6.5, -118.2),
	Vector2(14.0, -115.0), Vector2(30.2, -107.5), Vector2(193.0, 0.0), Vector2(193.0, 1.0), Vector2(0.5, 97.2), Vector2(-192.0, 1.0)]

## Les pièces commandées, dans l'ordre, et le travail déjà fourni sur la
## première.
var orders: Array[String] = []
var forged: float = 0.0
## Les pièces finies qui attendent leur porteur.
var stock: Dictionary = {"arme": 0, "armure": 0}

func _init() -> void:
	type_id = "forge"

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
	return 262.0

## Devant le côté droit de la cour (25/12) : à sa pointe, on se tenait devant
## le métal posé là, souvent contre la clôture du champ voisin. Si quelque
## chose bouche ce côté, la pointe.
const DOOR: Vector2 = Vector2(110.0, 68.0)
## L'écart entre deux personnes devant la forge, le long de la cour.
const DOOR_STEP: Vector2 = Vector2(48.0, -24.0)

func door() -> Vector2:
	var side: Vector2 = position + DOOR
	return super.door() if _is_blocked(side) else side

## Où ce porteur vient prendre sa pièce : devant la forge, à côté de ceux qui
## y sont déjà arrêtés.
func pickup_spot(h: Human) -> Vector2:
	var at: Vector2 = door()
	for k: int in [0, 1, -1]:
		var spot: Vector2 = at + DOOR_STEP * k
		if not _is_blocked(spot) and not _is_taken(spot, h):
			return spot
	return at

func _is_blocked(spot: Vector2) -> bool:
	return PathGrid.current != null and PathGrid.current.is_blocked_at(spot)

func _is_taken(spot: Vector2, h: Human) -> bool:
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		var u := node as Unit
		if u != null and u != h and u.visible and u.is_settled() \
				and Unit._diamond_norm(u.position - spot, Unit.PERSONAL_SPACE) < 1.0:
			return true
	return false

func places_key() -> String:
	return "forgerons"

func activity() -> String:
	return Life.BUILD

func worker_rate(h: Human) -> float:
	return h.forge_rate()

static func sheet() -> Dictionary:
	return BuildingCatalog.sheet("forge")

## Le prix d'une pièce.
static func item_cost(kind: String) -> Dictionary:
	var c: Variant = sheet().get("cout_" + kind, {})
	return (c as Dictionary).duplicate() if c is Dictionary else {}

## Le travail d'une pièce : un forgeron en fournit autant par seconde que sa
## force de construction (villageois 1, artisan 10).
static func item_work(kind: String) -> float:
	return maxf(1.0, float(sheet().get("travail_" + kind, 120.0)))

## Le bonus de l'arme (attaque) ou de l'armure (défense) : ×1,3.
static func bonus(kind: String) -> float:
	return float(sheet().get("bonus_" + kind, 1.3))

## Commande une pièce (déjà payée par la partie).
func order(kind: String) -> void:
	if kind in KINDS:
		orders.append(kind)

## Part du travail de la pièce en cours, de 0 à 1.
func ratio() -> float:
	return clampf(forged / item_work(orders[0]), 0.0, 1.0) if not orders.is_empty() else 0.0

## Le forgeron travaille : rend la pièce finie, ou « ».
func advance(delta: float) -> String:
	if orders.is_empty() or delta <= 0.0:
		return ""
	forged += work_rate() * delta
	if forged < item_work(orders[0]):
		return ""
	var kind: String = orders.pop_front()
	forged = 0.0
	stock[kind] = int(stock.get(kind, 0)) + 1
	item_forged.emit(self, kind)
	return kind

## Un porteur vient prendre ce qu'il lui faut : rend [arme, armure] données.
func hand_out(weapon: bool, armor: bool) -> Array[bool]:
	var got: Array[bool] = [false, false]
	if weapon and int(stock.get("arme", 0)) > 0:
		stock["arme"] = int(stock["arme"]) - 1
		got[0] = true
	if armor and int(stock.get("armure", 0)) > 0:
		stock["armure"] = int(stock["armure"]) - 1
		got[1] = true
	return got

func has_stock() -> bool:
	return int(stock.get("arme", 0)) + int(stock.get("armure", 0)) > 0

## « 2 armes et 1 armure », « rien ».
func stock_text() -> String:
	var parts: Array[String] = []
	for kind: String in KINDS:
		var n: int = int(stock.get(kind, 0))
		if n > 0:
			parts.append("%d %s%s" % [n, NAMES[kind], "s" if n > 1 else ""])
	return " et ".join(PackedStringArray(parts)) if not parts.is_empty() else "rien"

func to_dict() -> Dictionary:
	return {"commandes": orders.duplicate(), "forge": forged, "reserve": stock.duplicate()}

func load_dict(d: Dictionary) -> void:
	orders.clear()
	for k: Variant in d.get("commandes", []):
		order(str(k))
	forged = float(d.get("forge", 0.0))
	var st: Variant = d.get("reserve", {})
	if st is Dictionary:
		for kind: String in KINDS:
			stock[kind] = int((st as Dictionary).get(kind, 0))
