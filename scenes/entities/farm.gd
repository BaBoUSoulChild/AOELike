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
const TEX_SOWN: Texture2D = preload("res://assets/civilizations/bretons/buildings/farm/farm_sown.png")
const TEX_GROWING: Texture2D = preload("res://assets/civilizations/bretons/buildings/farm/farm_growing.png")
const TEX_RIPE: Texture2D = preload("res://assets/civilizations/bretons/buildings/farm/farm_ripe.png")
const TEX_FALLOW: Texture2D = preload("res://assets/civilizations/bretons/buildings/farm/farm_fallow.png")
## La clôture seule (les deux côtés du fond), aux mêmes pixels que le champ.
const TEX_FENCE: Texture2D = preload("res://assets/civilizations/bretons/buildings/farm/farm_fence.png")
## Largeur d'un tronçon de clôture, trié à la hauteur de son pied.
const FENCE_STEP: float = 40.0
const SPRITE_SCALE: float = 1.0
## Le centre de l'emprise est au point ANCHOR du dessin de CANVAS.
const CANVAS: Vector2 = Vector2(1040, 584)
const ANCHOR: Vector2 = Vector2(520, 312)
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -20.0)  # CANVAS / 2 - ANCHOR

## Le champ (#71), une fois la ferme terminée.
var field: ResourceNode = null
var _shown: Texture2D = null
## Le champ est plat (25/12) : son dessin et son anneau se trient au coin du
## fond, sous tous ceux qui marchent dessus. Trié à son centre, comme un
## bâtiment, il cachait ceux de sa moitié haute.
var _soil: Node2D = null
var _fence: Array[Sprite2D] = []
## Le limon fertile laissé par un tsunami (#285) : les secondes qu'il lui
## reste (0 : pas de limon), et la part de bonus pas encore ramassée (la
## moisson se compte en unités entières).
var silt_left: float = 0.0
var _silt_rest: float = 0.0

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

## Ce que le limon ajoute à la moisson (0,5 : 50 % de plus).
static func silt_bonus() -> float:
	return maxf(0.0, Tsunami.num("limon_bonus", 0.5))

## Combien de temps il enrichit le champ, en secondes de jeu.
static func silt_seconds() -> float:
	return maxf(0.0, Tsunami.num("limon_mois", 2.0)) * GameClock.MONTH_SECONDS

## La mer a laissé son limon. Un second tsunami le renouvelle, sans l'ajouter.
func enrich() -> void:
	silt_left = silt_seconds()

func is_silted() -> bool:
	return built and not _ruined and silt_left > 0.0

## La nourriture en plus pour cette moisson, que le champ ne perd pas ;
## jamais plus que « room », ce que le moissonneur peut encore prendre. Le
## reste attend le coup de faucille suivant.
func silt_extra(harvested: int, room: int) -> int:
	if not is_silted() or harvested <= 0:
		return 0
	_silt_rest += float(harvested) * silt_bonus()
	var extra: int = clampi(floori(_silt_rest + 0.0001), 0, maxi(0, room))
	_silt_rest -= float(extra)
	return extra

## Le limon s'épuise ; une ferme en ruine le perd.
func _wash_silt(delta: float) -> void:
	silt_left = 0.0 if _ruined else maxf(0.0, silt_left - delta)
	if silt_left <= 0.0:
		_silt_rest = 0.0

func _build_visual() -> void:
	super._build_visual()
	y_sort_enabled = true
	_soil = Node2D.new()
	add_child(_soil)
	move_child(_soil, 0)
	_ring.reparent(_soil, false)
	_sprite.reparent(_soil, false)
	# la clôture, par tronçons : devant ceux qui sont derrière elle, derrière
	# ceux qui sont dans le champ
	var x: float = -CANVAS.x * 0.5
	while x < CANVAS.x * 0.5:
		var w: float = minf(FENCE_STEP, CANVAS.x * 0.5 - x)
		var foot: float = absf(x + w * 0.5) * 0.5 - get_footprint_half().y
		var part := Sprite2D.new()
		part.texture = TEX_FENCE
		part.centered = false
		part.region_enabled = true
		part.region_rect = Rect2(x + ANCHOR.x, 0.0, w, CANVAS.y)
		part.position = Vector2(x, foot)
		part.offset = Vector2(0.0, -ANCHOR.y - foot)
		add_child(part)
		_fence.append(part)
		x += w
	_lay_flat()

func _refresh_look() -> void:
	super._refresh_look()
	_lay_flat()

## Terminé, le champ est à plat ; en chantier, il se trie comme les autres.
func _lay_flat() -> void:
	if _soil == null:
		return
	var up := Vector2(0.0, -get_footprint_half().y) if built else Vector2.ZERO
	_soil.position = up
	_ring.position = -up
	_sprite.position = -up
	for part: Sprite2D in _fence:
		part.visible = built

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
	if silt_left > 0.0:
		_wash_silt(delta)
	if built and not _ruined:
		var t: Texture2D = field_texture()
		if t != _shown:
			_shown = t
			_refresh_look()
