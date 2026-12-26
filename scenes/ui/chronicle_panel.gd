extends PanelContainer

class_name ChroniclePanel

## La chronique (#82) : tout ce que le narrateur a raconté depuis le début
## de la partie, daté, du plus ancien au plus récent. On y relit l'histoire
## de sa partie. Le jeu est en pause pendant la lecture.

const WIDTH: float = 600.0
const HEIGHT: float = 380.0
const FONT_SIZE: int = 14
## La charte (§ 12.7) : un parchemin, comme les Réglages de l'écran titre.
const DATE_COLOR: Color = Charte.BOIS_SOMBRE
const TEXT_COLOR: Color = Charte.PRUNE

signal closed
## Le joueur demande l'article de l'encyclopédie d'une ligne (#84).
signal article_requested(article: String)

const LINK_COLOR: Color = Color("5a7fb3")  # eau sombre, lisible sur le parchemin

var _list: VBoxContainer
var _empty: Label

func _init() -> void:
	visible = false
	add_to_group(NarratorBox.TRANSIENT_GROUP)
	process_mode = Node.PROCESS_MODE_ALWAYS  # reste utilisable pendant la pause
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = Charte.panel_theme()
	var style: StyleBoxFlat = Charte.parchment_box()
	style.set_content_margin_all(16.0)
	add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	add_child(box)
	var head := HBoxContainer.new()
	box.add_child(head)
	var title := Label.new()
	title.text = "Chronique du village"
	Charte.style_heading(title, 24)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var close_button := Button.new()
	close_button.text = "Fermer"
	close_button.focus_mode = Control.FOCUS_NONE
	Charte.style_button(close_button, Charte.Kind.NORMAL)
	close_button.pressed.connect(close)
	head.add_child(close_button)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)
	_empty = Label.new()
	_empty.text = "Rien à raconter pour l'instant."
	_empty.add_theme_color_override("font_color", TEXT_COLOR)
	_list.add_child(_empty)

## Centre la fenêtre à l'écran (plus petite sur un petit écran).
func place(screen: Vector2) -> void:
	var w: float = minf(WIDTH, screen.x - 32.0)
	var h: float = minf(HEIGHT, screen.y - 32.0)
	set_anchors_preset(Control.PRESET_CENTER)
	offset_left = -w / 2.0
	offset_right = w / 2.0
	offset_top = -h / 2.0
	offset_bottom = h / 2.0

func open(entries: Array[Narrator.Entry]) -> void:
	for child: Node in _list.get_children():
		if child != _empty:
			child.queue_free()
	_empty.visible = entries.is_empty()
	for e: Narrator.Entry in entries:
		_list.add_child(_make_line(e))
	visible = true
	get_tree().paused = true

func close() -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = false
	closed.emit()

func is_open() -> bool:
	return visible

## Lignes affichées (pour les tests) : « date · texte ».
func lines() -> Array[String]:
	var out: Array[String] = []
	for child: Node in _list.get_children():
		if child is RichTextLabel and not child.is_queued_for_deletion():
			out.append((child as RichTextLabel).get_parsed_text())
	return out

func _make_line(e: Narrator.Entry) -> RichTextLabel:
	var line := RichTextLabel.new()
	line.bbcode_enabled = true
	line.fit_content = true
	line.scroll_active = false
	line.mouse_filter = Control.MOUSE_FILTER_PASS  # le doigt fait défiler la liste (#298)
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_theme_font_size_override("normal_font_size", FONT_SIZE)
	line.add_theme_color_override("default_color", TEXT_COLOR)
	line.text = "[color=#%s]%s[/color] · %s" % [DATE_COLOR.to_html(false), e.date(), Encyclopedia.french_spacing(e.text).replace("[", "[lb]")]
	if e.article != "" and Encyclopedia.has_article(e.article):
		line.text += "  [url=%s][color=#%s]En savoir plus →[/color][/url]" % [e.article, LINK_COLOR.to_html(false)]
		line.meta_clicked.connect(func(meta: Variant) -> void: article_requested.emit(str(meta)))
	return line

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
