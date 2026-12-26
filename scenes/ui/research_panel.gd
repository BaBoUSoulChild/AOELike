extends PanelContainer

class_name ResearchPanel

## Le panneau « Recherches » de la bibliothèque (#85) : l'arbre des
## techniques, la recherche en cours et sa progression. Au milieu de
## l'écran ; il s'ouvre depuis la fiche d'une bibliothèque, se ferme par ✕ ou
## Échap. Une ligne par technique (resources/techniques.cfg) : son nom, son
## état, ce qu'elle change, son prix et ce qu'il faut connaître avant, et le
## bouton « Rechercher ».

signal start_requested(id: String)
signal abandon_requested

const WIDTH: float = 560.0
const GAP: float = 8.0
const LIST_HEIGHT: float = 300.0
const TITLE_SIZE: int = 16
const NAME_SIZE: int = 14
const TEXT_SIZE: int = 12
const LABEL_COLOR: Color = Color(0.8, 0.78, 0.7)
const VALUE_COLOR: Color = Color(1.0, 0.95, 0.55)
const KNOWN_COLOR: Color = Color(0.6, 0.9, 0.6)
const LOCKED_COLOR: Color = Color(0.62, 0.6, 0.56)
const STATE_WORDS: Dictionary = {
	Techniques.KNOWN: "découverte", Techniques.RUNNING: "en cours", Techniques.OPEN: "",
	Techniques.LOCKED: "verrouillée", Techniques.LATER: "bientôt",
}

## Le savoir réuni par seconde en ce moment, et les chercheurs au travail :
## la partie les règle avant refresh().
var rate: float = 0.0
var researchers: int = 0
## affordable(prix) : le village peut-il payer ? (la partie le donne)
var affordable: Callable = func(_c: Dictionary) -> bool: return true

var _current: Label
var _bar: ProgressBar
var _abandon: Button
var _rows: Dictionary = {}
var _scroll: ScrollContainer

func _ready() -> void:
	# passager, comme l'encyclopédie : il se referme
	add_to_group(NarratorBox.TRANSIENT_GROUP)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# la charte (§ 12.7) : le voile prune, presque plein, on y lit des textes
	var style: StyleBoxFlat = Charte.veil_box(Color(Charte.CREME, 0.35), 0.95)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 10.0
	add_theme_stylebox_override("panel", style)
	custom_minimum_size = Vector2(WIDTH, 0.0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	add_child(box)
	var head := HBoxContainer.new()
	box.add_child(head)
	var title := Label.new()
	title.text = "Recherches de la bibliothèque"
	title.add_theme_font_size_override("font_size", TITLE_SIZE)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var close := Button.new()
	close.text = "✕"
	close.focus_mode = Control.FOCUS_NONE
	close.tooltip_text = "Fermer (Échap)"
	close.pressed.connect(close_panel)
	head.add_child(close)
	_current = _label("", TEXT_SIZE, VALUE_COLOR)
	_current.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_current.custom_minimum_size = Vector2(WIDTH - 28.0, 0.0)
	box.add_child(_current)
	var line := HBoxContainer.new()
	box.add_child(line)
	_bar = ProgressBar.new()
	_bar.min_value = 0.0
	_bar.max_value = 100.0
	_bar.custom_minimum_size = Vector2(0.0, 16.0)
	_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(_bar)
	_abandon = Button.new()
	_abandon.text = "Abandonner"
	_abandon.focus_mode = Control.FOCUS_NONE
	_abandon.add_theme_font_size_override("font_size", TEXT_SIZE)
	_abandon.tooltip_text = "Arrête la recherche en cours : son prix est rendu, le savoir réuni est perdu"
	_abandon.pressed.connect(func() -> void: abandon_requested.emit())
	line.add_child(_abandon)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0.0, LIST_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 10
	_scroll = scroll
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	for id: String in Techniques.ids():
		list.add_child(_make_row(id))
	visible = false

func _label(text: String, font_size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	return l

func _make_row(id: String) -> Control:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 1)
	var head := HBoxContainer.new()
	row.add_child(head)
	var name_label := _label(Techniques.display_name(id), NAME_SIZE, Color.WHITE)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(name_label)
	var state := _label("", TEXT_SIZE, LABEL_COLOR)
	head.add_child(state)
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_PASS  # un doigt qui glisse fait défiler la liste
	button.add_theme_font_size_override("font_size", TEXT_SIZE)
	button.pressed.connect(func() -> void: start_requested.emit(id))
	head.add_child(button)
	var text := _label(Techniques.summary(id), TEXT_SIZE, LABEL_COLOR)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(WIDTH - 50.0, 0.0)
	row.add_child(text)
	var info := _label("", TEXT_SIZE, LOCKED_COLOR)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size = Vector2(WIDTH - 50.0, 0.0)
	row.add_child(info)
	_rows[id] = {"name": name_label, "state": state, "button": button, "info": info}
	return row

## Le bord du cadre de la quête, à droite : le panneau s'arrête avant (#298).
var right_limit: float = INF

## Au milieu de l'écran, ou plus à gauche pour laisser lire la quête.
func place(view: Vector2) -> void:
	reset_size()
	position = ((view - size) / 2.0).floor()
	position.x = maxf(0.0, minf(position.x, right_limit - GAP - size.x))

func open_panel() -> void:
	visible = true
	# au-dessus du narrateur et des toasts
	if get_parent() != null:
		get_parent().move_child(self, -1)
	refresh()
	place(get_viewport().get_visible_rect().size)
	# les textes à la ligne ne connaissent leur hauteur qu'après une image
	place.call_deferred(get_viewport().get_visible_rect().size)

func close_panel() -> void:
	visible = false

## Met le panneau à jour (la partie l'appelle tant qu'il est ouvert).
func refresh() -> void:
	if not visible:
		return
	var cur: String = Techniques.current
	var text: String
	if cur == "":
		text = "Aucune recherche en cours : choisissez une technique ci-dessous."
	else:
		text = "En cours : %s, %d %%" % [Techniques.display_name(cur), floori(Techniques.ratio() * 100.0)]
		if researchers <= 0:
			text += ". Aucun chercheur au travail : elle n'avance pas. Sélectionnez des personnages, puis clic droit sur la bibliothèque."
		else:
			var left: float = (Techniques.points(cur) - Techniques.progress) / maxf(0.01, rate)
			text += " (%d chercheur%s, encore %s environ)" % [researchers, "s" if researchers > 1 else "", _duration(left)]
	_set_text(_current, text)
	_bar.value = Techniques.ratio() * 100.0
	_bar.visible = cur != ""
	_abandon.visible = cur != ""
	for id: String in _rows:
		_refresh_row(id)

static func _duration(seconds: float) -> String:
	if seconds < 60.0:
		return "%d s" % maxi(1, ceili(seconds))
	return "%d min" % ceili(seconds / 60.0)

func _refresh_row(id: String) -> void:
	var row: Dictionary = _rows[id]
	var st: String = Techniques.state_of(id)
	var state: Label = row["state"]
	_set_text(state, STATE_WORDS.get(st, ""))
	state.add_theme_color_override("font_color", KNOWN_COLOR if st == Techniques.KNOWN else LABEL_COLOR)
	(row["name"] as Label).add_theme_color_override("font_color",
		KNOWN_COLOR if st == Techniques.KNOWN else (LOCKED_COLOR if st in [Techniques.LOCKED, Techniques.LATER] else Color.WHITE))
	var button: Button = row["button"]
	var cost: Dictionary = Techniques.cost(id)
	var show_button: bool = st == Techniques.OPEN
	button.visible = show_button
	if show_button:
		_set_button(button, "Rechercher")
		var ok: bool = affordable.call(cost)
		var busy: bool = Techniques.current != ""
		button.disabled = busy or not ok
		button.tooltip_text = "Une recherche est déjà en cours" if busy \
			else ("Lancer la recherche : %s" % Costs.text(cost) if ok else "Pas assez de ressources : %s" % Costs.text(cost))
	var info: String = ""
	match st:
		Techniques.KNOWN:
			info = "Découverte : son effet s'applique déjà."
		Techniques.RUNNING:
			info = "Recherche en cours : %d %%." % floori(Techniques.ratio() * 100.0)
		Techniques.LATER:
			info = "Bientôt dans le jeu : ce qu'elle débloque n'existe pas encore."
		Techniques.LOCKED:
			var names: Array[String] = []
			for p: String in Techniques.missing(id):
				names.append(Techniques.display_name(p))
			info = "Il faut d'abord découvrir : %s. Prix : %s." % [", ".join(PackedStringArray(names)), Costs.text(cost)]
		_:
			info = "Prix : %s ; savoir à réunir : %d." % [Costs.text(cost), roundi(Techniques.points(id))]
	_set_text(row["info"], info)

func _set_text(l: Label, text: String) -> void:
	if l.text != text:
		l.text = text

func _set_button(b: Button, text: String) -> void:
	if b.text != text:
		b.text = text

## Le bouton d'une technique, entier dans la partie visible de la liste ?
func shows_button(id: String) -> bool:
	return _scroll.get_global_rect().grow(1.0).encloses(get_button(id).get_global_rect())

## Fait défiler la liste jusqu'à une technique.
func scroll_to(id: String) -> void:
	_scroll.ensure_control_visible(get_button(id))

## Pour les tests.
func get_button(id: String) -> Button:
	return _rows[id]["button"] if _rows.has(id) else null

func get_state_text(id: String) -> String:
	return (_rows[id]["state"] as Label).text if _rows.has(id) else ""

func get_current_text() -> String:
	return _current.text
