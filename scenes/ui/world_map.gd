extends Control

class_name WorldMap

## La carte du monde (mode Histoire, #270) : les lieux, où est Ewen, où
## l'attend la quête, qui l'accompagne, et le voyage. Le fond est peint par
## tools/pixel-art/make_world_map.py ; les places viennent de
## resources/monde.cfg, sur un dessin de 960 × 540 agrandi à l'écran. Le jeu
## est en pause tant qu'elle est ouverte.

signal closed
## Le navire est arrivé : à la partie d'ouvrir l'autre lieu.
signal travel_requested(to: String, companions: Array[Human])

const PAINTING: Texture2D = preload("res://assets/shared/ui/carte_monde.png")
const SHEET: Vector2 = Vector2(960.0, 540.0)
const SHIP: String = "res://assets/shared/boats/transport_monte_%s.png"
const EWEN: Texture2D = preload("res://assets/shared/ui/far_ewen.png")
const CREST: Texture2D = preload("res://assets/shared/ui/blason_ewen.png")
## La traversée sur la carte, en secondes réelles.
const SAIL_TIME: float = 3.0
## Les tirets de la route, en pixels.
const DASH: float = 9.0
const CARD: Vector2 = Vector2(372.0, 262.0)
## Ceux qui peuvent partir, dans l'ordre des lignes.
const CLASSES: Dictionary = {"villageois": "Villageois", "artisan": "Artisans", "soldat": "Soldats",
	"archer": "Archers", "chevalier": "Chevaliers"}

var game: Node2D = null
## Le lieu choisi sur la carte.
var chosen: String = ""
## Combien de chaque classe partent avec Ewen.
var party: Dictionary = {}
var travel_button: Button
var close_button: Button
var place_buttons: Dictionary = {}

var _sheet: Control
var _over: Control
var _card: PanelContainer
var _name: Label
var _text: Label
var _rows: GridContainer
var _count: Label
var _note: Label
## La traversée en cours : de 0 à 1 ; -1 : à quai.
var _sail: float = -1.0
var _time: float = 0.0

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_to_group(NarratorBox.TRANSIENT_GROUP)
	z_index = 2
	theme = Charte.game_theme()
	var back := ColorRect.new()
	back.color = Charte.VOILE
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	_sheet = Control.new()
	_sheet.size = SHEET
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sheet)
	var paint := TextureRect.new()
	paint.texture = PAINTING
	paint.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	paint.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	paint.size = SHEET
	paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(paint)
	_over = Control.new()
	_over.size = SHEET
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_over.draw.connect(_draw_over)
	_sheet.add_child(_over)
	for id: String in StoryWorld.ids():
		_add_place(id)
	_build_card()
	close_button = Button.new()
	close_button.text = "Fermer"
	close_button.focus_mode = Control.FOCUS_NONE
	Charte.style_hud_button(close_button)
	close_button.pressed.connect(close)
	_sheet.add_child(close_button)
	close_button.position = Vector2(12.0, 12.0)

func _add_place(id: String) -> void:
	var b := Button.new()
	b.text = StoryWorld.name_of(id)
	b.focus_mode = Control.FOCUS_NONE
	Charte.style_hud_button(b, Charte.SIZE_TEXT)
	b.pressed.connect(choose.bind(id))
	_sheet.add_child(b)
	b.reset_size()
	b.position = (spot(id) + Vector2(-b.size.x * 0.5, 44.0)).round()
	place_buttons[id] = b

func _build_card() -> void:
	_card = PanelContainer.new()
	_card.add_theme_stylebox_override("panel", Charte.parchment_box())
	_card.theme = Charte.panel_theme()
	_sheet.add_child(_card)
	_card.custom_minimum_size = Vector2(CARD.x, 0.0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	_card.add_child(box)
	_name = Label.new()
	Charte.style_heading(_name, Charte.SIZE_PANEL_TITLE + 2, Charte.BOIS_SOMBRE)
	box.add_child(_name)
	_text = Label.new()
	Charte.style_text(_text, Charte.SIZE_TEXT)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x = CARD.x - 48.0
	box.add_child(_text)
	_count = Label.new()
	Charte.style_text(_count, Charte.SIZE_TEXT, Charte.PRUNE, true)
	box.add_child(_count)
	_rows = GridContainer.new()
	_rows.columns = 2
	_rows.add_theme_constant_override("h_separation", 14)
	_rows.add_theme_constant_override("v_separation", 3)
	box.add_child(_rows)
	_note = Label.new()
	Charte.style_text(_note, Charte.SIZE_TEXT, Charte.ROUGE_SOMBRE)
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.custom_minimum_size.x = CARD.x - 48.0
	box.add_child(_note)
	travel_button = Button.new()
	travel_button.text = "Voyager"
	travel_button.focus_mode = Control.FOCUS_NONE
	Charte.style_button(travel_button, Charte.Kind.MAIN, Charte.SIZE_BUTTON + 1)
	travel_button.pressed.connect(set_sail)
	box.add_child(travel_button)

static func spot(id: String, key: String = "carte") -> Vector2:
	var at: Array = StoryWorld.value(id, key, [480, 270])
	return Vector2(float(at[0]), float(at[1]))

# --- Ouvrir, choisir ------------------------------------------------------------------
func open() -> void:
	visible = true
	party.clear()
	_sail = -1.0
	_time = 0.0
	_fit()
	# le lieu où la quête attend, sinon le premier où l'on n'est pas
	var quest: String = game.tutorial.quest_elsewhere()
	var first: String = StoryWorld.place_of_quest(quest) if quest != "" else ""
	for id: String in StoryWorld.ids():
		if first == "" and id != StoryWorld.here and _is_known(id):
			first = id
	for id: String in place_buttons:
		(place_buttons[id] as Button).visible = _is_known(id)
	choose(first)

func _is_known(id: String) -> bool:
	return id == StoryWorld.here or StoryWorld.is_known(id, game.tutorial.saved_index())

func close() -> void:
	if not visible or _sail >= 0.0:
		return
	visible = false
	closed.emit()

func choose(id: String) -> void:
	if _sail >= 0.0:
		return
	chosen = id
	for other: String in place_buttons:
		(place_buttons[other] as Button).modulate = Color.WHITE if other == id else Color(1.0, 1.0, 1.0, 0.75)
	_refresh()

func _refresh() -> void:
	_name.text = StoryWorld.name_of(chosen)
	_text.text = Encyclopedia.french_spacing(str(StoryWorld.value(chosen, "texte", "")))
	var away: bool = chosen != StoryWorld.here
	var ready: bool = game.can_travel()
	_note.visible = not away or not ready
	_note.text = Encyclopedia.french_spacing("Ewen est ici." if not away else str(StoryWorld.value("monde", "attente", "")))
	var many: bool = _is_everyone()
	if many:
		for class_id: String in CLASSES:
			party[class_id] = _candidates(class_id).size() if class_id in Forge.WEARERS or bool(StoryWorld.value(StoryWorld.here, "armee", false)) else 0
	elif party_size() > StoryWorld.party_max():
		party.clear()  # il vient de regarder l'îlot
	_rows.visible = away and ready and not many
	_count.visible = away and ready
	travel_button.visible = away and ready
	_count.text = "Avec Ewen et Bao : toute l'armée (%d)" % party_size() if many \
		else "Avec Ewen et Bao : %d sur %d" % [party_size(), StoryWorld.party_max()]
	for c: Node in _rows.get_children():
		_rows.remove_child(c)
		c.queue_free()
	for class_id: String in CLASSES:
		var there: int = _candidates(class_id).size()
		if there > 0:
			_add_row(class_id, there)
	_card.reset_size()
	# en bas à droite, sans sortir de la carte
	_card.position = Vector2(SHEET.x - _card.size.x - 10.0, minf(CARD.y, SHEET.y - _card.size.y - 10.0))

func _add_row(class_id: String, there: int) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	var n: int = int(party.get(class_id, 0))
	for step: int in [-1, 1]:
		var b := Button.new()
		b.text = "−" if step < 0 else "+"
		b.name = "Moins" if step < 0 else "Plus"
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(34.0, 30.0)
		Charte.style_hud_button(b)
		b.disabled = n <= 0 if step < 0 else (n >= there or party_size() >= StoryWorld.party_max())
		b.pressed.connect(take.bind(class_id, step))
		row.add_child(b)
		if step < 0:
			var many := Label.new()
			many.text = str(n)
			many.custom_minimum_size.x = 18.0
			many.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			Charte.style_text(many, Charte.SIZE_TEXT, Charte.PRUNE, true)
			row.add_child(many)
	var what := Label.new()
	what.text = str(CLASSES[class_id])
	Charte.style_text(what, Charte.SIZE_TEXT)
	row.add_child(what)
	row.custom_minimum_size.x = 156.0
	_rows.add_child(row)

## Un de plus, ou un de moins.
func take(class_id: String, step: int) -> void:
	var n: int = int(party.get(class_id, 0)) + step
	if n < 0 or n > _candidates(class_id).size() or (step > 0 and party_size() >= StoryWorld.party_max()):
		return
	party[class_id] = n
	_refresh()

## Toute l'armée part : rien à choisir.
func _is_everyone() -> bool:
	return StoryWorld.all_aboard(chosen, game.tutorial.quest_elsewhere())

func party_size() -> int:
	var out: int = 0
	for class_id: String in party:
		out += int(party[class_id])
	return out

## Ceux qui peuvent partir, les plus proches d'Ewen d'abord.
func _candidates(class_id: String) -> Array[Human]:
	var hero: Hero = game.tutorial.hero()
	var out: Array[Human] = []
	for h: Human in game._villagers:
		if h != hero and is_instance_valid(h) and not h.is_dead() and not h.retired and h.class_id == class_id:
			out.append(h)
	var at: Vector2 = hero.outside_position()
	out.sort_custom(func(a: Human, b: Human) -> bool:
		return a.outside_position().distance_squared_to(at) < b.outside_position().distance_squared_to(at))
	return out

func companions() -> Array[Human]:
	var out: Array[Human] = []
	for class_id: String in party:
		out.append_array(_candidates(class_id).slice(0, int(party[class_id])))
	return out

# --- La traversée ----------------------------------------------------------------------
func set_sail() -> void:
	if _sail >= 0.0 or chosen == StoryWorld.here or not game.can_travel():
		return
	_sail = 0.0
	_card.visible = false
	close_button.visible = false

## La route entre deux quais : une courbe, à `t` de 0 à 1.
static func route(from: String, to: String, t: float) -> Vector2:
	var a: Vector2 = spot(from, "quai")
	var b: Vector2 = spot(to, "quai")
	var bend: Vector2 = (a + b) * 0.5 + Vector2(40.0, 60.0)
	return a.lerp(bend, t).lerp(bend.lerp(b, t), t)

func _process(delta: float) -> void:
	if not visible:
		return
	var real: float = delta / maxf(0.01, Engine.time_scale)
	_time += real
	_fit()
	if _sail >= 0.0 and _sail < 1.0:
		_sail = minf(1.0, _sail + real / SAIL_TIME)
		if _sail >= 1.0:
			travel_requested.emit(chosen, companions())
	_over.queue_redraw()

func _fit() -> void:
	var view: Vector2 = get_viewport_rect().size
	var k: float = minf(view.x / SHEET.x, view.y / SHEET.y)
	_sheet.scale = Vector2.ONE * k
	_sheet.position = ((view - SHEET * k) * 0.5).round()

func _draw_over() -> void:
	_over.draw_rect(Rect2(Vector2.ONE * 3.0, SHEET - Vector2.ONE * 6.0), Charte.OR, false, 3.0)
	if chosen != "" and chosen != StoryWorld.here:
		_draw_route()
	# où est Ewen : son médaillon, qui se balance
	if _sail < 0.0:
		var at: Vector2 = spot(StoryWorld.here) + Vector2(0.0, -46.0 + 3.0 * sin(_time * 3.0))
		Pixels.disc(_over, at, 26.0, 26.0, Charte.OR, 2)
		Pixels.disc(_over, at, 22.0, 22.0, Charte.CREME, 2)
		var size: Vector2 = EWEN.get_size() * 1.5
		_over.draw_texture_rect(EWEN, Rect2((at - size * 0.5).round(), size), false)
	# où l'attend la quête : son blason
	var quest: String = game.tutorial.quest_elsewhere()
	if quest != "":
		var there: Vector2 = spot(StoryWorld.place_of_quest(quest)) + Vector2(-CREST.get_width() * 0.5, -84.0 + 4.0 * sin(_time * 4.0))
		_over.draw_texture(CREST, there.round())

func _draw_route() -> void:
	var length: float = spot(StoryWorld.here, "quai").distance_to(spot(chosen, "quai"))
	var n: int = maxi(2, roundi(length / DASH))
	for i in range(0, n, 2):
		var from: float = float(i) / n
		Pixels.line(_over, route(StoryWorld.here, chosen, from), route(StoryWorld.here, chosen, float(i + 1) / n),
			Charte.OR_CLAIR if _sail >= 0.0 and from <= _sail else Charte.CREME, 4.0, 2)
	var t: float = smoothstep(0.0, 1.0, maxf(0.0, _sail))
	var pos: Vector2 = route(StoryWorld.here, chosen, t)
	var west: bool = spot(chosen, "quai").x < spot(StoryWorld.here, "quai").x
	var ship: Texture2D = load(SHIP % ("ne" if not west else "se"))
	var size: Vector2 = ship.get_size() * 0.5
	var place := Rect2((pos - Vector2(size.x * 0.5, size.y * 0.75)).round(), size)
	place.position.y += 2.0 * sin(_time * 5.0)
	if west:  # vers la gauche : le même dessin, retourné
		place.position.x += size.x
		place.size.x = -size.x
	_over.draw_texture_rect(ship, place, false)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
