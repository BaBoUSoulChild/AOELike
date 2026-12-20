extends Node2D

class_name Tornado

## La tornade (#75), la deuxième apocalypse : née d'un orage, un tourbillon
## touche le sol et traverse la carte sur une trajectoire sinueuse, à peu
## près à la vitesse d'un villageois (on peut lui échapper). Sur son passage :
## les arbres sont arrachés, les bâtiments subissent de lourds dégâts (le
## bois bien plus que la pierre, et l'entretien compte), les personnages sont
## projetés et blessés (les plus lourds, comme le chevalier, résistent mieux).
## Elle sème le long de son chemin le bois des arbres arrachés, déjà coupé,
## en tas à ramasser (décision du PO). Ceux qui sont à l'abri ne risquent rien.
##
## Le nœud est posé dans la carte (tri en profondeur) ; son origine est le
## pied du tourbillon, au sol. Il dessine lui-même son entonnoir, et sa
## partie (Game) applique ce qu'il fait : il ne fait que décider qui il touche.

## Elle s'est dissipée : le bilan est dans `tally`.
signal finished(t: Tornado)

## Les réglages : section [tornade] de resources/apocalypses.cfg.
const SECTION: String = "tornade"
## Pas de calcul des dégâts (secondes) : dix fois par seconde suffit.
const STEP: float = 0.1
## Un personnage projeté ne l'est pas de nouveau avant ce délai (secondes) :
## le temps qu'elle passe (recette du 20/12 : rattrapés, trois villageois
## mouraient du second coup).
const REHIT: float = 6.0
## La naissance et la fin, en secondes : le tourbillon grandit, puis se défait.
const GROW: float = 2.0
const FADE: float = 3.0

var game: Node2D = null
var magnitude: int = 3
## Rayon du tourbillon au sol, en mètres (ce qu'il touche).
var radius_m: float = 9.0
## Vitesse au sol, en mètres par seconde.
var speed_mps: float = 3.5
## Sa durée de vie, en secondes de jeu, et son âge.
var life: float = 40.0
var age: float = 0.0
## Sa position et son cap, dans l'espace des tuiles (au sol).
var tile_pos: Vector2 = Vector2.ZERO
var heading: float = 0.0
## Les phases de son serpentement : deux ondes lentes qui font tourner le cap.
var _phase: Vector2 = Vector2.ZERO
var _step_left: float = 0.0
## Le bois des arbres arrachés, pas encore retombé (unités).
var carried: float = 0.0
## Personnages déjà projetés : id -> âge du coup.
var _hit_at: Dictionary = {}
## Le bilan : bâtiments touchés (id), détruits, personnages projetés,
## blessés morts, arbres arrachés, tas de bois et bois semé.
var touched: Dictionary = {}
var tally: Dictionary = {"batiments": 0, "detruits": 0, "projetes": 0, "victimes": 0, "arbres": 0, "tas": 0,
	"bois": 0}
var piles: Array[ResourceNode] = []
var done: bool = false
var _rng: RandomNumberGenerator = null
var _sound: AudioStreamPlayer = null

static func num(key: String, fallback: float) -> float:
	return Apocalypses.num(SECTION, key, fallback)

## Une tornade de cette force qui touche le sol en ce point (coordonnées du
## monde), partant vers ce cap (radians, dans l'espace des tuiles).
func setup(g: Node2D, at: Vector2, force: int, start_heading: float, rng: RandomNumberGenerator) -> void:
	game = g
	magnitude = clampi(force, 1, 5)
	_rng = rng
	radius_m = num("rayon_par_magnitude", 2.0) * magnitude
	speed_mps = num("vitesse", 3.5)
	life = num("duree", 25.0) + num("duree_par_magnitude", 5.0) * magnitude
	tile_pos = IsoUtils.screen_to_tile(at)
	heading = start_heading
	_phase = Vector2(rng.randf() * TAU, rng.randf() * TAU)
	position = at

func _ready() -> void:
	name = "Tornade"
	z_index = 1
	_start_sound()

# --- Le mouvement -----------------------------------------------------------------------------
## La force du moment, de 0 à 1 : elle grandit en touchant le sol, puis se
## défait à la fin.
func intensity() -> float:
	var grow: float = clampf(age / GROW, 0.0, 1.0)
	var fade: float = clampf((life - age) / FADE, 0.0, 1.0)
	return minf(grow, fade)

## Le rayon de ce qu'elle touche en ce moment, en mètres.
func reach_m() -> float:
	return radius_m * maxf(0.25, intensity())

func time_left() -> float:
	return maxf(0.0, life - age)

func _process(delta: float) -> void:
	if done:
		return
	advance(delta)
	queue_redraw()

## Le temps passe (les tests l'appellent directement) : elle avance, touche
## ce qui est sur son chemin, puis se dissipe.
func advance(delta: float) -> void:
	if done:
		return
	age += delta
	_move(delta)
	_step_left -= delta
	while _step_left <= 0.0:
		_step_left += STEP
		if game != null and game.has_method("tornado_sweep"):
			game.tornado_sweep(self, STEP)
	_update_sound()
	if age >= life:
		done = true
		if game != null and game.has_method("tornado_drop"):
			game.tornado_drop(self, true)
		if _sound != null:
			_sound.stop()
		finished.emit(self)

## Elle serpente : son cap tourne doucement, au gré de deux ondes ; près du
## bord de la carte, elle revient vers l'intérieur.
func _move(delta: float) -> void:
	var turn: float = sin(age * 0.55 + _phase.x) * 0.5 + sin(age * 1.3 + _phase.y) * 0.3
	heading += turn * delta
	var size: Vector2 = Vector2(game.MAP_W, game.MAP_H) if game != null else Vector2(192, 192)
	var margin: float = 6.0
	if tile_pos.x < margin or tile_pos.y < margin or tile_pos.x > size.x - margin or tile_pos.y > size.y - margin:
		var inward: float = (size * 0.5 - tile_pos).angle()
		heading = lerp_angle(heading, inward, clampf(delta * 1.5, 0.0, 1.0))
	tile_pos += Vector2(cos(heading), sin(heading)) * Echelle.tiles(speed_mps) * delta
	tile_pos = tile_pos.clamp(Vector2(2.0, 2.0), size - Vector2(3.0, 3.0))
	position = IsoUtils.tile_to_screen(tile_pos.x, tile_pos.y)

## Distance au sol, en mètres, de ce point au pied du tourbillon.
func distance_m(at: Vector2) -> float:
	return Echelle.metres((IsoUtils.screen_to_tile(at) - tile_pos).length())

## Vrai si ce personnage peut être projeté maintenant (pas deux fois de suite).
func can_hit(u: Node) -> bool:
	var id: int = u.get_instance_id()
	return not _hit_at.has(id) or age - float(_hit_at[id]) >= REHIT

func mark_hit(u: Node) -> void:
	_hit_at[u.get_instance_id()] = age

# --- Le son -------------------------------------------------------------------------------
## Le hurlement du vent, en boucle tant qu'elle est là, plus fort quand la
## caméra est près.
func _start_sound() -> void:
	var path: String = str(Music.cfg().get_value("bruitages", "tourbillon", ""))
	if path == "" or not ResourceLoader.exists(path):
		return
	var stream := load(path) as AudioStreamOggVorbis
	if stream == null:
		return
	stream = stream.duplicate() as AudioStreamOggVorbis
	stream.loop = true
	_sound = AudioStreamPlayer.new()
	_sound.name = "Vent"
	_sound.bus = Music.SFX_BUS if AudioServer.get_bus_index(Music.SFX_BUS) >= 0 else "Master"
	_sound.stream = stream
	_sound.volume_db = -60.0
	add_child(_sound)
	_sound.play()

func _update_sound() -> void:
	if _sound == null:
		return
	var db: float = -3.0 * (5 - magnitude)
	var vp: Viewport = get_viewport()
	if vp != null:
		var center: Vector2 = vp.get_canvas_transform().affine_inverse() * (vp.get_visible_rect().size * 0.5)
		db += linear_to_db(clampf(1.0 - Echelle.ground_distance(center, position) / 400.0, 0.05, 1.0))
	db += linear_to_db(maxf(0.05, intensity()))
	_sound.volume_db = db

# --- Le dessin ----------------------------------------------------------------------------
const FUNNEL_DARK: Color = Color("615d76")
const FUNNEL_MID: Color = Color("9895ab")
const FUNNEL_LIGHT: Color = Color("d6d3e0")
const CLOUD: Color = Color("4b4762")
const DUST: Color = Color("c4ac80")
const DEBRIS: Array[Color] = [Color("6b4a2f"), Color("8c6a42"), Color("4f7a3a"), Color("77a356"), Color("9a8f80")]
const LEVELS: int = 26
const SWIRLS: int = 12
const BITS: int = 26

## Hauteur de l'entonnoir, en pixels (au zoom 1).
func funnel_height() -> float:
	return Echelle.height_px(num("hauteur", 10.0) + 2.0 * magnitude)

## Demi-largeur de l'entonnoir à la hauteur f (0 au sol, 1 en haut), en
## pixels : fin au sol, il s'évase vers le nuage.
func _half_width(rx: float, f: float) -> float:
	return rx * (0.1 + 0.68 * pow(f, 1.7)) * (1.0 + 0.08 * sin(age * 9.0 + f * 17.0))

## Le balancement de l'entonnoir à la hauteur f.
func _sway(f: float) -> float:
	return sin(age * 1.8 + f * 3.2) * 16.0 * f + sin(age * 4.1 + f * 7.0) * 3.0 * f

func _draw() -> void:
	var k: float = intensity()
	if k <= 0.0:
		return
	var rx: float = Echelle.pixels_per_ground_metre(Vector2.RIGHT) * radius_m * (0.55 + 0.45 * k)
	var h: float = funnel_height() * (0.3 + 0.7 * clampf(age / GROW, 0.0, 1.0))
	var alpha: float = clampf(k * 1.4, 0.0, 1.0)
	# la poussière soulevée au pied : la zone qu'il balaie
	for i in 3:
		var w: float = rx * (1.0 - 0.22 * i)
		var wob: float = sin(age * 3.0 + i * 2.1) * rx * 0.06
		_ellipse(Vector2(wob, -3.0 * i), w, w * 0.45, Color(DUST, (0.22 - 0.05 * i) * alpha))
	_debris(rx, h, alpha, false)
	# la silhouette : un bord gauche et un bord droit qui ondulent ; plus
	# claire à gauche (la lumière), plus sombre à droite ; elle se perd dans
	# le nuage en haut
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var fades := PackedColorArray()
	for i in LEVELS + 1:
		var f: float = float(i) / float(LEVELS)
		var w: float = _half_width(rx, f)
		var x: float = _sway(f)
		left.append(Vector2(x - w, -f * h).round())
		right.append(Vector2(x + w, -f * h).round())
	var body := PackedVector2Array(left)
	var shade := PackedVector2Array()
	var light := PackedVector2Array()
	for i in range(LEVELS, -1, -1):
		body.append(right[i])
	for i in LEVELS + 1:
		var f: float = float(i) / float(LEVELS)
		var w: float = _half_width(rx, f)
		shade.append(Vector2(_sway(f) + w * 0.3, -f * h).round())
		light.append(left[i])
	for i in range(LEVELS, -1, -1):
		var f: float = float(i) / float(LEVELS)
		shade.append(right[i])
		light.append(Vector2(_sway(f) - _half_width(rx, f) * 0.55, -f * h).round())
	_fill(body, FUNNEL_MID, alpha * 0.82, h)
	_fill(shade, FUNNEL_DARK, alpha * 0.7, h)
	_fill(light, FUNNEL_LIGHT, alpha * 0.45, h)
	# les spires qui montent en tournant : des arcs sur la face avant
	for j in SWIRLS:
		var f: float = fmod(float(j) / float(SWIRLS) + age * 0.32, 1.0)
		if f > 0.9:
			continue
		var w: float = _half_width(rx, f)
		var c: Vector2 = Vector2(_sway(f), -f * h)
		var arc := PackedVector2Array()
		var a0: float = 0.12 * PI + fmod(age * 2.0 + j, 0.3)
		for s: int in 9:
			var a: float = lerpf(a0, PI - 0.1 * PI, float(s) / 8.0)
			arc.append((c + Vector2(cos(a) * w, sin(a) * w * 0.26)).round())
		var col: Color = FUNNEL_DARK if j % 2 == 0 else FUNNEL_LIGHT
		draw_polyline(arc, Color(col, alpha * 0.9 * (1.0 - f)), 3.0)
	# le nuage d'orage d'où il descend
	var top: float = -h
	var tw: float = _half_width(rx, 1.0)
	for i in 4:
		var cx: float = _sway(1.0) + (float(i) - 1.5) * tw * 0.7 + sin(age * 0.7 + i) * 8.0
		_ellipse(Vector2(cx, top - 10.0 + 8.0 * (i % 2)), tw * 0.9, tw * 0.3, Color(CLOUD, alpha * 0.8))
	# le nuage de poussière qui tourbillonne au pied, devant
	for i in 9:
		var a: float = age * 3.2 + float(i) * TAU / 9.0
		if sin(a) < -0.2:
			continue
		var r: float = rx * (0.35 + 0.15 * sin(age * 2.0 + i))
		var p := Vector2(cos(a) * r, sin(a) * r * 0.4 - 6.0 - 10.0 * fmod(age * 0.8 + i * 0.37, 1.0))
		_ellipse(p.round(), rx * 0.2, rx * 0.12, Color(DUST, 0.55 * alpha))
	_debris(rx, h, alpha, true)

## Un polygone dont l'opacité baisse vers le haut (il se perd dans le nuage).
func _fill(pts: PackedVector2Array, color: Color, alpha: float, h: float) -> void:
	var cols := PackedColorArray()
	for p: Vector2 in pts:
		var f: float = clampf(-p.y / maxf(1.0, h), 0.0, 1.0)
		cols.append(Color(color, alpha * (1.0 if f < 0.8 else lerpf(1.0, 0.35, (f - 0.8) / 0.2))))
	draw_polygon(pts, cols)

## Les débris qui tournent autour : derrière l'entonnoir, puis devant.
func _debris(rx: float, h: float, alpha: float, front: bool) -> void:
	for i in BITS:
		var seed: float = float(i) * 12.9898
		var turn: float = age * (2.4 + fmod(seed, 1.7)) + seed
		var behind: bool = sin(turn) < 0.0
		if behind == front:
			continue
		var f: float = fmod(age * (0.12 + fmod(seed * 0.37, 0.15)) + fmod(seed * 0.071, 1.0), 0.8)
		var w: float = _half_width(rx, f) * 1.25 + 6.0
		var p := Vector2(cos(turn) * w + _sway(f), -f * h + sin(turn) * w * 0.3).round()
		var s: float = 3.0 + float(i % 3)
		var c: Color = DEBRIS[i % DEBRIS.size()]
		draw_rect(Rect2(p - Vector2(s, s) * 0.5, Vector2(s, maxf(2.0, s * 0.6))), Color(c, alpha))

func _ellipse(c: Vector2, rx: float, ry: float, color: Color) -> void:
	var pts := PackedVector2Array()
	var n: int = 18
	for i in n:
		var a: float = TAU * float(i) / float(n)
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, color)

# --- Sauvegarde ---------------------------------------------------------------------------
func to_dict() -> Dictionary:
	return {"x": tile_pos.x, "y": tile_pos.y, "cap": heading, "magnitude": magnitude, "age": age, "vie": life,
		"phase": [_phase.x, _phase.y], "bois": carried, "bilan": tally.duplicate()}

func load_dict(d: Dictionary) -> void:
	tile_pos = Vector2(float(d.get("x", tile_pos.x)), float(d.get("y", tile_pos.y)))
	heading = float(d.get("cap", heading))
	magnitude = clampi(int(d.get("magnitude", magnitude)), 1, 5)
	radius_m = num("rayon_par_magnitude", 2.0) * magnitude
	age = float(d.get("age", 0.0))
	life = float(d.get("vie", life))
	var ph: Array = d.get("phase", [0.0, 0.0])
	if ph.size() == 2:
		_phase = Vector2(float(ph[0]), float(ph[1]))
	carried = float(d.get("bois", 0.0))
	var b: Variant = d.get("bilan", {})
	if b is Dictionary:
		tally.merge(b, true)
	position = IsoUtils.tile_to_screen(tile_pos.x, tile_pos.y)
