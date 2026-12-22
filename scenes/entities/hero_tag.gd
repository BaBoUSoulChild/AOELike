extends Node2D

class_name HeroTag

## Le nom du héros au-dessus de lui, à la même taille à l'écran quel que soit
## le zoom : on le retrouve d'un coup d'œil au milieu de la ville.

const FONT_SIZE: int = 15
const INK: Color = Color("3a1f2e")
const GOLD: Color = Color("ffe08a")

var text: String = ""

func _ready() -> void:
	z_index = 5

func _process(_delta: float) -> void:
	var zoom: float = maxf(0.05, get_viewport().get_canvas_transform().get_scale().x)
	scale = Vector2.ONE / zoom

func _draw() -> void:
	var font: Font = ThemeDB.fallback_font
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE).x
	var at := Vector2(-w * 0.5, 0.0)
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, 6, INK)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE, GOLD)
