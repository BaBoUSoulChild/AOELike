extends Control

class_name Bubbles

## Les bulles des personnages (#83) : qui parle, quand, et combien à la fois.
##
## Les répliques sont dans resources/recits.cfg ([bulles.<réplique>]). Pas de
## bavardage :
## - une même réplique n'est pas redite par le même personnage avant sa
##   pause, ni par personne avant sa pause globale (partagée par les
##   répliques d'un même groupe : toutes les réponses aux ordres) ;
## - un personnage n'a qu'une bulle à la fois ;
## - au plus MAX_SHOWN bulles à l'écran : une nouvelle ne prend la place
##   d'une autre que si elle est plus prioritaire (importante, puis d'un
##   personnage sélectionné) ;
## - un personnage hors de l'écran, ou à l'abri, ne parle pas.
## Le réglage Settings.bubbles laisse tout passer, seulement les
## importantes, ou rien.
##
## Placé tout au fond de la couche d'interface : les bulles passent sous les
## boutons et les panneaux, et ne prennent jamais un clic.

const PREFIX: String = "bulles."
const MAX_SHOWN: int = 4
const DEFAULT_PAUSE: float = 6.0
## Un personnage parle s'il est à l'écran, à cette marge près.
const SCREEN_MARGIN: float = 8.0
## Écart entre la tête et la pointe de la bulle.
const HEAD_GAP: float = 6.0

var _shown: Array[SpeechBubble] = []
var _last: Dictionary = {}
var _last_kind: Dictionary = {}
var _time: float = 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_to_group(NarratorBox.TRANSIENT_GROUP)
	_rng.randomize()
	Settings.ensure_loaded()

## Fait dire une réplique à ce personnage. vars : valeurs des {…} en plus
## des siennes ({nom}, {e}…). text : une phrase déjà écrite (sinon tirée
## dans le fichier). Renvoie la bulle, ou null s'il se tait.
func say(unit: Unit, kind: String, vars: Dictionary = {}, text: String = "") -> SpeechBubble:
	var section: String = PREFIX + kind
	if not Recits.has_section(section):
		push_warning("Bulles : pas de réplique « %s »" % kind)
		return null
	if not is_instance_valid(unit) or unit.is_dead() or not unit.is_visible_in_tree():
		return null
	var important: bool = bool(Recits.value(section, "important", false))
	if not _allowed(important) or not _on_screen(unit):
		return null
	var key: String = "%d:%s" % [unit.get_instance_id(), kind]
	if _time - float(_last.get(key, -INF)) < float(Recits.value(section, "pause", DEFAULT_PAUSE)):
		return null
	var group: String = str(Recits.value(section, "groupe", kind))
	if _time - float(_last_kind.get(group, -INF)) < float(Recits.value(section, "pause_globale", 0.0)):
		return null
	if text == "":
		text = _pick(unit, section)
	var all_vars: Dictionary = unit.name_vars()
	all_vars.merge(vars, true)
	text = text.format(all_vars)
	if text == "":
		return null
	var priority: int = (2 if important else 0) + (1 if unit.is_selected else 0)
	# une bulle à la fois par personnage
	var own: SpeechBubble = bubble_of(unit)
	if own != null:
		if own.important and priority <= own.priority:
			return null
		_remove(own)
	# pas plus de MAX_SHOWN à l'écran
	if _shown.size() >= MAX_SHOWN:
		var weakest: SpeechBubble = _shown[0]
		for b: SpeechBubble in _shown:
			if b.priority < weakest.priority:
				weakest = b
		if weakest.priority >= priority:
			return null
		_remove(weakest)
	_last[key] = _time
	_last_kind[group] = _time
	var bubble := SpeechBubble.new()
	bubble.setup(unit, kind, text, unit.get_display_name() if unit is Human else "")
	bubble.important = important
	bubble.priority = priority
	add_child(bubble)
	_shown.append(bubble)
	_place(bubble)
	return bubble

func bubble_of(unit: Unit) -> SpeechBubble:
	for b: SpeechBubble in _shown:
		if b.unit == unit:
			return b
	return null

func shown() -> Array[SpeechBubble]:
	return _shown

func clear() -> void:
	for b: SpeechBubble in _shown.duplicate():
		_remove(b)

## Toutes, seulement les importantes, ou aucune.
func _allowed(important: bool) -> bool:
	match Settings.bubbles:
		Settings.BubbleMode.ALL:
			return true
		Settings.BubbleMode.IMPORTANT:
			return important
		_:
			return false

## Courageux ou peureux, s'il a ses propres phrases ; sinon le texte commun.
func _pick(unit: Unit, section: String) -> String:
	var own_key: String = "courageux" if unit.is_brave() else "peureux"
	if Recits.has_key(section, own_key):
		return Recits.pick(section, own_key, _rng)
	return Recits.pick(section, "texte", _rng)

func _head(unit: Unit) -> Vector2:
	return unit.get_global_transform_with_canvas() * Vector2(0.0, unit.hit_rect.position.y - HEAD_GAP)

func _on_screen(unit: Unit) -> bool:
	return get_viewport_rect().grow(-SCREEN_MARGIN).has_point(_head(unit))

func _remove(bubble: SpeechBubble) -> void:
	_shown.erase(bubble)
	bubble.queue_free()

func _process(delta: float) -> void:
	_time += delta
	for b: SpeechBubble in _shown.duplicate():
		var gone: bool = not is_instance_valid(b.unit) or b.unit.is_dead() or not b.unit.is_visible_in_tree()
		if gone or not b.advance(delta):
			_remove(b)
	# du plus bas au plus haut à l'écran : une bulle qui en chevauche une
	# autre déjà placée monte au-dessus
	var order: Array[SpeechBubble] = _shown.duplicate()
	order.sort_custom(func(a: SpeechBubble, b: SpeechBubble) -> bool: return _head(a.unit).y > _head(b.unit).y)
	var placed: Array[Rect2] = []
	for b: SpeechBubble in order:
		_place(b)
		for r: Rect2 in placed:
			if r.intersects(b.get_rect()):
				b.position.y = r.position.y - b.size.y - SpeechBubble.TAIL.y
		placed.append(b.get_rect())

## La pointe sur la tête du personnage.
func _place(bubble: SpeechBubble) -> void:
	bubble.reset_size()
	var head: Vector2 = _head(bubble.unit)
	bubble.position = (head - Vector2(bubble.size.x * 0.5, bubble.size.y + SpeechBubble.TAIL.y)).round()
