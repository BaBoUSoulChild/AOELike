extends Node2D

class_name TownCenter

signal villager_produced
## Détruit (#38) : il devient une ruine.
signal destroyed
## Son état de dégâts change (#45) : intact, endommagé, en feu, ruine.
signal damage_state_changed(state: DamageStates.State)

## Groupe des bâtiments : les villageois les contournent au lieu de marcher
## dessus (voir Unit._steer).
const GROUP: StringName = &"buildings"

const TEXTURE: Texture2D = preload("res://assets/shared/buildings/town_center.png")
const SPRITE_SCALE: float = 0.6
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -39.0)
const PRODUCTION_TIME: float = 5.0
## Points de vie (#38).
const MAX_HP: float = 600.0
## États de dégâts (#45) : un dessin par état, à la même taille et au même
## ancrage (tirés de town_center.png par
## tools/pixel-art/make_town_center_damage.py).
const TEX_DAMAGED: Texture2D = preload("res://assets/shared/buildings/town_center_damaged.png")
const TEX_BURNING: Texture2D = preload("res://assets/shared/buildings/town_center_burning.png")
const TEX_RUIN: Texture2D = preload("res://assets/shared/buildings/town_center_ruin.png")
## En feu : les flammes sortent de ces trous du toit (pixels du dessin).
const FIRE_SPOTS: Array[Vector2] = [Vector2(62.0, 104.0), Vector2(152.0, 112.0), Vector2(112.0, 136.0)]
## Réparation (#45), comme dans Age of Empires II : remettre 100 % de ses PV
## coûte la moitié de ses matériaux, payés au fur et à mesure. Le Town Center
## n'est pas constructible ; son coût de référence est de 200 bois.
const REFERENCE_COST_WOOD: int = 200
const REPAIR_COST_SHARE: float = 0.5
## Anneau de sélection au sol, à la taille de l'emprise (dessiné sous le sprite).
const TEX_RING: Texture2D = preload("res://assets/shared/ui/selection_ring_building.png")

## Zone de clic du sprite (toit compris) : enveloppe convexe des pixels opaques,
## en coordonnées locales. Générée par tools/hit_shapes.py.
## La ruine est plus basse : sa propre zone de clic.
const HIT_RUIN: Array[Vector2] = [Vector2(-65.4, -36.6), Vector2(0.6, -57.0), Vector2(65.4, -36.6), Vector2(63.0, 0.6), Vector2(58.2, 4.8), Vector2(18.6, 25.2), Vector2(-3.0, 33.0), Vector2(-58.2, 4.8), Vector2(-63.6, 0.0)]
const HIT_SPRITE: Array[Vector2] = [Vector2(-65.4, -36.6), Vector2(-10.2, -88.8), Vector2(0.6, -94.2), Vector2(65.4, -36.6), Vector2(63.0, 0.6), Vector2(-0.6, 31.8), Vector2(-63.6, 0.0)]

var is_selected: bool = false

var _sprite: Sprite2D = null
var _ring: Sprite2D = null
var _queue: int = 0
var _time_left: float = 0.0
var health: Health = null
var _hp_bar: HealthBar = null
var _ruined: bool = false
var damage_state: DamageStates.State = DamageStates.State.INTACT
var _flames: Flames = null
## Bois déjà payé pour la réparation, pas encore employé.
var repair_credit: float = 0.0

func _ready() -> void:
	add_to_group(GROUP)
	health = Health.new()
	health.name = "Health"
	health.setup(MAX_HP)
	add_child(health)
	health.died.connect(_on_destroyed)
	health.hurt.connect(_on_hurt)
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
	_flames = Flames.new()
	var spots: Array[Vector2] = []
	var half: Vector2 = TEXTURE.get_size() / 2.0
	for px: Vector2 in FIRE_SPOTS:
		spots.append((px - half + SPRITE_OFFSET) * SPRITE_SCALE)
	_flames.setup(spots, SPRITE_SCALE)
	_flames.visible = false
	add_child(_flames)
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
## un obstacle sur la carte, et ne se répare pas (décision du PO).
func _on_destroyed(_source: Node) -> void:
	_ruined = true
	_queue = 0
	_update_damage_state()
	destroyed.emit()

## Un coup reçu : son dessin suit ses points de vie. À 0, c'est la ruine
## qui s'en charge (pas de « en feu » juste avant).
func _on_hurt(_amount: float, _source: Node) -> void:
	if health.hp > 0.0:
		_update_damage_state()

func _update_damage_state() -> void:
	var state: DamageStates.State = DamageStates.state_for(health)
	if state == damage_state:
		return
	damage_state = state
	_sprite.texture = [TEXTURE, TEX_DAMAGED, TEX_BURNING, TEX_RUIN][state]
	_flames.visible = state == DamageStates.State.BURNING
	damage_state_changed.emit(state)

## Réparable : abîmé, mais pas en ruine.
func can_be_repaired() -> bool:
	return not _ruined and health.is_wounded()

## Bois à payer par point de vie réparé.
func repair_wood_per_hp() -> float:
	return REFERENCE_COST_WOOD * REPAIR_COST_SHARE / health.max_hp

## Remonte ses points de vie (le bois est payé par le jeu) ; renvoie les PV
## vraiment rendus.
func repair(hp: float) -> float:
	if not can_be_repaired():
		return 0.0
	var before: float = health.hp
	health.heal(hp)
	_update_damage_state()
	return health.hp - before

func are_flames_visible() -> bool:
	return _flames.visible

func get_flames() -> Flames:
	return _flames

func get_texture() -> Texture2D:
	return _sprite.texture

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
	return Geometry2D.is_point_in_polygon(local, PackedVector2Array(HIT_RUIN if _ruined else HIT_SPRITE))

func is_ring_visible() -> bool:
	return _ring.visible

func get_footprint_half() -> Vector2:
	return FOOTPRINT_HALF

func get_deposit_position() -> Vector2:
	return global_position
