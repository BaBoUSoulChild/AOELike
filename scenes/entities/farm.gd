extends Building

class_name Farm

## La ferme (#71) : un champ qu'un personnage cultive. Terminée, elle porte
## un champ (une ResourceNode de nourriture, field) que les villageois
## récoltent comme un buisson de baies, et dont ils rapportent la récolte au
## Maison commune. Épuisé, le champ reste en chaume : il faut le ressemer, ce
## qui coûte du bois. En hiver, en climat tempéré, rien ne pousse.
##
## On marche à travers champs : la ferme n'est pas un obstacle.

## Dessins au nouveau style, tirés par tools/pixel-art/make_farm_v2.py : le
## champ à ses stades, à la bonne taille (emprise de 8 tuiles, échelle 1).
const TEX_SOWN: Texture2D = preload("res://assets/shared/buildings/farm_sown.png")
const TEX_GROWING: Texture2D = preload("res://assets/shared/buildings/farm_growing.png")
const TEX_RIPE: Texture2D = preload("res://assets/shared/buildings/farm_ripe.png")
const TEX_FALLOW: Texture2D = preload("res://assets/shared/buildings/farm_fallow.png")
const SPRITE_SCALE: float = 1.0
## Le centre de l'emprise est au point ANCHOR du dessin de CANVAS.
const CANVAS: Vector2 = Vector2(1040, 584)
const ANCHOR: Vector2 = Vector2(520, 312)
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -20.0)  # CANVAS / 2 - ANCHOR

## Le champ (#71), une fois la ferme terminée.
var field: ResourceNode = null
var _shown: Texture2D = null

func _init() -> void:
	type_id = "ferme"

## Le champ en cours : nourriture qu'il donne avant d'être ressemé.
## La technique « Agriculture » (#85) l'augmente.
static func field_food() -> int:
	return roundi(float(BuildingCatalog.sheet("ferme").get("nourriture", 300)) * Techniques.factor("champ"))

## Prix pour ressemer un champ épuisé.
static func reseed_cost() -> Dictionary:
	var c: Variant = BuildingCatalog.sheet("ferme").get("ressemer", {"bois": 30})
	return (c as Dictionary).duplicate() if c is Dictionary else {"bois": 30}

## La moisson par rapport à la cueillette (recette du 16/12 : un champ de
## 300 se vidait en 40 secondes).
static func harvest_share() -> float:
	return float(BuildingCatalog.sheet("ferme").get("rendement", 0.25))

func is_walkable() -> bool:
	return true

## En chaume : la moisson est finie, il faut ressemer.
func is_fallow() -> bool:
	return built and not _ruined and (field == null or not is_instance_valid(field) or field.is_depleted())

func food_left() -> int:
	return field.quantity if field != null and is_instance_valid(field) and not field.is_depleted() else 0

## Le dessin du champ selon ce qu'il reste à récolter : mûr, plus clair à
## mesure qu'on moissonne, puis en chaume.
func field_texture() -> Texture2D:
	if is_fallow():
		return TEX_FALLOW
	var ratio: float = float(field.quantity) / maxf(1.0, float(field.initial_quantity()))
	if ratio > 0.66:
		return TEX_RIPE
	return TEX_GROWING if ratio > 0.33 else TEX_SOWN

func _state_textures() -> Array[Texture2D]:
	var t: Texture2D = field_texture() if built else TEX_SOWN
	return [t, t, t, TEX_FALLOW]

## Le dessin est fait à la taille de son emprise, 8 tuiles (nouveau style).
func _drawing_tiles() -> int:
	return 8

func _sprite_scale() -> float:
	return SPRITE_SCALE

func _sprite_offset() -> Vector2:
	return SPRITE_OFFSET

## Un champ est plat : on le touche sur toute son emprise au sol.
func _hit_polygon() -> Array[Vector2]:
	var h: Vector2 = get_footprint_half()
	return [Vector2(0.0, -h.y), Vector2(h.x, 0.0), Vector2(0.0, h.y), Vector2(-h.x, 0.0)]

func _bar_height() -> float:
	return get_footprint_half().y + 20.0

func _process(delta: float) -> void:
	super._process(delta)
	if built and not _ruined:
		var t: Texture2D = field_texture()
		if t != _shown:
			_shown = t
			_refresh_look()
