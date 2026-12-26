extends Control

class_name PriceBoard

## Le tableau des cours, dans la fiche du marché (#87, sprint 26) : pour
## chaque ressource, sa valeur en % du prix de base, une flèche si elle monte
## ou baisse, et sa courbe. Tout est tracé en cases d'un pixel, comme le reste.

const FONT_SIZE: int = 12
const ROW: float = 16.0
const VALUE_X: float = 74.0
const ARROW_X: float = 120.0
const CURVE_X: float = 155.0
const WIDTH: float = 232.0
const CURVE_HEIGHT: float = 12.0
const NAMES: Dictionary = {"bois": "Bois", "pierre": "Pierre", "nourriture": "Nourriture", "or": "Or"}
## L'écart au prix de base (en points) qui remplit au moins la hauteur.
const MIN_SPAN: float = 40.0

var _shown: Array = []

func _init() -> void:
	custom_minimum_size = Vector2(WIDTH, ROW * Trade.RESOURCES.size())
	mouse_filter = Control.MOUSE_FILTER_PASS
	tooltip_text = "Ce que vaut chaque ressource, en % du prix de base. Abondante dans vos réserves, elle vaut moins ; rare, elle vaut plus. L'acheter la fait monter, la vendre la fait baisser. La guerre fait monter l'or et les vivres, et chuter le bois et la pierre."

## Ne redessine que si un cours a bougé.
func refresh() -> void:
	var now: Array = []
	for res: String in Trade.RESOURCES:
		now.append([Trade.curve(res), Trade.trend(res)])
	if now != _shown:
		_shown = now
		queue_redraw()

func text_of(res: String) -> String:
	return "%d %%" % Trade.percent(res)

static func trend_color(trend: int) -> Color:
	return [Charte.VERT, Charte.BRUME, Charte.ORANGE][trend + 1]

func _draw() -> void:
	var font: Font = get_theme_font("font", "Label")
	for i in _shown.size():
		var res: String = Trade.RESOURCES[i]
		var y: float = ROW * i
		var trend: int = _shown[i][1]
		var color: Color = trend_color(trend)
		draw_string(font, Vector2(0.0, y + 12.0), NAMES[res], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, BuildingPanel.LABEL_COLOR)
		draw_string(font, Vector2(VALUE_X, y + 12.0), text_of(res), HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, BuildingPanel.VALUE_COLOR)
		_draw_arrow(Vector2(ARROW_X, y + 4.0), trend, color)
		_draw_curve(_shown[i][0], y + 2.0, color)

## Une flèche de 5 rangées, pointe en haut ou en bas ; un tiret s'il est stable.
func _draw_arrow(at: Vector2, trend: int, color: Color) -> void:
	if trend == 0:
		draw_rect(Rect2(at + Vector2(0.0, 4.0), Vector2(9.0, 1.0)), color)
		return
	for r in 5:
		var row: int = r if trend > 0 else 4 - r
		draw_rect(Rect2(at + Vector2(4.0 - r, row + 1.0), Vector2(1.0 + r * 2.0, 1.0)), color)

## La courbe, calée à droite, autour d'un trait pâle : le prix de base.
func _draw_curve(points: Array, top: float, color: Color) -> void:
	var low: float = 100.0 - MIN_SPAN / 2.0
	var high: float = 100.0 + MIN_SPAN / 2.0
	for p: int in points:
		low = minf(low, p)
		high = maxf(high, p)
	var row := func(p: float) -> float: return top + roundf((high - p) / (high - low) * (CURVE_HEIGHT - 1.0))
	draw_rect(Rect2(CURVE_X, row.call(100.0), WIDTH - CURVE_X, 1.0), Color(Charte.BRUME, 0.25))
	var step: float = floorf((WIDTH - CURVE_X) / maxf(1.0, Caravan.cfg().get_value("cours", "releves", 24) + 1))
	var x: float = WIDTH - step * points.size()
	var last: float = row.call(points[0])
	for p: int in points:
		var y: float = row.call(p)
		draw_rect(Rect2(x, minf(y, last), 1.0, absf(y - last) + 1.0), color)
		draw_rect(Rect2(x, y, step, 1.0), color)
		last = y
		x += step
