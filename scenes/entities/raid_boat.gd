extends Boat

class_name RaidBoat

## La barque des pillards (#230) : elle amène un raid par la mer. Elle va droit
## à sa plage, y débarque tout son monde, puis repart, un rameur à bord, vers
## l'endroit d'où elle est venue, et disparaît. Elle ne tire pas : c'est en mer
## qu'il faut l'arrêter. Coulée au large, ses occupants se noient ; près de la
## rive, ils finissent à la nage (les règles de tous les bateaux, Boat).
##
## Le choix de la plage et le départ d'un raid sont dans SeaRaid.

## Le coup de rame : quatre dessins, et la durée du tour complet.
const ROW_BEATS: int = 4
const ROW_TIME: float = 1.3
## Le dessin : échelle 1, ligne de flottaison au point d'ancrage.
const SPRITE_SCALE: float = 1.0
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -75.0)
## Arrêtée au large sans pouvoir toucher terre, elle attend ce temps avant de
## mettre tout le monde à l'eau : un raid finit toujours par débarquer.
const PATIENCE: float = 4.0
## Le temps de s'effacer au loin.
const FADE_TIME: float = 1.2

static var _art: Dictionary = {}

## Le point de la plage visée, et celui où elle retourne ensuite.
var beach: Vector2 = Vector2.INF
var way_out: Vector2 = Vector2.INF
## Elle repart vide : elle ne vaut plus une flèche.
var leaving: bool = false
var _waited: float = 0.0
var _row: float = 0.0
var _fade: float = -1.0
var _forced: bool = false

func _init() -> void:
	super._init("barque_pillards")
	faction = Faction.ENEMY

## En route vers cette plage ; elle repartira vers `out`.
func sail_to(landing: Vector2, out: Vector2) -> void:
	beach = landing
	way_out = out
	order_move(landing)
	landing_goal = landing

## Vide, elle repart d'où elle vient.
func leave() -> void:
	if leaving or is_dead():
		return
	leaving = true
	if is_stranded() or way_out == Vector2.INF:
		_fade = FADE_TIME
	else:
		order_move(way_out)

func can_sail() -> bool:
	return (has_crew() or leaving) and not aground and not is_dead()

func is_targetable() -> bool:
	return not leaving and super.is_targetable()

## Les quais du village ne sont pas pour elle : elle ne touche que la plage.
func _quay_port() -> Port:
	return null

func is_ashore() -> bool:
	return _forced or super.is_ashore()

func _update_state(delta: float) -> void:
	super._update_state(delta)
	if is_dead():
		return
	if _fade >= 0.0:
		_fade -= delta
		modulate.a = clampf(_fade / FADE_TIME, 0.0, 1.0)
		if _fade < 0.0:
			queue_free()
		return
	if leaving:
		if is_stranded() or (not _moving and not aground):
			_fade = FADE_TIME
		return
	if not has_crew():
		return
	# jetée à terre par un tsunami : elle débarque là où la vague l'a laissée
	if is_stranded():
		if position.distance_to(beach_point()) < 2.0:
			landing_goal = beach_point()
			disembark()
		return
	if _moving or aground:
		_waited = 0.0
		return
	_waited += delta
	if _waited >= PATIENCE:
		_forced = true
		landing_goal = beach
		disembark()

# -------------------------------------------------------------------------------
# Dessin
# -------------------------------------------------------------------------------
## Cinq vues par état (« monte », « vide ») et par temps du coup de rame.
static func art(state: String, beat: int) -> Array:
	var key: String = "%s%d" % [state, beat]
	if not _art.has(key):
		_art[key] = ["e", "se", "s", "ne", "n"].map(func(d: String) -> Texture2D:
			return load("res://assets/shared/boats/barque_pillards_%s_%s.png" % [key, d]))
	return _art[key]

func _views() -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	out.assign(art(_look_state(), floori(_row / ROW_TIME * ROW_BEATS) % ROW_BEATS))
	return out

func _update_sprite(delta: float) -> void:
	if velocity.length_squared() > 1.0:
		_row = fmod(_row + delta, ROW_TIME)
	super._update_sprite(delta)

func _build_visuals() -> void:
	super._build_visuals()
	hit_rect = Rect2(-100.0, -150.0, 200.0, 190.0)
	_sprite.offset = SPRITE_OFFSET
	_sprite.scale = Vector2.ONE * SPRITE_SCALE
	_hp_bar.position = Vector2(0.0, bar_height())

# -------------------------------------------------------------------------------
# Sauvegarde
# -------------------------------------------------------------------------------
func to_dict() -> Dictionary:
	var d: Dictionary = super.to_dict()
	d["plage"] = SaveGame.v2(beach)
	d["retour"] = SaveGame.v2(way_out)
	d["repart"] = leaving
	return d

func load_dict(d: Dictionary) -> void:
	super.load_dict(d)
	sail_to(SaveGame.to_v2(d.get("plage")), SaveGame.to_v2(d.get("retour")))
	if bool(d.get("repart", false)):
		leave()
