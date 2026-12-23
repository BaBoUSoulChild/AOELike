extends RaidBoat

class_name HeronBoat

## Une barque de Port-Héron (mode Histoire, quête 4) : la barque des pillards
## aux couleurs de Kevin, menée par des figurants. Personne ne s'y noie :
## coulée, son équipage rentre à la nage (HeronAssault). Elle ne s'enregistre
## pas : une partie reprise recommence la quête.

## Elle a touché le sable.
signal ashore(boat: HeronBoat)

const ART: String = "res://assets/shared/boats/navire_heron_%s_%s.png"
## Trois quarts de la taille des navires qui ont traversé la mer.
const SCALE: float = 0.75

static var _looks: Dictionary = {}

## Kevin parle, ou c'est la sienne : plus personne ne tire dessus.
var truce: bool = false
var landed_here: bool = false
## Au mouillage, tout l'équipage à bord : elle garde l'îlot (quête 9).
var moored: bool = false

func _update_state(delta: float) -> void:
	if moored and not leaving:
		_waited = 0.0  # elle n'attend pas de débarquer
	super._update_state(delta)

func has_crew() -> bool:
	return not leaving

func can_sail() -> bool:
	return not aground and not is_dead()

func is_targetable() -> bool:
	return not truce and super.is_targetable()

func get_class_label() -> String:
	return "Barque de Port-Héron"

## Ses lances ne sont pas des unités : elle prévient, et la mise en scène les
## fait descendre.
func disembark() -> Array[Human]:
	landing_goal = Vector2.INF
	if not landed_here and not leaving and not is_dead():
		landed_here = true
		stop()
		ashore.emit(self)
	return [] as Array[Human]

func _views() -> Array[Texture2D]:
	var state: String = "vide0" if landed_here and not leaving else "monte%d" % (floori(_row / ROW_TIME * ROW_BEATS) % ROW_BEATS)
	if not _looks.has(state):
		_looks[state] = ["e", "se", "s", "ne", "n"].map(func(d: String) -> Texture2D: return load(ART % [state, d]))
	var out: Array[Texture2D] = []
	out.assign(_looks[state])
	return out

func _build_visuals() -> void:
	super._build_visuals()
	_sprite.scale = Vector2.ONE * SCALE
