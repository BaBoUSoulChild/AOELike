extends Control

class_name MoodFace

## Petit visage d'humeur (#83), dans le panneau de sélection : vert et
## souriant (content), jaune et neutre, rouge et triste (mécontent).

const SIZE: float = 18.0
const COLORS: Array[Color] = [Color("8fc46e"), Charte.OR, Charte.ALERTE]  # charte § 12.7
const INK: Color = Charte.PRUNE

var level: Mood.Level = Mood.Level.CONTENT:
	set(value):
		if value != level:
			level = value
			queue_redraw()

func _init() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## Le visage, en cases d'un pixel : o le contour, # les traits, . la couleur.
const FACE: PackedStringArray = [
	"     oooooooo     ",
	"   oo........oo   ",
	"  o............o  ",
	" o..............o ",
	" o..............o ",
	"o................o",
	"o....##....##....o",
	"o....##....##....o",
	"o....##....##....o",
	"o................o",
	"o................o",
	"o................o",
	"o................o",
	" o..............o ",
	" o..............o ",
	"  o............o  ",
	"   oo........oo   ",
	"     oooooooo     ",
]
## La bouche de chaque humeur, à partir de la rangée MOUTH_ROW.
const MOUTHS: PackedStringArray = [
	"    #        #    ", "    ##      ##    ", "     ########     ",
	"", "     ########     ", "",
	"     ########     ", "    ##      ##    ", "    #        #    ",
]
const MOUTH_ROWS: int = 3
const MOUTH_ROW: int = 11

func _draw() -> void:
	for y in FACE.size():
		_row(FACE[y], y)
	for y in MOUTH_ROWS:
		_row(MOUTHS[int(level) * MOUTH_ROWS + y], MOUTH_ROW + y)

func _row(row: String, y: int) -> void:
	for x in row.length():
		if row[x] != " ":
			draw_rect(Rect2(x, y, 1.0, 1.0), COLORS[level] if row[x] == "." else INK)
