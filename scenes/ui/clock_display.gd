extends HBoxContainer

class_name ClockDisplay

## L'horloge du bandeau (#57) : un petit cadran où le soleil, puis la lune,
## avancent d'un bord à l'autre ; la date (« Printemps · Mois 3 · An 1 ») ;
## l'icône du temps qu'il fait (#58).

const TEX_SUN: Texture2D = preload("res://assets/shared/ui/sky_sun.png")
const TEX_MOON: Texture2D = preload("res://assets/shared/ui/sky_moon.png")
const DIAL_SIZE: Vector2 = Vector2(56.0, 30.0)
const ICON_SIZE: float = 28.0
## La date la plus longue à prévoir (saison, mois et année à deux chiffres).
const WIDEST_DATE: String = "Printemps · Jour 3 · Mois 12 · An 99"

## Le cadran : un arc où l'astre avance, du lever au coucher.
class Dial extends Control:
	var clock: GameClock = null

	## L'astre avance d'une fraction de pixel par seconde : on ne le redessine
	## que quand il a bougé d'un dixième de pixel (22/12).
	const FINE: float = 10.0
	var _drawn: Vector2i = Vector2i(-1, -1)

	func _process(_delta: float) -> void:
		if clock == null:
			return
		var t: float = clock.time_of_day()
		var now := Vector2i(floori(t * (size.x + size.y) * 2.0 * FINE), 1 if t >= GameClock.NIGHT_START else 0)
		if now != _drawn:
			_drawn = now
			queue_redraw()

	func _draw() -> void:
		if clock == null:
			return
		var t: float = clock.time_of_day()
		var night: bool = t >= GameClock.NIGHT_START
		# avancée de l'astre sur son arc : le jour pour le soleil, la nuit
		# pour la lune
		var p: float = (t - GameClock.NIGHT_START) / (1.0 - GameClock.NIGHT_START) if night \
			else t / GameClock.NIGHT_START
		var base: Vector2 = Vector2(size.x * 0.5, size.y - 3.0)
		var radius: Vector2 = Vector2(size.x * 0.5 - 7.0, size.y - 10.0)
		var sky: Color = Color(Charte.LILAS_SOMBRE, 0.85) if night else Color(Charte.BLEU_CLAIR, 0.85)
		var arc: PackedVector2Array = []
		for i in 17:
			var a: float = PI + PI * float(i) / 16.0
			arc.append(base + Vector2(cos(a) * radius.x, sin(a) * radius.y))
		var fill: PackedVector2Array = arc.duplicate()
		fill.append(base + Vector2(radius.x, 0.0))
		fill.append(base - Vector2(radius.x, 0.0))
		Pixels.fill(self, fill, sky)
		Pixels.path(self, arc, Charte.OR)
		Pixels.line(self, base - Vector2(radius.x + 3.0, 0.0), base + Vector2(radius.x + 3.0, 0.0), Charte.VERT_SOMBRE, 2.0)
		var a2: float = PI + PI * clampf(p, 0.0, 1.0)
		var at: Vector2 = base + Vector2(cos(a2) * radius.x, sin(a2) * radius.y)
		var tex: Texture2D = TEX_MOON if night else TEX_SUN
		var s: float = 16.0
		draw_texture_rect(tex, Rect2(at - Vector2(s, s) * 0.5, Vector2(s, s)), false)

var clock: GameClock = null
var dial: Dial = null
var date_label: Label = null
var weather_icon: TextureRect = null

func setup(game_clock: GameClock) -> void:
	clock = game_clock
	add_theme_constant_override("separation", 6)
	mouse_filter = Control.MOUSE_FILTER_PASS
	dial = Dial.new()
	dial.clock = clock
	dial.custom_minimum_size = DIAL_SIZE
	dial.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	dial.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(dial)
	date_label = Label.new()
	Charte.style_text(date_label, 14, Charte.OR_CLAIR)
	date_label.add_theme_color_override("font_outline_color", Charte.VOILE)
	date_label.add_theme_constant_override("outline_size", 4)
	date_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	date_label.mouse_filter = Control.MOUSE_FILTER_PASS
	date_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# la place de la date la plus longue, dès le début : l'horloge ne
	# s'élargit pas en cours de partie (les ressources de départ évitent
	# l'interface, #36)
	var font: Font = date_label.get_theme_font("font")
	date_label.custom_minimum_size.x = ceilf(font.get_string_size(WIDEST_DATE, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x) + 8.0
	add_child(date_label)
	weather_icon = TextureRect.new()
	weather_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	weather_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	weather_icon.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
	weather_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	weather_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(weather_icon)
	refresh("")

## Met à jour la date et les bulles d'aide. season : le nom de la saison
## (vide sans climat).
func refresh(season: String, weather_name: String = "", weather_tex: Texture2D = null) -> void:
	var date: String = clock.day_date_text()
	date_label.text = date if season == "" else "%s · %s" % [season, date]
	var hint: String = "Jour %d du mois · %s" % [clock.day_of_month(), hour_text(clock.time_of_day())]
	dial.tooltip_text = hint
	date_label.tooltip_text = hint
	weather_icon.texture = weather_tex
	weather_icon.tooltip_text = weather_name

## L'heure affichée : midi au tiers de la journée, la nuit tombe à 20 h et le
## jour se lève à 4 h.
static func hour_text(t: float) -> String:
	var h: float = fposmod(4.0 + t * 24.0, 24.0)
	return "%d h %02d" % [int(h), int(fposmod(h, 1.0) * 60.0)]
