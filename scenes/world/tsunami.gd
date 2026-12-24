extends Node2D

class_name Tsunami

## Le tsunami (#76), la quatrième apocalypse : il frappe la côte (#73). Aux
## signes, la mer se retire et découvre le sable sur une bande de la côte ;
## puis la vague arrive et envahit la terre, anneau de tuiles par anneau de
## tuiles, plus ou moins loin selon sa force et plus loin face à son centre
## qu'aux deux bouts de la côte frappée. Une digue debout l'arrête (#76) ;
## si elle cède, l'eau passe par la brèche, affaiblie. L'eau reste un
## moment, puis se retire et laisse un sol détrempé qui ralentit la marche,
## du bois flotté, des poissons échoués et des coquillages.
##
## Le nœud est posé au sol (sous les personnages) : il dessine le sable
## découvert, l'eau, l'écume du front et la boue. La partie (Game) applique
## ce que fait la vague : tsunami_ring() pour chaque anneau inondé,
## tsunami_dike() quand elle frappe une digue, tsunami_ebb() quand l'eau se
## retire.

## L'eau s'est retirée : le bilan est dans `tally`. Le nœud reste encore le
## temps que la boue sèche, puis s'efface.
signal finished(t: Tsunami)

const SECTION: String = "tsunami"
const GENTLE_SHARE: float = 0.4
enum Phase { SIGNS, WAVE, STAY, EBB, MUD, DONE }

var game: Node2D = null
var magnitude: int = 3
## La vague de l'histoire (chapitre 2, quête 10) : elle casse, mais personne
## n'est blessé, aucun bateau ne coule et aucune digue ne cède.
var gentle: bool = false
var phase: int = Phase.SIGNS
## Secondes écoulées dans la phase.
var t: float = 0.0
## La tuile de terre de la côte face au centre, le bord de la mer (0 à 3,
## comme MapGen.sea_side) et la direction vers l'intérieur des terres.
var coast: Vector2i = Vector2i.ZERO
var side: int = 0
var inland: Vector2i = Vector2i(1, 0)
## Demi-largeur de la côte frappée et portée à l'intérieur, en tuiles.
var span: float = 20.0
var reach: float = 10.0
## Les anneaux de tuiles inondées, du rivage vers l'intérieur ; chaque tuile
## inondée -> son anneau ; ce que la vague a perdu en passant une brèche.
var rings: Array = []
var flooded: Dictionary = {}
var _penalty: Dictionary = {}
var _front: Array[Vector2i] = []
## Les tuiles de mer découvertes aux signes.
var bared: Array[Vector2i] = []
## Les digues qui ont tenu (tuile -> vrai) : l'eau s'arrête devant.
var held: Dictionary = {}
## Le bilan.
var tally: Dictionary = {"tuiles": 0, "batiments": 0, "detruits": 0, "emportes": 0, "victimes": 0,
	"digues_tenues": 0, "digues_cedees": 0, "bois": 0, "poissons": 0, "coquillages": 0, "limon": 0,
	"bateaux": 0, "bateaux_perdus": 0, "bateaux_echoues": 0, "ports": 0}
## Déjà touchés (bâtiments, personnages) : une fois par vague.
var touched: Dictionary = {}
var _shown_rings: int = 0
var _mud_alpha: float = 1.0

static func num(key: String, fallback: float) -> float:
	return Apocalypses.num(SECTION, key, fallback)

## Un tsunami de cette force sur la côte, face à `coast_tile` (une tuile de
## terre au bord de la mer, de ce côté-là).
func setup(g: Node2D, coast_tile: Vector2i, sea_side: int, force: int) -> void:
	game = g
	coast = coast_tile
	side = sea_side
	inland = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)][clampi(sea_side, 0, 3)]
	magnitude = clampi(force, 1, 5)
	span = Echelle.tiles(num("largeur", 30.0) + num("rayon_par_magnitude", 12.0) * magnitude)
	reach = Echelle.tiles(num("portee", 6.0) + num("portee_par_magnitude", 7.5) * magnitude)
	_bare_sea()

## Ce que ce coup enlève à ce qui a tant de points de vie.
func blow(damage: float, hp: float) -> float:
	return minf(damage, hp * GENTLE_SHARE) if gentle else damage

func _ready() -> void:
	name = "Tsunami"
	_paint()

## Sa place le long de la côte, en tuiles.
func along(tile: Vector2i) -> int:
	return tile.y if side % 2 == 0 else tile.x

## La portée de la vague à cet endroit de la côte : pleine face au centre,
## nulle aux deux bouts (une demi-ellipse).
func limit_at(tile: Vector2i) -> float:
	var k: float = float(along(tile) - along(coast)) / maxf(1.0, span)
	if absf(k) >= 1.0:
		return -1.0
	return reach * sqrt(1.0 - k * k)

## La mer se retire : les tuiles de mer les plus proches du rivage, sur la
## côte frappée, se découvrent.
func _bare_sea() -> void:
	bared.clear()
	var depth: int = int(num("recul", 2.0) + num("recul_par_magnitude", 1.0) * magnitude)
	var seen: Dictionary = {}
	for start: Vector2i in _shore_tiles():
		var p: Vector2i = start
		for k in depth:
			p -= inland
			if not game.is_water_tile(p) or seen.has(p):
				continue
			seen[p] = true
			bared.append(p)
	if gentle:
		_bare_around_islands(depth, seen)

## Celle de l'histoire laisse les îlots au sec de tous les côtés : on n'en
## repart pas.
func _bare_around_islands(depth: int, seen: Dictionary) -> void:
	for tile: Vector2i in game.plan.island_tiles:
		if limit_at(tile) < 0.0:
			continue
		for dx in range(-depth, depth + 1):
			for dy in range(-depth, depth + 1):
				var p: Vector2i = tile + Vector2i(dx, dy)
				if not seen.has(p) and Vector2(dx, dy).length() <= depth and game.is_water_tile(p):
					seen[p] = true
					bared.append(p)

## Les tuiles de terre au bord de la mer sur la côte frappée : l'anneau 0.
func _shore_tiles() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var a0: int = along(coast)
	for a in range(a0 - ceili(span), a0 + ceili(span) + 1):
		# du bord de la carte vers l'intérieur : la première tuile de terre
		var tile: Vector2i
		match side:
			0: tile = Vector2i(0, a)
			1: tile = Vector2i(a, 0)
			2: tile = Vector2i(game.MAP_W - 1, a)
			_: tile = Vector2i(a, game.MAP_H - 1)
		if a < 0 or a >= (game.MAP_H if side % 2 == 0 else game.MAP_W):
			continue
		var steps: int = 0
		while (game.is_water_tile(tile) or game.on_island(tile)) and steps < 80:
			# un îlot (#228) est frappé aussi, du côté du large
			if game.on_island(tile) and game.is_water_tile(tile - inland):
				out.append(tile)
			tile += inland
			steps += 1
		if steps > 0 and not game.is_water_tile(tile):
			out.append(tile)
	return out

## La vague arrive.
func start() -> void:
	if phase != Phase.SIGNS:
		return
	phase = Phase.WAVE
	t = 0.0
	_front.clear()
	for tile: Vector2i in _shore_tiles():
		if limit_at(tile) >= 0.0:
			_front.append(tile)
			_penalty[tile] = 0.0
	_flood_ring(_front)

## Le temps d'un anneau : la vague avance d'une tuile (3 m) à « vitesse ».
func ring_period() -> float:
	return Echelle.metres_per_tile() / maxf(0.5, num("vitesse", 7.0))

func _process(delta: float) -> void:
	if phase == Phase.DONE:
		return
	advance(delta)
	_paint()

## Le temps passe (les tests l'appellent directement).
func advance(delta: float) -> void:
	t += delta
	match phase:
		Phase.WAVE:
			while phase == Phase.WAVE and t >= ring_period():
				t -= ring_period()
				_next_ring()
		Phase.STAY:
			if t >= num("reste", 6.0):
				phase = Phase.EBB
				t = 0.0
				_shown_rings = rings.size()
				_set_soggy(true)
				if game != null and game.has_method("tsunami_ebb"):
					game.tsunami_ebb(self)
		Phase.EBB:
			var ebb: float = maxf(0.1, num("retrait", 6.0))
			_shown_rings = ceili(float(rings.size()) * (1.0 - clampf(t / ebb, 0.0, 1.0)))
			if t >= ebb:
				phase = Phase.MUD
				t = 0.0
				finished.emit(self)
		Phase.MUD:
			var mud: float = maxf(1.0, num("detrempe", 90.0))
			_mud_alpha = 1.0 - clampf(t / mud, 0.0, 1.0)
			if t >= mud:
				phase = Phase.DONE
				_set_soggy(false)
				queue_free()

## Le sol détrempé (Trails.soggy) : posé quand l'eau se retire, effacé
## quand la boue a séché (ou si le nœud disparaît).
func _set_soggy(on: bool) -> void:
	var speed: float = num("detrempe_vitesse", 0.6)
	for k: Vector2i in flooded:
		if on:
			Trails.soggy[k] = speed
		else:
			Trails.soggy.erase(k)

func _exit_tree() -> void:
	if phase == Phase.MUD or phase == Phase.EBB:
		_set_soggy(false)
	if game != null and is_instance_valid(game) and game.has_method("tsunami_ground"):
		game.tsunami_ground(null, self)

## Vrai si ce point est dans la boue qu'il a laissée.
func is_muddy(world_pos: Vector2) -> bool:
	return (phase == Phase.EBB or phase == Phase.MUD) \
		and flooded.has(IsoUtils.round_tile(IsoUtils.screen_to_tile(world_pos)))

## L'anneau suivant : les voisines des tuiles du front, sur la terre, dans
## la portée (moins ce que les brèches ont coûté). Une digue debout est
## frappée ; si elle tient, l'eau s'arrête devant elle.
func _next_ring() -> void:
	var ring: Array[Vector2i] = []
	var seen: Dictionary = {}
	var d: int = rings.size()
	for from: Vector2i in _front:
		# à quatre voisines : une ligne de digues qui se touchent par un coin
		# ferme le passage
		for dir: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var k: Vector2i = from + dir
			if seen.has(k) or flooded.has(k) or held.has(k):
				continue
			if k.x < 0 or k.y < 0 or k.x >= game.MAP_W or k.y >= game.MAP_H or game.is_water_tile(k):
				continue
			var pen: float = float(_penalty.get(from, 0.0))
			if float(d) > limit_at(k) - pen:
				continue
			var dike: Dike = game.dike_at(k) if game.has_method("dike_at") else null
			if dike != null and dike.holds_water():
				if not game.tsunami_dike(self, dike):
					held[k] = true
					tally["digues_tenues"] = int(tally["digues_tenues"]) + 1
					continue
				tally["digues_cedees"] = int(tally["digues_cedees"]) + 1
				# l'eau passe la brèche, affaiblie
				pen += (limit_at(k) - pen - float(d)) * num("digue_frein", 0.5)
			seen[k] = true
			_penalty[k] = pen
			ring.append(k)
	if ring.is_empty():
		phase = Phase.STAY
		t = 0.0
		return
	_flood_ring(ring)

func _flood_ring(ring: Array[Vector2i]) -> void:
	var ring_set: Dictionary = {}
	for k: Vector2i in ring:
		flooded[k] = rings.size()
		ring_set[k] = true
	rings.append(ring)
	_front = ring
	_shown_rings = rings.size()
	tally["tuiles"] = flooded.size()
	if game != null and game.has_method("tsunami_ring"):
		game.tsunami_ring(self, ring_set, rings.size() - 1)

## La force de la vague à l'anneau n : pleine au rivage, moitié au bout.
func strength_at(ring_index: int) -> float:
	return clampf(1.0 - 0.5 * float(ring_index) / maxf(1.0, reach), 0.3, 1.0)

## Ce qu'il reste avant que l'eau se soit retirée, en secondes (panneau).
func time_left() -> float:
	match phase:
		Phase.SIGNS, Phase.WAVE:
			var rest: float = maxf(0.0, reach - float(rings.size())) * ring_period()
			return rest + num("reste", 6.0) + num("retrait", 6.0)
		Phase.STAY:
			return maxf(0.0, num("reste", 6.0) - t) + num("retrait", 6.0)
		Phase.EBB:
			return maxf(0.0, num("retrait", 6.0) - t)
	return 0.0

## Vrai tant que l'eau n'est pas retirée (le panneau attend).
func is_active() -> bool:
	return phase == Phase.WAVE or phase == Phase.STAY or phase == Phase.EBB

## Vrai si la vague couvre ce point en ce moment.
func covers(world_pos: Vector2) -> bool:
	if phase != Phase.WAVE and phase != Phase.STAY and phase != Phase.EBB:
		return false
	var k: Vector2i = IsoUtils.round_tile(IsoUtils.screen_to_tile(world_pos))
	return flooded.has(k) and int(flooded[k]) < _shown_rings

# --- Dessin --------------------------------------------------------------------
## Le dessin passe par le sol (GroundOverlay, ground.gdshader) : une image
## d'un pixel par tuile, rouge = l'eau, vert = la mer retirée, bleu = la boue.
## On la repeint quand ce qu'elle montre change.
var _img: Image = null
var _tex: ImageTexture = null
var _painted: String = ""

func _paint() -> void:
	if game == null or not game.has_method("tsunami_ground"):
		return
	var key: String = "%d:%d:%d:%d" % [phase, _shown_rings, rings.size(), roundi(_mud_alpha * 20.0)]
	if key == _painted:
		return
	_painted = key
	if _img == null:
		_img = Image.create(game.MAP_W, game.MAP_H, false, Image.FORMAT_RGB8)
	_img.fill(Color.BLACK)
	match phase:
		Phase.SIGNS:
			for k: Vector2i in bared:
				_img.set_pixel(k.x, k.y, Color(0, 1, 0))
		Phase.WAVE, Phase.STAY, Phase.EBB:
			for i in rings.size():
				var water: bool = i < _shown_rings
				var mud: float = 0.0 if water else 1.0
				for k: Vector2i in rings[i]:
					_img.set_pixel(k.x, k.y, Color(1.0 if water else 0.0, 0.0, mud))
		Phase.MUD:
			for ring: Array in rings:
				for k: Vector2i in ring:
					_img.set_pixel(k.x, k.y, Color(0.0, 0.0, _mud_alpha))
	if _tex == null:
		_tex = ImageTexture.create_from_image(_img)
	else:
		_tex.update(_img)
	game.tsunami_ground(_tex if phase != Phase.DONE else null, self)

# --- Sauvegarde ------------------------------------------------------------------
func to_dict() -> Dictionary:
	var r: Array = []
	for ring: Array in rings:
		var flat: Array = []
		for k: Vector2i in ring:
			flat.append([k.x, k.y])
		r.append(flat)
	return {"force": magnitude, "cote": [coast.x, coast.y], "bord": side, "phase": phase, "t": t,
		"anneaux": r, "bilan": tally.duplicate(), "douce": gentle}

## Reprend un tsunami sauvegardé (après setup) : ce qui était inondé l'est
## encore, sans refrapper.
func load_dict(d: Dictionary) -> void:
	rings.clear()
	flooded.clear()
	for flat: Variant in d.get("anneaux", []):
		var ring: Array[Vector2i] = []
		for p: Variant in flat:
			var k := Vector2i(int(p[0]), int(p[1]))
			flooded[k] = rings.size()
			_penalty[k] = 0.0
			ring.append(k)
		rings.append(ring)
	if not rings.is_empty():
		_front = rings[rings.size() - 1]
	phase = int(d.get("phase", Phase.SIGNS))
	t = float(d.get("t", 0.0))
	_shown_rings = rings.size()
	if phase == Phase.EBB or phase == Phase.MUD:
		_set_soggy(true)
	var b: Variant = d.get("bilan", {})
	if b is Dictionary:
		for key: String in (b as Dictionary):
			tally[key] = (b as Dictionary)[key]
