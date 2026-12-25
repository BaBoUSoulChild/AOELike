extends Node2D

class_name ForecastZone

## Les zones que l'observatoire annonce (#78), dessinées au sol : un cercle
## en tirets autour de l'épicentre, avec le nom de l'apocalypse, sa force et le
## temps qu'il reste. Une fausse alerte se dessine comme une vraie : on ne
## sait pas. Lit les apocalypses à venir : rien à sauver ici.

const LINE: Color = Color("e0945c")
const FILL: Color = Color(0.88, 0.58, 0.36, 0.09)
const TEXT: Color = Color("fff6dc")
const TEXT_OUTLINE: Color = Color("4a3550")
const DASHES: int = 48
const FONT_SIZE: int = 26
## Le temps qu'il reste change lentement : un dessin par seconde suffit.
const REFRESH: float = 1.0

var game: Node2D = null
var _timer: float = 0.0
var _shown: int = 0

func setup(g: Node2D) -> void:
	game = g
	name = "ZonesAnnoncees"

## Les apocalypses dont la zone est connue.
func events() -> Array[Apocalypses.Event]:
	return known(game.apocalypses if game != null else null)

## Les mêmes, dans l'ordre du choc.
static func known(plan: Apocalypses) -> Array[Apocalypses.Event]:
	var out: Array[Apocalypses.Event] = []
	if plan == null:
		return out
	for e: Apocalypses.Event in plan.announced():
		if e.precise:
			out.append(e)
	return out

func refresh() -> void:
	_timer = REFRESH
	_shown = events().size()
	queue_redraw()

func _process(delta: float) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = REFRESH
	var n: int = events().size()
	if n > 0 or _shown > 0:
		_shown = n
		queue_redraw()

## Le bord de la zone : un cercle de « rayon » mètres au sol, vu de biais.
static func ring(e: Apocalypses.Event) -> PackedVector2Array:
	var c: Vector2 = IsoUtils.screen_to_tile(e.center)
	var r: float = Echelle.tiles(e.radius)
	var pts := PackedVector2Array()
	for i in DASHES * 2:
		var a: float = TAU * i / (DASHES * 2)
		pts.append(IsoUtils.tile_to_screen(c.x + r * cos(a), c.y + r * sin(a)))
	return pts

## « Pluie de météorites ».
static func title_of(e: Apocalypses.Event) -> String:
	var kind: String = Apocalypses.kind_name(e.kind)
	return kind.left(1).to_upper() + kind.substr(1)

func label_of(e: Apocalypses.Event) -> String:
	var left: float = maxf(0.0, e.at - game.apocalypses.elapsed)
	return "%s de force %d, d'ici %s" % [title_of(e), e.magnitude,
		EndScreen.duration_text(left) if left >= 60.0 else "moins d'une minute"]

func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	for e: Apocalypses.Event in events():
		var pts: PackedVector2Array = ring(e)
		Pixels.fill(self, pts, FILL, 2)
		for i in DASHES:
			Pixels.line(self, pts[i * 2], pts[i * 2 + 1], LINE, 5.0, 2)
		var text: String = label_of(e)
		var at: Vector2 = e.center - Vector2(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x / 2.0, 0.0)
		draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, 8, TEXT_OUTLINE)
		draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, TEXT)
