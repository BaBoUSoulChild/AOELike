extends PanelContainer

class_name NarratorBox

## L'encadré du narrateur (#82), en bas au centre de l'écran. Il ne met pas
## le jeu en pause. Il se referme seul, après le temps de lire le texte, ou
## d'un clic (d'un tap) n'importe où dessus, ou sur sa croix. Les textes
## suivants attendent leur tour ; au-delà de 3 en attente, le plus ancien
## n'est pas affiché (il reste dans la chronique). Un texte qui en rend
## d'autres faux (clé « remplace » de recits.cfg, #106) les retire de la file,
## et prend tout de suite la place de celui affiché s'il en fait partie.
##
## Discret (#150, bilan avant la V1) : l'encadré ne montre que le début du
## texte, en 3 lignes au plus ; le lien « En savoir plus » déplie la suite,
## puis propose l'article de l'encyclopédie qui explique la règle (#84).
## Il ne recouvre jamais une fiche ou un menu (les « obstacles ») : il se
## pose entre eux, en bas, sinon en haut de l'écran ; s'il n'y a de place
## nulle part, il attend, sans que son temps de lecture ne passe.

const WIDTH: float = 440.0
## En dessous de cette largeur, l'encadré cherche une autre place.
const MIN_WIDTH: float = 300.0
const FONT_SIZE: int = 14
const TEXT_COLOR: Color = Color(0.96, 0.92, 0.82)
const BORDER_COLOR: Color = Color(0.85, 0.7, 0.35)
## Le début du texte : les premières phrases, tant qu'elles tiennent dans ce
## nombre de caractères (la première phrase toujours, coupée à 3 lignes).
const SUMMARY_CHARS: int = 150
const SUMMARY_LINES: int = 3
## Temps de lecture : 15 caractères par seconde, plus 2 secondes, entre 5 et
## 18 secondes de jeu.
const CHARS_PER_SECOND: float = 15.0
const MIN_TIME: float = 5.0
const MAX_TIME: float = 18.0
const MAX_WAITING: int = 3
## Écart laissé entre l'encadré et une fiche, un menu ou le bord de l'écran.
const GAP: float = 8.0
## Groupe des fenêtres qui ne restent pas à l'écran : elles peuvent couvrir la
## carte un instant (les tests de placement des ressources les ignorent).
const TRANSIENT_GROUP: StringName = &"ui_passagere"

## Où l'encadré se trouve.
enum Spot { BOTTOM, TOP, WAITING }

## Le joueur demande l'article de l'encyclopédie (#84).
signal article_requested(article: String)

const LINK_COLOR: Color = Color(0.62, 0.83, 1.0)
const MORE_TEXT: String = "En savoir plus →"
const ARTICLE_TEXT: String = "Ouvrir l'article →"

## Les fiches et menus que l'encadré ne doit jamais couvrir (#150).
var blockers: Array[Control] = []
## Bas de l'encadré, en pixels depuis le bas de l'écran (au-dessus de la
## barre d'aide) ; haut de l'encadré quand il se pose en haut.
var bottom_margin: float = 48.0
var top_margin: float = 84.0

var _label: Label
var _more: LinkButton
var _close: Button
var _waiting: Array[Narrator.Entry] = []
var _current: Narrator.Entry = null
var _left: float = 0.0
var _summary: String = ""
var _expanded: bool = false
var _spot: Spot = Spot.BOTTOM

func _init() -> void:
	visible = false
	add_to_group(TRANSIENT_GROUP)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.08, 0.07, 0.88)
	style.border_color = BORDER_COLOR
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 12.0
	style.content_margin_right = 6.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 4)
	add_child(row)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 2)
	row.add_child(box)
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_color", TEXT_COLOR)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.custom_minimum_size.x = WIDTH - 50.0
	box.add_child(_label)
	_more = LinkButton.new()
	_more.text = MORE_TEXT
	_more.focus_mode = Control.FOCUS_NONE
	_more.underline = LinkButton.UNDERLINE_MODE_ON_HOVER
	_more.size_flags_horizontal = Control.SIZE_SHRINK_END
	_more.add_theme_font_size_override("font_size", FONT_SIZE - 1)
	_more.add_theme_color_override("font_color", LINK_COLOR)
	_more.pressed.connect(_on_more_pressed)
	box.add_child(_more)
	_close = Button.new()
	_close.text = "✕"
	_close.flat = true
	_close.focus_mode = Control.FOCUS_NONE
	_close.tooltip_text = "Fermer"
	_close.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_close.add_theme_font_size_override("font_size", FONT_SIZE)
	_close.add_theme_color_override("font_color", BORDER_COLOR)
	_close.pressed.connect(close)
	row.add_child(_close)

## Bas de l'encadré à `bottom` pixels du bas de l'écran ; il s'agrandit vers
## le haut selon la longueur du texte. La place exacte se calcule à chaque
## image, entre les obstacles (fit).
func place(bottom: float, screen_width: float) -> void:
	bottom_margin = bottom
	_set_rect(Spot.BOTTOM, screen_width / 2.0, minf(WIDTH, screen_width - 2.0 * GAP), screen_width)

## Temps laissé pour lire ce texte (secondes de jeu).
static func reading_time(text: String) -> float:
	return clampf(2.0 + text.length() / CHARS_PER_SECOND, MIN_TIME, MAX_TIME)

## Le début d'un texte : ses premières phrases, tant qu'elles tiennent dans
## SUMMARY_CHARS caractères (la première toujours, coupée si elle est trop
## longue).
static func summary_of(text: String) -> String:
	var sentences: Array[String] = []
	var start: int = 0
	var i: int = 0
	while i < text.length():
		var ch: String = text[i]
		if (ch == "." or ch == "!" or ch == "?" or ch == "…") and i + 1 < text.length() and text[i + 1] == " " \
				and i + 2 < text.length() and _starts_sentence(text[i + 2]):
			sentences.append(text.substr(start, i + 1 - start))
			start = i + 2
			i += 2
			continue
		i += 1
	if start < text.length():
		sentences.append(text.substr(start))
	var out: String = sentences[0] if not sentences.is_empty() else text
	for k: int in range(1, sentences.size()):
		if out.length() + 1 + sentences[k].length() > SUMMARY_CHARS:
			break
		out += " " + sentences[k]
	# une première phrase très longue : coupée à un mot, avec « … »
	if out.length() > SUMMARY_CHARS + 30:
		var cut: int = out.rfind(" ", SUMMARY_CHARS)
		out = out.left(cut if cut > 0 else SUMMARY_CHARS).trim_suffix(",").trim_suffix(" :") + "…"
	return out

static func _starts_sentence(ch: String) -> bool:
	return ch == "«" or ch == "(" or (ch.to_upper() == ch and ch.to_lower() != ch) or (ch >= "0" and ch <= "9")

func say(entry: Narrator.Entry) -> void:
	_waiting = _waiting.filter(func(w: Narrator.Entry) -> bool: return not entry.replaces.has(w.event))
	if _current == null or entry.replaces.has(_current.event):
		_show(entry)
		return
	_waiting.append(entry)
	while _waiting.size() > MAX_WAITING:
		_waiting.pop_front()

## Texte raconté en cours (même s'il attend une place), ou "" s'il n'y en a pas.
func current_text() -> String:
	return _current.text if _current != null else ""

## Ce que l'encadré montre : le début du texte, ou tout une fois déplié.
func shown_text() -> String:
	return _label.text

func is_expanded() -> bool:
	return _expanded

## Où l'encadré s'est posé (en bas, en haut, ou en attente d'une place).
func spot() -> Spot:
	return _spot

func waiting_count() -> int:
	return _waiting.size()

## Ferme le texte affiché et passe au suivant.
func close() -> void:
	if _waiting.is_empty():
		_current = null
		visible = false
	else:
		_show(_waiting.pop_front())

## L'article proposé sous le texte affiché, ou "".
func current_article() -> String:
	if _current == null or not _current.first or _current.article == "" or not Encyclopedia.has_article(_current.article):
		return ""
	return _current.article

## Vrai s'il reste du texte à déplier.
func has_more() -> bool:
	return _current != null and not _expanded and _summary != _current.text

## « En savoir plus » : déplie la suite (et laisse le temps de la lire), puis
## ouvre l'article.
func _on_more_pressed() -> void:
	if has_more():
		expand()
		return
	var article: String = current_article()
	close()
	if article != "":
		article_requested.emit(article)

## Montre tout le texte, et laisse le temps de le lire.
func expand() -> void:
	if _current == null:
		return
	_expanded = true
	_label.max_lines_visible = -1
	_label.text = Encyclopedia.french_spacing(_current.text)
	_left = maxf(_left, reading_time(_current.text))
	_refresh_link()
	fit()

func _refresh_link() -> void:
	if has_more():
		_more.text = MORE_TEXT
		_more.visible = true
	else:
		_more.text = ARTICLE_TEXT if _expanded or _summary == _current.text else MORE_TEXT
		_more.visible = current_article() != ""

func _show(entry: Narrator.Entry) -> void:
	_current = entry
	_expanded = false
	_summary = summary_of(entry.text)
	# typographie française : jamais « : » seul en début de ligne (recette du sprint 14)
	_label.text = Encyclopedia.french_spacing(_summary)
	_label.max_lines_visible = SUMMARY_LINES
	_refresh_link()
	_left = reading_time(_summary)
	visible = true
	fit()

## Cherche une place libre : en bas entre les obstacles, sinon en haut,
## sinon l'encadré attend (caché, son temps de lecture arrêté).
func fit() -> void:
	if _current == null:
		return
	var view: Vector2 = get_viewport_rect().size if is_inside_tree() else Vector2(960, 540)
	var h: float = get_combined_minimum_size().y
	var bottom_y: float = view.y - bottom_margin
	for spot_try: Spot in [Spot.BOTTOM, Spot.TOP]:
		var top: float = bottom_y - h if spot_try == Spot.BOTTOM else top_margin
		var span: Vector2 = _free_span(top, top + h, view.x)
		var w: float = minf(WIDTH, span.y - span.x)
		if w >= MIN_WIDTH:
			var cx: float = clampf(view.x / 2.0, span.x + w / 2.0, span.y - w / 2.0)
			_set_rect(spot_try, cx, w, view.x)
			visible = true
			return
	_spot = Spot.WAITING
	visible = false

## La bande libre [gauche, droite] entre les obstacles qui touchent cette
## hauteur d'écran.
func _free_span(top: float, bottom: float, view_w: float) -> Vector2:
	var left: float = GAP
	var right: float = view_w - GAP
	for b: Control in blockers:
		if not is_instance_valid(b) or not b.is_visible_in_tree():
			continue
		var r: Rect2 = b.get_global_rect()
		if r.size.x <= 0.0 or r.end.y <= top or r.position.y >= bottom:
			continue
		if r.get_center().x < view_w / 2.0:
			left = maxf(left, r.end.x + GAP)
		else:
			right = minf(right, r.position.x - GAP)
	return Vector2(left, right)

func _set_rect(where: Spot, cx: float, w: float, _view_w: float) -> void:
	_spot = where
	_label.custom_minimum_size.x = w - 50.0
	anchor_left = 0.0
	anchor_right = 0.0
	offset_left = cx - w / 2.0
	offset_right = cx + w / 2.0
	# la hauteur du texte : l'encadré rétrécit aussi quand le texte raccourcit
	var h: float = get_combined_minimum_size().y
	if where == Spot.BOTTOM:
		anchor_top = 1.0
		anchor_bottom = 1.0
		offset_bottom = -bottom_margin
		offset_top = offset_bottom - h
		grow_vertical = Control.GROW_DIRECTION_BEGIN
	else:
		anchor_top = 0.0
		anchor_bottom = 0.0
		offset_top = top_margin
		offset_bottom = offset_top + h
		grow_vertical = Control.GROW_DIRECTION_END

func _process(delta: float) -> void:
	if _current == null:
		return
	fit()
	if _spot == Spot.WAITING:
		return  # il attend une place : son temps de lecture ne passe pas
	_left -= delta
	if _left <= 0.0:
		close()

func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		close()
	elif event is InputEventScreenTouch:
		accept_event()  # la souris émulée fera l'action
