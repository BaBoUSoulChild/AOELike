extends Node2D

class_name TownCenter

signal villager_produced
## Détruit (#38) : il devient une ruine.
signal destroyed

## Groupe des bâtiments : les villageois les contournent au lieu de marcher
## dessus (voir Unit._steer).
const GROUP: StringName = &"buildings"

const TEXTURE: Texture2D = preload("res://assets/shared/buildings/town_center.png")
const SPRITE_SCALE: float = 0.6
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -39.0)
const PRODUCTION_TIME: float = 5.0
## Points de vie (#38).
const MAX_HP: float = 600.0
## Ruine, en attendant ses dessins (#45) : assombri et tassé.
const RUIN_TINT: Color = Color(0.42, 0.38, 0.36)
const RUIN_SQUASH: float = 0.55
## Anneau de sélection au sol, à la taille de l'emprise (dessiné sous le sprite).
const TEX_RING: Texture2D = preload("res://assets/shared/ui/selection_ring_building.png")

## Zone de clic du sprite (toit compris) : enveloppe convexe des pixels opaques,
## en coordonnées locales. Générée par tools/hit_shapes.py.
const HIT_SPRITE: Array[Vector2] = [Vector2(-65.4, -36.6), Vector2(-10.2, -88.8), Vector2(0.6, -94.2), Vector2(65.4, -36.6), Vector2(63.0, 0.6), Vector2(-0.6, 31.8), Vector2(-63.6, 0.0)]

var is_selected: bool = false

var _sprite: Sprite2D = null
var _ring: Sprite2D = null
var _queue: int = 0
var _time_left: float = 0.0
var health: Health = null
var _hp_bar: HealthBar = null
var _ruined: bool = false

func _ready() -> void:
	add_to_group(GROUP)
	health = Health.new()
	health.name = "Health"
	health.setup(MAX_HP)
	add_child(health)
	health.died.connect(_on_destroyed)
	_build_visual()

func _build_visual() -> void:
	_ring = Sprite2D.new()
	_ring.texture = TEX_RING
	_ring.visible = false
	add_child(_ring)
	_sprite = Sprite2D.new()
	_sprite.texture = TEXTURE
	_sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	_sprite.offset = SPRITE_OFFSET
	add_child(_sprite)
	_hp_bar = HealthBar.new(96.0)
	_hp_bar.position = Vector2(0.0, -104.0)
	_hp_bar.visible = false
	add_child(_hp_bar)

func _process(delta: float) -> void:
	# barre de vie : quand il est sélectionné ou abîmé
	_hp_bar.visible = not _ruined and (is_selected or health.is_wounded())
	if _hp_bar.visible:
		_hp_bar.set_ratio(health.ratio())
	if _queue <= 0:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		_queue -= 1
		if _queue > 0:
			_time_left = PRODUCTION_TIME
		emit_signal("villager_produced")

func enqueue_villager() -> void:
	if _ruined:
		return
	if _queue == 0:
		_time_left = PRODUCTION_TIME
	_queue += 1

func get_queue_size() -> int:
	return _queue

func get_time_left() -> float:
	return _time_left if _queue > 0 else 0.0

func take_damage(amount: float, source: Node = null) -> float:
	return health.take_damage(amount, source)

func is_ruined() -> bool:
	return _ruined

## À 0 PV, il devient une ruine : plus de production ni de dépôt. Il reste
## un obstacle sur la carte.
func _on_destroyed(_source: Node) -> void:
	_ruined = true
	_queue = 0
	_sprite.modulate = RUIN_TINT
	# tassé vers le sol : le bas du dessin reste à sa place
	var half_h: float = TEXTURE.get_height() / 2.0
	_sprite.scale.y = SPRITE_SCALE * RUIN_SQUASH
	_sprite.offset.y = (SPRITE_OFFSET.y + half_h) / RUIN_SQUASH - half_h
	destroyed.emit()

func set_selected(value: bool) -> void:
	is_selected = value
	_ring.visible = value

## Emprise au sol du bâtiment : losange d'une tuile (demi-largeur, demi-hauteur).
const FOOTPRINT_HALF: Vector2 = Vector2(64.0, 32.0)

## Vrai si le point touche le bâtiment : emprise au sol ou sprite (murs, toit).
func contains_point(world_pos: Vector2) -> bool:
	var local: Vector2 = world_pos - global_position
	if (absf(local.x) / FOOTPRINT_HALF.x + absf(local.y) / FOOTPRINT_HALF.y) <= 1.0:
		return true
	return Geometry2D.is_point_in_polygon(local, PackedVector2Array(HIT_SPRITE))

func is_ring_visible() -> bool:
	return _ring.visible

func get_footprint_half() -> Vector2:
	return FOOTPRINT_HALF

func get_deposit_position() -> Vector2:
	return global_position
