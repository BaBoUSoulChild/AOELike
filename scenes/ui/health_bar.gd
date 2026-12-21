extends Node2D

class_name HealthBar

## Barre de vie au-dessus d'un personnage ou d'un bâtiment (#38) : verte,
## puis jaune sous la moitié, rouge sous le quart. Enfant de son porteur,
## elle le suit ; elle est dessinée au-dessus des autres personnages.

const HEIGHT: float = 4.0
## Les couleurs de la charte (§ 12.7), assez vives pour se lire sur le décor.
const COLOR_HIGH: Color = Color("8fc46e")
const COLOR_MID: Color = Charte.OR
const COLOR_LOW: Color = Charte.ALERTE

var width: float = 32.0
var ratio: float = 1.0
## Couleur fixe (barre d'avancement d'un chantier, #53) ; transparente = la
## couleur suit le niveau, comme une barre de vie.
var fixed_color: Color = Color(0.0, 0.0, 0.0, 0.0)

func _init(bar_width: float = 32.0) -> void:
	width = bar_width
	z_index = 10

func set_ratio(value: float) -> void:
	value = clampf(value, 0.0, 1.0)
	if not is_equal_approx(value, ratio):
		ratio = value
		queue_redraw()

func fill_color() -> Color:
	if fixed_color.a > 0.0:
		return fixed_color
	if ratio > 0.5:
		return COLOR_HIGH
	return COLOR_MID if ratio > 0.25 else COLOR_LOW

func _draw() -> void:
	var left: float = -width / 2.0
	draw_rect(Rect2(left - 1.0, -1.0, width + 2.0, HEIGHT + 2.0), Color(Charte.VOILE, 0.8))
	draw_rect(Rect2(left, 0.0, width * ratio, HEIGHT), fill_color())
