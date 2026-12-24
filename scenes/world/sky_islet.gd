extends RefCounted

class_name SkyIslet

## Le second îlot (mode Histoire, quêtes 9 et 10) : le camp de Kevin sur la
## pierre tombée du ciel, sa forge de campagne, les six lames dans leur caisse,
## ses Hérons, le guide et les siens, et Tanguy, retrouvé. Que des figurants,
## sauf Tanguy. Les places : resources/histoire.cfg, [duel].

## Marque : Tanguy est retrouvé, il reprend son rôle (StoryGuide._cast).
const FOUND: String = "tanguy_retrouve"
## Marque : le guide est parti avec les lames.
const STOLEN: String = "lames_volees"
const KEVIN_STEP: float = 1.5
const HERON_STEP: float = 2.0
const GUIDE_STEP: float = 2.4
const SAIL: float = 1.9
const SOLDIERS: int = 3

var guide: StoryGuide = null
var game: Node2D = null
var kevin: Extra = null
var hood: Extra = null
var thieves: Array[Extra] = []
var herons: Array[Extra] = []
var tanguy: Human = null
var chest: Node2D = null
var blocks: Array[Node2D] = []
## La barque du guide, et celle des siens.
var skiffs: Array[Node2D] = []
var _decor: Array[Node2D] = []
var _sailing: float = -1.0

static func value(key: String) -> Variant:
	return StoryVillage.cfg().get_value("duel", key, [0, 0])

static func spot(key: String) -> Vector2:
	return HeronCamp.place(value(key))

## Ce point est-il sur l'îlot ?
static func holds(at: Vector2) -> bool:
	return Boar.tile_distance(at, spot("milieu")) < 8.0 and not PathGrid.current.is_blocked_at(at) \
		or Boar.tile_distance(at, spot("milieu")) < 3.0

func setup(g: StoryGuide) -> void:
	guide = g
	game = g.game
	_clear_the_ground()
	_put(preload("res://assets/shared/resources/field_forge.png"), Vector2(70, 100), spot("enclume"))
	var piles: Array = value("blocs")
	for i in piles.size():
		blocks.append(_put(load("res://assets/shared/resources/carved_blocks_%d.png" % (i + 1)), Vector2(105, 110), HeronCamp.place(piles[i])))
	kevin = _recruit("kevin", spot("kevin"))
	for t: Array in value("herons"):
		herons.append(_recruit("lancier", HeronCamp.place(t)))
	if not guide.has_mark(STOLEN):
		chest = _put(preload("res://assets/shared/resources/blade_chest.png"), Vector2(45, 52), spot("caisse"))
		hood = _recruit("guide", spot("guide"))
		for t: Array in value("prunes"):
			thieves.append(_recruit("prune", HeronCamp.place(t), "guide"))
		for i in 2:
			var s: Node2D = _put(HeronLanding._ship_art("vide0", "e"), Vector2.INF, spot("barque") + Vector2(i * 70.0, -i * 90.0))
			(s.get_child(0) as Sprite2D).scale = Vector2.ONE * 0.5
			skiffs.append(s)
	for e: Extra in herons + thieves + ([hood] if hood != null else []) + [kevin]:
		e.face_along(IsoUtils.tile_to_screen(-1.0, -0.6))

## Ni arbre ni caillou au milieu, et plus un arbre alentour : leur feuillage
## cacherait tout le monde. Le métal et l'or du bord restent, eux.
func _clear_the_ground() -> void:
	var middle: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(spot("milieu")))
	game.clear_area(middle - Vector2i.ONE * 2, Vector2i.ONE * 5)
	for n: ResourceNode in game._resource_nodes.duplicate():
		if is_instance_valid(n) and n.resource_type == ResourceNode.Type.WOOD and Boar.tile_distance(n.position, spot("milieu")) < 9.0:
			game.clear_area(SaveGame.tile_of(n), Vector2i.ONE)

func _put(art: Texture2D, anchor: Vector2, at: Vector2) -> Node2D:
	var n := Node2D.new()
	n.position = at
	var s := Sprite2D.new()
	s.texture = art
	s.offset = RaidBoat.SPRITE_OFFSET if anchor == Vector2.INF else art.get_size() * 0.5 - anchor
	n.add_child(s)
	game._units_container.add_child(n)
	_decor.append(n)
	return n

func _recruit(who: String, at: Vector2, look: String = "") -> Extra:
	var e := Extra.new(who)
	e.look = look
	e.position = at
	game._units_container.add_child(e)
	return e

static func pace(tiles: float) -> float:
	return tiles * IsoUtils.tile_to_screen(1.0, 0.0).length()

func walk(e: Extra, to: Array[Vector2], speed: float) -> void:
	e.walk(PackedVector2Array(to), pace(speed))

# --- Ceux d'Ewen --------------------------------------------------------------------
## Tanguy, là où Kevin l'a mis ; le même après une reprise.
func find_tanguy() -> Human:
	if tanguy != null and is_instance_valid(tanguy) and not tanguy.is_dead():
		return tanguy
	if not guide.has_mark(FOUND):
		tanguy = game._spawn_villager_at(0, 0, "artisan")
		tanguy.first_name = str(StoryVillage.cfg().get_value("voix", "tanguy", "Tanguy"))
		tanguy.female = false
		guide.mark(FOUND)
		place(tanguy, spot("tanguy"))
	else:
		tanguy = guide._cast("tanguy")
		if tanguy != null and not holds(tanguy.position):
			place(tanguy, spot("tanguy"))
	return tanguy

static func place(h: Human, at: Vector2) -> void:
	if h == null:
		return
	if h.is_aboard():
		h.leave_boat(at)
	if h.is_in_workshop():
		h.leave_workshop()
	h.stop()
	h.position = at

## Les soldats venus avec Ewen : ceux qui sont sur l'îlot, trois au moins.
func soldiers() -> Array[Human]:
	var out: Array[Human] = game._villagers.filter(func(h: Human) -> bool:
		return not h is Hero and h != tanguy and not h.is_dead() and not h.is_aboard() and holds(h.position))
	while out.size() < SOLDIERS:
		var h: Human = _spare_soldier(out)
		if h == null:
			break
		place(h, spot("ewen") + Vector2(-46.0 + 40.0 * out.size(), -34.0))
		out.append(h)
	return out

func _spare_soldier(but: Array[Human]) -> Human:
	for h: Human in game._villagers:
		if h.class_id == "soldat" and not h is Hero and not h.is_dead() and not but.has(h) and h.first_name != "Nolwenn":
			return h
	return null

# --- Le vol --------------------------------------------------------------------------
## Le guide et les siens emportent la caisse pendant qu'on se bat.
func steal() -> void:
	if hood == null or _sailing >= 0.0:
		return
	_sailing = 0.0
	guide.mark(STOLEN)
	var out: Vector2 = skiffs[0].position
	walk(hood, [spot("caisse"), out], GUIDE_STEP)
	for e: Extra in thieves:
		walk(e, [spot("caisse"), out], GUIDE_STEP)

func run(delta: float) -> void:
	if _sailing < 0.0 or skiffs.is_empty():
		return
	_sailing += delta
	if chest != null and _sailing > 1.2:
		chest.queue_free()
		_decor.erase(chest)
		chest = null
	for e: Variant in thieves + [hood]:
		if is_instance_valid(e) and (e as Extra).is_there():
			(e as Extra).vanish()
	if _sailing > 4.0:
		for s: Node2D in skiffs:
			s.position += IsoUtils.tile_to_screen(1.0, 0.25) * SAIL * delta
			s.modulate.a = clampf((11.0 - _sailing) / 2.0, 0.0, 1.0)
		if _sailing > 11.0:
			_sink_skiffs()

func _sink_skiffs() -> void:
	for s: Node2D in skiffs:
		_decor.erase(s)
		s.queue_free()
	skiffs.clear()

## Le vol est fait, d'un coup.
func finish_theft() -> void:
	guide.mark(STOLEN)
	_sailing = maxf(_sailing, 0.0)
	for e: Variant in thieves + [hood]:
		if is_instance_valid(e):
			(e as Extra).queue_free()
	thieves.clear()
	hood = null
	if chest != null:
		_decor.erase(chest)
		chest.queue_free()
		chest = null
	_sink_skiffs()

## Les blocs partent dans la digue.
func use_blocks() -> void:
	for b: Node2D in blocks:
		_decor.erase(b)
		b.queue_free()
	blocks.clear()

# --- La mer se retire -------------------------------------------------------------------
## La vague annoncée, ou celle qui attend déjà (une partie reprise).
func wave() -> Tsunami:
	for ts: Tsunami in game.get_tsunamis():
		if ts.gentle:
			return ts
	var ts := Tsunami.new()
	var side: int = game.plan.sea_side
	var coast: Vector2i = game.coast_tile_for(HeronCamp.place(StoryVillage.cfg().get_value("digue_ronde", "plage", [0, 0])))
	ts.gentle = true
	ts.setup(game, coast, side, int(value("vague")))
	game._add_tsunami(ts)
	return ts

## Tout s'en va ; une vague encore au loin passe, plutôt que de laisser la mer
## partie pour toujours.
func clear() -> void:
	for ts: Tsunami in game.get_tsunamis():
		if ts.gentle:
			ts.start()
	for n: Variant in _decor + herons + thieves + [kevin, hood]:
		if is_instance_valid(n):
			(n as Node).queue_free()
	_decor.clear()
	herons.clear()
	thieves.clear()
