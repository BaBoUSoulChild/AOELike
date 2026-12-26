extends Node

class_name Caravan

## Le marchand de passage (#87) : une fois la monnaie découverte et un marché
## ouvert, il vient de temps en temps du bord de la carte avec son âne, tient
## son étal au marché, puis repart. Il vend contre des pièces ce qu'on ne
## trouve pas au village, et achète une ressource. Réglages, marchandises et
## prix : resources/marchand.cfg.
##
## Le marchand et l'âne sont des figurants (Extra) : rien ne les vise. Il ne
## se met pas en route tant que des pillards sont sur la carte, et repart si
## le marché tombe.

signal came
signal settled
signal went

const PATH: String = "res://resources/marchand.cfg"
const MERCHANT: String = "marchand"
const DONKEY: String = "ane"
const DONKEY_FRAME: Vector2 = Vector2(96.0, 100.0)
const DONKEY_FOOT: Vector2 = Vector2(48.0, 97.0)
const TECHNIQUE: String = "monnaie"
const SIDES: Array[String] = ["nord", "est", "sud", "ouest"]
## L'âne suit à quelques pas, et s'arrête à côté de lui.
const BEHIND: float = 62.0
const BESIDE: Vector2 = Vector2(64.0, 14.0)
## Pas de chemin depuis le bord : on réessaie plus tard.
const RETRY: float = 60.0

enum Phase { AWAY, COMING, TRADING, LEAVING }

static var _cfg: ConfigFile = null

var game: Node2D = null
var phase: Phase = Phase.AWAY
## Secondes avant qu'il se mette en route, puis avant qu'il reparte.
var left: float = 0.0
## Les marchandises de ce passage (« vente.or »…), et celles déjà conclues.
var offers: Array[String] = []
var done: Array[String] = []
var merchant: Extra = null
var donkey: Extra = null
var _market: Market = null
var _from: Vector2 = Vector2.INF
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

# -------------------------------------------------------------------------------
# Les réglages
# -------------------------------------------------------------------------------
static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Marchand illisible (%s) : erreur %d" % [PATH, err])
	return _cfg

static func num(key: String, fallback: float) -> float:
	return float(cfg().get_value("passage", key, fallback))

static func mint_cost() -> Dictionary:
	return (cfg().get_value("frappe", "cout", {"metal": 5}) as Dictionary).duplicate()

static func mint_coins() -> int:
	return int(cfg().get_value("frappe", "pieces", 10))

static func is_sale(id: String) -> bool:
	return id.begins_with("vente.")

static func value(id: String, key: String, fallback: Variant) -> Variant:
	return cfg().get_value(id, key, fallback)

## Le cours de ce qui s'échange (Trade) : la ressource vendue ou achetée ; 1
## pour une marchandise rare, au prix fixe.
static func rate(id: String) -> float:
	for res: String in value(id, "stock" if is_sale(id) else "cout", {}):
		return Trade.index(res)
	return 1.0

## Les pièces qu'il donne pour ce qu'il achète.
static func payment(id: String) -> int:
	return maxi(1, roundi(float(value(id, "pieces", 1)) * rate(id)))

## Ce qu'on donne pour cette marchandise.
static func price(id: String) -> Dictionary:
	if is_sale(id):
		return {"pieces": maxi(1, roundi(float(value(id, "prix", 1)) * rate(id)))}
	return (value(id, "cout", {}) as Dictionary).duplicate()

## « Un livre savant contre 12 pièces », « 150 bois contre 6 pièces ».
static func text(id: String) -> String:
	if is_sale(id):
		return "%s contre %s" % [value(id, "nom", id), Costs.text(price(id))]
	return "%s contre %s" % [Costs.text(price(id)), Costs.text({"pieces": payment(id)})]

static func ids(kind: String) -> Array[String]:
	var out: Array[String] = []
	for s: String in cfg().get_sections():
		if s.begins_with(kind + "."):
			out.append(s)
	return out

# -------------------------------------------------------------------------------
# Le passage
# -------------------------------------------------------------------------------
func setup(g: Node2D) -> void:
	game = g
	left = num("premiere", 60.0)
	_rng.randomize()

## La monnaie est connue, un marché est ouvert, et l'histoire d'Ewen ne se
## joue pas en ce moment.
func is_awaited() -> bool:
	return Techniques.is_known(TECHNIQUE) and open_market() != null \
		and not (game.tutorial is StoryGuide and game.tutorial.active)

func open_market() -> Market:
	for b: Building in game._buildings:
		if b is Market and b.is_own() and (b as Market).is_open():
			return b as Market
	return null

func is_trading() -> bool:
	return phase == Phase.TRADING

func _process(delta: float) -> void:
	tick(delta)

func tick(delta: float) -> void:
	match phase:
		Phase.AWAY:
			if not is_awaited():
				return
			left -= delta
			if left <= 0.0 and not _start():
				left = RETRY
		Phase.COMING:
			if not _market_stands():
				leave()
			elif merchant.is_there():
				_settle()
		Phase.TRADING:
			left -= delta
			if left <= 0.0 or not _market_stands():
				leave()
		Phase.LEAVING:
			if merchant == null or not is_instance_valid(merchant) or merchant.is_there():
				_vanish()

func _market_stands() -> bool:
	return _market != null and is_instance_valid(_market) and _market.is_open()

## Il se met en route, d'un bord relié au marché par la terre ferme.
func _start() -> bool:
	if game.raids != null and game.raids.foes_left() > 0:
		return false
	_market = open_market()
	var goal: Vector2 = _stall(_market)
	var sides: Array[String] = SIDES.duplicate()
	for i in sides.size():
		var j: int = _rng.randi_range(i, sides.size() - 1)
		var keep: String = sides[i]
		sides[i] = sides[j]
		sides[j] = keep
	for side: String in sides:
		var from: Vector2 = _edge(side)
		var path: PackedVector2Array = game.path_grid.find_path(from, goal)
		if path.is_empty() or path[-1].distance_to(goal) > 220.0:
			continue
		_from = from
		_draw_offers()
		_appear(from)
		_send(path)
		phase = Phase.COMING
		came.emit()
		return true
	return false

func _stall(market: Market) -> Vector2:
	var t: Vector2i = game.spawn_tile(market)
	return game._tile_to_screen(t.x, t.y)

## Une case libre près de la pointe de ce côté, sur la terre ferme.
func _edge(side: String) -> Vector2:
	var inset: int = Raids.EDGE_INSET
	var far: Vector2i = Vector2i(game.MAP_W - 1 - inset, game.MAP_H - 1 - inset)
	var tile: Vector2i = {"nord": Vector2i(inset, inset), "est": Vector2i(far.x, inset), "sud": far}.get(side, Vector2i(inset, far.y))
	var at: Vector2 = game._tile_to_screen(tile.x, tile.y)
	if game.is_water_tile(tile):
		at = game.land_point(at, game._town_center.position)
	var c: Vector2i = game.path_grid.nearest_free(PathGrid.cell_of(at))
	return PathGrid.cell_center(c) if game.path_grid.in_bounds(c) else at

func _appear(at: Vector2) -> void:
	merchant = Extra.new(MERCHANT)
	merchant.position = at
	donkey = Extra.new(DONKEY)
	donkey.frame = DONKEY_FRAME
	donkey.foot = DONKEY_FOOT
	donkey.position = at
	game._units_container.add_child(merchant)
	game._units_container.add_child(donkey)

## Les deux suivent le même chemin ; l'âne part quelques pas derrière.
func _send(path: PackedVector2Array) -> void:
	var speed: float = num("vitesse", 3.2) * Echelle.pixels_per_ground_metre(Vector2(1.0, 0.5))
	merchant.walk(path, speed)
	var back: Vector2 = (merchant.position - path[0]).normalized() * BEHIND if path.size() > 0 else Vector2.ZERO
	var after: PackedVector2Array = path.duplicate()
	after[-1] = path[-1] + BESIDE
	donkey.position = merchant.position + back
	donkey.walk(after, speed)

func _draw_offers() -> void:
	done.clear()
	offers = _pick(ids("vente").filter(_is_useful), int(num("ventes", 3.0)))
	offers.append_array(_pick(ids("achat"), int(num("achats", 1.0))))

func _pick(from: Array, n: int) -> Array[String]:
	var pool: Array = from.duplicate()
	var out: Array[String] = []
	while out.size() < n and not pool.is_empty():
		out.append(str(pool.pop_at(_rng.randi_range(0, pool.size() - 1))))
	return out

func _is_useful(id: String) -> bool:
	match str(value(id, "besoin", "")):
		"recherche":
			return Techniques.current != ""
		"forge":
			return not game.forges().is_empty()
	return true

func _settle() -> void:
	phase = Phase.TRADING
	left = num("sejour", 240.0)
	merchant.face_along(Vector2(0.0, 1.0))
	settled.emit()

## Il remballe : son temps est écoulé, ou le marché est tombé.
func leave() -> void:
	phase = Phase.LEAVING
	offers.clear()
	var path: PackedVector2Array = game.path_grid.find_path(merchant.position, _from)
	if not path.is_empty():
		_send(path)
	went.emit()

func _vanish() -> void:
	for e: Extra in [merchant, donkey]:
		if e != null and is_instance_valid(e):
			e.vanish()
	merchant = null
	donkey = null
	_market = null
	phase = Phase.AWAY
	left = _rng.randf_range(num("attente_min", 480.0), num("attente_max", 840.0))

## Une marchandise est-elle encore à prendre ?
func has_offer(id: String) -> bool:
	return is_trading() and offers.has(id) and not done.has(id) and (not is_sale(id) or _is_useful(id))

func conclude(id: String) -> void:
	done.append(id)

## Pour la fiche du marché : où en est-il ?
func status() -> String:
	match phase:
		Phase.COMING:
			return "en chemin"
		Phase.TRADING:
			var s: int = ceili(left)
			@warning_ignore("integer_division")
			return "là encore %d:%02d" % [s / 60, s % 60]
	return "de passage bientôt" if is_awaited() and left < 60.0 else "sur les routes"

# -------------------------------------------------------------------------------
# La sauvegarde : au marché, il y est encore ; en chemin, il repart du bord
# -------------------------------------------------------------------------------
func to_dict() -> Dictionary:
	var d: Dictionary = {"temps": left, "present": is_trading()}
	if phase == Phase.COMING:
		d["temps"] = 0.0
	elif phase == Phase.LEAVING:
		d["temps"] = num("attente_min", 480.0)
	if is_trading():
		d["offres"] = offers.duplicate()
		d["conclues"] = done.duplicate()
		d["bord"] = SaveGame.v2(_from)
	return d

func load_dict(d: Dictionary) -> void:
	if d.is_empty():
		return
	left = float(d.get("temps", left))
	if not bool(d.get("present", false)):
		return
	_market = open_market()
	if _market == null:
		left = num("attente_min", 480.0)
		return
	for id: Variant in d.get("offres", []):
		if cfg().has_section(str(id)):
			offers.append(str(id))
	for id: Variant in d.get("conclues", []):
		done.append(str(id))
	_from = SaveGame.to_v2(d.get("bord", [])) if d.has("bord") else _edge("nord")
	var at: Vector2 = _stall(_market)
	_appear(at)
	donkey.position = at + BESIDE
	phase = Phase.TRADING
