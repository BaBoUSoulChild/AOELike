extends Building

class_name TownCenter

## La Maison commune : dépôt de toutes les ressources, refuge des peureux, et
## production des villageois. Tout le reste (points de vie, dégâts,
## réparation, file de production) vient de la base commune Building (#53).
## Il n'est pas constructible : il est là dès le début, avec des fondations
## parfaites (#55).

const TEXTURE: Texture2D = preload("res://assets/shared/buildings/town_center.png")
## Dessins au nouveau style (tools/pixel-art/make_town_center_v2.py), à la
## bonne taille : emprise de 6 tuiles, échelle 1. Toile 800 × 780, centre
## de l'emprise en (400, 570).
const SPRITE_SCALE: float = 1.0
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -180.0)
## Points de vie (#38).
const MAX_HP: float = 600.0
## États de dégâts (#45) : un dessin par état, à la même taille et au même
## ancrage (tirés par
## tools/pixel-art/make_town_center_v2.py).
const TEX_DAMAGED: Texture2D = preload("res://assets/shared/buildings/town_center_damaged.png")
const TEX_BURNING: Texture2D = preload("res://assets/shared/buildings/town_center_burning.png")
const TEX_RUIN: Texture2D = preload("res://assets/shared/buildings/town_center_ruin.png")
## Négligé (#55), sous 50 % d'entretien : tiré par tools/pixel-art/make_town_center_v2.py.
const TEX_NEGLECTED: Texture2D = preload("res://assets/shared/buildings/town_center_neglected.png")
## En feu : les flammes sortent de ces trous du toit (pixels du dessin).
const FIRE_SPOTS: Array[Vector2] = [Vector2(225.0, 363.0), Vector2(554.0, 374.0), Vector2(362.0, 362.0)]
## Coût de référence (#53) : il n'est pas constructible, mais il vaut
## 200 bois. La réparation en coûte la moitié (#45).
const REFERENCE_COST_WOOD: int = 200

## Zone de clic du sprite (toit compris) : enveloppe convexe des pixels opaques,
## en coordonnées locales. Générée par tools/hit_shapes.py.
## La ruine est plus basse : sa propre zone de clic.
const HIT_RUIN: Array[Vector2] = [Vector2(-272.3, -134.9), Vector2(-256.0, -143.0), Vector2(-236.0, -152.0), Vector2(-0.6, -248.2), Vector2(20.0, -246.0), Vector2(38.0, -237.0), Vector2(210.0, -150.0), Vector2(250.0, -124.0), Vector2(385.7, 0.6), Vector2(170.0, 109.0), Vector2(0.5, 193.2), Vector2(-384.6, 0.7)]
const HIT_SPRITE: Array[Vector2] = [Vector2(-384.0, 0.0), Vector2(-305.0, -176.0), Vector2(0.0, -541.0), Vector2(2.0, -541.0), Vector2(20.0, -540.0), Vector2(306.0, -176.0), Vector2(385.0, 0.0), Vector2(385.0, 1.0), Vector2(1.0, 193.0), Vector2(0.0, 193.0), Vector2(-384.0, 1.0)]

## Places de population de départ (#90) ; les maisons en ajoutent.
const PLACES: int = 10

## Emprise au sol : 6 tuiles de côté, 18 m (#125, un manoir), en losange
## (demi-largeur, demi-hauteur).
const FOOTPRINT_TILES: int = 6
const FOOTPRINT_HALF: Vector2 = Vector2(64.0, 32.0) * FOOTPRINT_TILES

## La nuit (#57), ses fenêtres s'éclairent : les vitres en jaune chaud, tirées
## du dessin par tools/pixel-art/make_town_center_v2.py.
const TEX_LIGHTS: Texture2D = preload("res://assets/shared/buildings/town_center_lights.png")
var _lights: Sprite2D = null

func _init() -> void:
	type_id = "town_center"
	built = true
	foundation_quality = 1.0

func display_name() -> String:
	return "Maison commune"

func is_proper_noun() -> bool:
	return true

## « la Maison commune » (#176) : les textes s'accordent au féminin.
func is_feminine() -> bool:
	return true

func get_cost() -> Dictionary:
	return {"bois": REFERENCE_COST_WOOD}

func get_max_hp() -> float:
	return MAX_HP

func get_footprint_tiles() -> int:
	return FOOTPRINT_TILES

func get_places() -> int:
	return PLACES if not _ruined else 0

func get_products() -> Array[String]:
	return ["villageois", "artisan"]

func _state_textures() -> Array[Texture2D]:
	return [TEXTURE, TEX_DAMAGED, TEX_BURNING, TEX_RUIN]

func _neglected_texture() -> Texture2D:
	return TEX_NEGLECTED

## Le dessin est fait à la taille de son emprise (nouveau style).
func _drawing_tiles() -> int:
	return FOOTPRINT_TILES

func _sprite_scale() -> float:
	return SPRITE_SCALE

func _sprite_offset() -> Vector2:
	return SPRITE_OFFSET

func _fire_spots() -> Array[Vector2]:
	return FIRE_SPOTS

func _drawing_hit_polygon() -> Array[Vector2]:
	return HIT_RUIN if _ruined else HIT_SPRITE

func _drawing_bar_height() -> float:
	return 400.0

func is_refuge() -> bool:
	return not _ruined

func get_footprint_half() -> Vector2:
	return FOOTPRINT_HALF

func _build_visual() -> void:
	super._build_visual()
	_lights = Sprite2D.new()
	_lights.texture = TEX_LIGHTS
	_lights.scale = Vector2(display_scale(), display_scale())
	_lights.offset = SPRITE_OFFSET
	_lights.visible = false
	add_child(_lights)
	move_child(_lights, _sprite.get_index() + 1)

func _process(delta: float) -> void:
	super._process(delta)
	_update_lights()

## Fenêtres éclairées : de la tombée du jour à l'aube, tant que le Town
## Center est debout et pas en feu. La lumière compense le bleu de la nuit.
func _update_lights() -> void:
	var on: float = Conditions.darkness
	_lights.visible = on > 0.01 and built and (damage_state == DamageStates.State.INTACT \
		or damage_state == DamageStates.State.DAMAGED)
	if _lights.visible:
		var c: Color = Conditions.compensation()
		_lights.modulate = Color(c.r, c.g, c.b, on)

func are_lights_on() -> bool:
	return _lights != null and _lights.visible

func get_deposit_position() -> Vector2:
	return global_position

## La Maison commune accepte toutes les ressources (#135), s'il est debout.
func accepts(_resource_type: int) -> bool:
	return not is_ruined()
