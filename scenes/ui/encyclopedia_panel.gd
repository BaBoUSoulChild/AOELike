extends PanelContainer

class_name EncyclopediaPanel

## La fenêtre de l'encyclopédie (#84) : le sommaire par thème à gauche,
## l'article à droite. Ouverte depuis l'écran titre, le bouton
## « Encyclopédie » en jeu, ou le lien « En savoir plus » du narrateur. En
## jeu, la partie est en pause pendant la lecture.

const WIDTH: float = 880.0
const HEIGHT: float = 500.0
const INDEX_WIDTH: float = 210.0
const FONT_SIZE: int = 14
const TITLE_COLOR: Color = Color(0.85, 0.7, 0.35)
const TEXT_COLOR: Color = Color(0.96, 0.92, 0.82)

signal closed

var _tree: Tree
var _title: Label
var _text: RichTextLabel
var _current: String = ""
var _items: Dictionary = {}
var _was_paused: bool = false

func _init() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS  # utilisable pendant la pause
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_to_group(NarratorBox.TRANSIENT_GROUP)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.08, 0.07, 0.97)
	style.border_color = TITLE_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(14.0)
	add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	var head := HBoxContainer.new()
	box.add_child(head)
	var heading := Label.new()
	heading.text = "Encyclopédie"
	heading.add_theme_font_size_override("font_size", 20)
	heading.add_theme_color_override("font_color", TITLE_COLOR)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(heading)
	var close_button := Button.new()
	close_button.text = "Fermer"
	close_button.focus_mode = Control.FOCUS_NONE
	close_button.pressed.connect(close)
	head.add_child(close_button)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	box.add_child(body)
	_tree = Tree.new()
	_tree.hide_root = true
	_tree.custom_minimum_size.x = INDEX_WIDTH
	_tree.focus_mode = Control.FOCUS_NONE
	_tree.add_theme_font_size_override("font_size", FONT_SIZE)
	_tree.item_selected.connect(_on_item_selected)
	body.add_child(_tree)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 8)
	body.add_child(page)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 20)
	_title.add_theme_color_override("font_color", TEXT_COLOR)
	page.add_child(_title)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.add_theme_font_size_override("normal_font_size", FONT_SIZE)
	_text.add_theme_font_size_override("bold_font_size", FONT_SIZE)
	_text.add_theme_font_size_override("italics_font_size", FONT_SIZE)
	_text.add_theme_color_override("default_color", TEXT_COLOR)
	_text.add_theme_constant_override("line_separation", 3)
	_text.meta_clicked.connect(func(meta: Variant) -> void: show_article(str(meta)))
	page.add_child(_text)
	_build_index()

func _build_index() -> void:
	var root: TreeItem = _tree.create_item()
	for theme: Dictionary in Encyclopedia.themes():
		var t: TreeItem = _tree.create_item(root)
		t.set_text(0, theme["titre"])
		t.set_autowrap_mode(0, TextServer.AUTOWRAP_WORD_SMART)
		t.set_selectable(0, false)
		t.set_custom_color(0, TITLE_COLOR)
		for id: String in theme["articles"]:
			var a: TreeItem = _tree.create_item(t)
			a.set_text(0, Encyclopedia.title(id))
			# un titre trop long passe à la ligne au lieu d'être coupé (#115)
			a.set_autowrap_mode(0, TextServer.AUTOWRAP_WORD_SMART)
			a.set_text_overrun_behavior(0, TextServer.OVERRUN_NO_TRIMMING)
			a.set_tooltip_text(0, Encyclopedia.title(id))
			a.set_metadata(0, id)
			_items[id] = a

## Centre la fenêtre à l'écran (plus petite sur un petit écran).
func place(screen: Vector2) -> void:
	var w: float = minf(WIDTH, screen.x - 32.0)
	var h: float = minf(HEIGHT, screen.y - 32.0)
	set_anchors_preset(Control.PRESET_CENTER)
	offset_left = -w / 2.0
	offset_right = w / 2.0
	offset_top = -h / 2.0
	offset_bottom = h / 2.0

## Ouvre l'encyclopédie, sur cet article (sinon le premier). pause : met la
## partie en pause pendant la lecture.
func open(article: String = "", pause: bool = true) -> void:
	_was_paused = get_tree().paused
	visible = true
	if pause:
		get_tree().paused = true
	var ids: Array[String] = Encyclopedia.article_ids()
	if article == "" or not _items.has(article):
		article = _current if _current != "" else (ids[0] if not ids.is_empty() else "")
	show_article(article)

func close() -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = _was_paused
	closed.emit()

func is_open() -> bool:
	return visible

func current_article() -> String:
	return _current

## Le texte affiché, sans mise en forme (pour les tests).
func page_text() -> String:
	return _text.get_parsed_text()

func show_article(id: String) -> void:
	if not Encyclopedia.has_article(id):
		return
	_current = id
	_title.text = Encyclopedia.title(id)
	_text.text = Encyclopedia.to_bbcode(id)
	_text.scroll_to_line(0)
	var item: TreeItem = _items.get(id, null)
	if item != null and not item.is_selected(0):
		item.select(0)
		_tree.scroll_to_item(item)

func _on_item_selected() -> void:
	var item: TreeItem = _tree.get_selected()
	if item != null and item.get_metadata(0) != null:
		show_article(str(item.get_metadata(0)))

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
