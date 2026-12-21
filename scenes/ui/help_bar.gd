extends HBoxContainer

class_name HelpBar

## Zone d'instructions (#61) : une ligne discrète en bas de l'écran, réservée
## aux commandes de souris, de clavier ou de doigt. Son texte dépend de la
## sélection (le jeu le fixe) ; aucun événement ne l'écrase. Le bouton « ? »
## la replie et la déplie. Une ligne trop longue pour l'écran passe à la
## ligne au lieu de sortir à droite (recette du sprint 14).

const FONT_SIZE: int = 13

var folded: bool = false
var _toggle: Button
var _panel: PanelContainer
var _label: Label

func _ready() -> void:
	add_theme_constant_override("separation", 4)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toggle = Button.new()
	_toggle.text = "?"
	_toggle.tooltip_text = "Replier ou déplier les instructions"
	_toggle.custom_minimum_size = Vector2(32.0, 32.0)
	_toggle.focus_mode = Control.FOCUS_NONE
	_toggle.pressed.connect(toggle)
	add_child(_toggle)

	_panel = PanelContainer.new()
	# la charte (§ 12.7) : un voile prune léger, la ligne reste discrète
	var style: StyleBoxFlat = Charte.veil_box(Color(Charte.CREME, 0.25), 0.62, 6)
	style.content_margin_top = 2.0
	style.content_margin_bottom = 2.0
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	_panel.add_theme_stylebox_override("panel", style)
	Charte.style_hud_button(_toggle)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)
	_label = Label.new()
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Charte.style_text(_label, FONT_SIZE, Charte.CREME)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_label)
	resized.connect(_fit)

func set_text(text: String) -> void:
	if _label.text != text:
		_label.text = text
		_fit()

## Largeur du texte sur une seule ligne, marges du cadre comprises.
func one_line_width() -> float:
	var font: Font = _label.get_theme_font("font")
	return font.get_string_size(_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, FONT_SIZE).x \
		+ _panel.get_theme_stylebox("panel").get_minimum_size().x

## Le texte tient-il sur une ligne à côté du bouton « ? » ? Sinon, le cadre
## prend toute la largeur et le texte passe à la ligne.
func _fit() -> void:
	if _label == null:
		return
	var room: float = size.x - _toggle.size.x - get_theme_constant("separation")
	var wrap: bool = room > 0.0 and one_line_width() > room
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL if wrap else Control.SIZE_FILL

## Vrai si le texte passe à la ligne.
func is_wrapped() -> bool:
	return _label.autowrap_mode != TextServer.AUTOWRAP_OFF

func get_text() -> String:
	return _label.text

## Les instructions sont-elles affichées (barre dépliée) ?
func is_open() -> bool:
	return _panel.visible

func toggle() -> void:
	folded = not folded
	_panel.visible = not folded
	reset_size()
