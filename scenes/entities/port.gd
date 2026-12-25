extends Building

class_name Port

## Un bâtiment de la rive (#223) : le port de pêche (#225) et le chantier
## naval (#226). Il se pose à cheval sur la plage : un côté entier de son
## emprise est dans l'eau (le ponton), la moitié au moins est à terre. Devant
## le ponton, son quai : les bateaux qu'il bâtit y sortent, y accostent, y
## déchargent et s'y réparent. Règles de pose : Marine.site_side().

## Dessins au nouveau style (tools/pixel-art/make_ports.py), à la bonne
## taille. Deux vues : l'eau devant à droite, l'eau derrière à gauche ; les
## deux autres côtés sont leur image dans un miroir. Intact, abîmé, en feu,
## en ruine, en bois ou en pierre ; la zone de clic et les foyers sont affichés par le script.
const LOOKS: Dictionary = {
	"port_peche": {
		"tuiles": 3, "offset": Vector2(0.0, -80.0), "barre": -200.0,
		"front": [
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_front.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_front_damaged.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_front_burning.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_front_ruin.png"),
		],
		"front_pierre": [
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_stone_front.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_stone_front_damaged.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_stone_front_burning.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_stone_front_ruin.png"),
		],
		"back": [
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_back.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_back_damaged.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_back_burning.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_back_ruin.png"),
		],
		"back_pierre": [
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_stone_back.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_stone_back_damaged.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_stone_back_burning.png"),
			preload("res://assets/civilizations/bretons/buildings/fishing_port/fishing_port_stone_back_ruin.png"),
		],
		"clic_front": [
			Vector2(-148.0, -69.0), Vector2(-53.0, -181.5), Vector2(38.0, -136.0), Vector2(85.0, -98.0), Vector2(112.0, -64.0),
			Vector2(139.0, 16.0), Vector2(131.8, 37.6), Vector2(47.9, 79.6), Vector2(-86.0, 54.0), Vector2(-192.5, 0.8),
		],
		"clic_ruine_front": [
			Vector2(-147.0, -41.0), Vector2(-83.0, -74.0), Vector2(0.5, -96.1), Vector2(67.0, -79.0), Vector2(119.0, -37.0),
			Vector2(139.1, 15.8), Vector2(131.8, 37.6), Vector2(47.9, 79.6), Vector2(-86.0, 54.0), Vector2(-192.7, 0.6),
		],
		"feu_front": [
			Vector2(164, 145), Vector2(200, 158),
		],
		"clic_back": [
			Vector2(-131.8, -51.3), Vector2(-34.2, -136.2), Vector2(48.0, -131.0), Vector2(136.0, -87.0), Vector2(183.0, -49.0),
			Vector2(193.2, 0.9), Vector2(0.5, 97.2), Vector2(-106.6, 43.7), Vector2(-136.0, -12.0), Vector2(-142.1, -34.1),
		],
		"clic_ruine_back": [
			Vector2(-131.6, -51.7), Vector2(-55.0, -90.0), Vector2(-47.0, -90.0), Vector2(75.0, -59.0), Vector2(165.0, -30.0),
			Vector2(193.6, 0.7), Vector2(0.5, 97.2), Vector2(-106.6, 43.7), Vector2(-136.0, -12.0), Vector2(-142.1, -34.1),
		],
		"feu_back": [
			Vector2(262, 194), Vector2(298, 207),
		],
	},
	"chantier_naval": {
		"tuiles": 4, "offset": Vector2(0.0, -100.0), "barre": -260.0,
		"front": [
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_front.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_front_damaged.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_front_burning.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_front_ruin.png"),
		],
		"front_pierre": [
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_stone_front.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_stone_front_damaged.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_stone_front_burning.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_stone_front_ruin.png"),
		],
		"back": [
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_back.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_back_damaged.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_back_burning.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_back_ruin.png"),
		],
		"back_pierre": [
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_stone_back.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_stone_back_damaged.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_stone_back_burning.png"),
			preload("res://assets/civilizations/bretons/buildings/shipyard/shipyard_stone_back_ruin.png"),
		],
		"clic_front": [
			Vector2(-52.2, -220.1), Vector2(46.0, -171.0), Vector2(196.0, -80.0), Vector2(226.0, 3.8), Vector2(219.0, 26.0),
			Vector2(161.0, 55.0), Vector2(51.0, 97.0), Vector2(39.4, 98.1), Vector2(-92.0, 83.0), Vector2(-256.6, 0.7),
		],
		"clic_ruine_front": [
			Vector2(-89.3, -104.3), Vector2(0.5, -128.1), Vector2(76.0, -109.0), Vector2(215.6, -13.6), Vector2(226.3, 3.0),
			Vector2(219.0, 26.0), Vector2(161.0, 55.0), Vector2(46.2, 98.8), Vector2(-92.0, 83.0), Vector2(-256.9, 0.6),
		],
		"feu_front": [
			Vector2(231, 189), Vector2(270, 203),
		],
		"clic_back": [
			Vector2(-193.0, -32.0), Vector2(-86.0, -193.6), Vector2(1.0, -177.0), Vector2(106.0, -141.0), Vector2(202.0, -93.0),
			Vector2(250.0, -53.2), Vector2(257.1, 0.9), Vector2(0.5, 129.2), Vector2(-164.7, 46.6), Vector2(-193.0, -19.0),
		],
		"clic_ruine_back": [
			Vector2(-193.0, -32.0), Vector2(-122.0, -91.0), Vector2(-31.0, -134.0), Vector2(-24.0, -134.0), Vector2(231.0, -31.0),
			Vector2(257.0, 0.0), Vector2(257.0, 1.0), Vector2(0.5, 129.2), Vector2(-164.7, 46.6), Vector2(-193.0, -19.0),
		],
		"feu_back": [
			Vector2(387, 267), Vector2(426, 281),
		],
	},
}

## Le port des pillards (#230) : les formes du chantier naval, à leurs couleurs
## (toit prune, bannière à tête de mort), en bois seulement ; même script, même
## zone de clic et mêmes foyers.
const TEX_ENEMY_FRONT: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/shipyard/enemy_shipyard_front.png"),
	preload("res://assets/civilizations/bretons/buildings/shipyard/enemy_shipyard_front_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/shipyard/enemy_shipyard_front_burning.png"),
	preload("res://assets/civilizations/bretons/buildings/shipyard/enemy_shipyard_front_ruin.png"),
]
const TEX_ENEMY_BACK: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/buildings/shipyard/enemy_shipyard_back.png"),
	preload("res://assets/civilizations/bretons/buildings/shipyard/enemy_shipyard_back_damaged.png"),
	preload("res://assets/civilizations/bretons/buildings/shipyard/enemy_shipyard_back_burning.png"),
	preload("res://assets/civilizations/bretons/buildings/shipyard/enemy_shipyard_back_ruin.png"),
]

## Le côté de l'emprise qui est dans l'eau : (1, 0), (0, 1), (-1, 0) ou
## (0, -1), en tuiles. À l'écran, (1, 0) regarde en bas à droite.
var side: Vector2i = Vector2i(0, 1)
## Le point d'eau du quai, et ceux où se rangent les bateaux.
var quay: Vector2 = Vector2.INF
var berths: Array[Vector2] = []
## La nourriture apportée ici par les pêcheurs et les barques.
var brought: int = 0

func _init(id: String = "port_peche") -> void:
	type_id = id

## Le quai sert : terminé et debout.
func is_open() -> bool:
	return built and not _ruined and not health.dead

func accepts(resource_type: int) -> bool:
	return is_open() and BuildingCatalog.depot_types(type_id).has(resource_type)

## Le pied du port, à terre, du côté opposé à l'eau : on y monte à bord, on y
## descend.
func gate() -> Vector2:
	var t: Vector2 = IsoUtils.screen_to_tile(position) - Vector2(side) * (get_footprint_tiles() / 2.0 + 0.4)
	var at: Vector2 = IsoUtils.tile_to_screen(t.x, t.y)
	var land: PathGrid = PathGrid.current
	if land == null:
		return at
	var c: Vector2i = land.nearest_free(PathGrid.cell_of(at))
	return PathGrid.cell_center(c) if c.x >= 0 else at

## Ses bateaux : ceux qui y sont nés, ou qui y sont rentrés en dernier.
func boats() -> Array[Boat]:
	var out: Array[Boat] = []
	if Marine.current != null:
		for b: Boat in Marine.current.boats:
			if is_instance_valid(b) and not b.is_dead() and b.home == self:
				out.append(b)
	return out

## Répare-t-il les bateaux à son quai ?
func repairs_boats() -> bool:
	return is_open() and bool(BuildingCatalog.sheet(type_id).get("repare_bateaux", false))

## Vu de devant : son ponton est du côté de la caméra.
func faces_camera() -> bool:
	return side.x > 0 or side.y > 0

## Le dessin est fait pour (1, 0) et (-1, 0) ; les deux autres côtés sont
## son image dans un miroir.
func is_mirrored() -> bool:
	return side.x == 0

func set_side(s: Vector2i) -> void:
	side = s
	if _sprite != null:
		_refresh_look()

func _look(key: String) -> Variant:
	return LOOKS[type_id].get(key + ("_front" if faces_camera() else "_back")) if LOOKS.has(type_id) else null

func _state_textures() -> Array[Texture2D]:
	if not is_own() and type_id == "chantier_naval":
		return TEX_ENEMY_FRONT if faces_camera() else TEX_ENEMY_BACK
	var out: Array[Texture2D] = []
	if LOOKS.has(type_id):
		out.assign(LOOKS[type_id][("front" if faces_camera() else "back") + ("_pierre" if build_material == "pierre" else "")])
	return out

func _sprite_scale() -> float:
	return 1.0

func _sprite_offset() -> Vector2:
	return LOOKS[type_id]["offset"] if LOOKS.has(type_id) else Vector2.ZERO

func _drawing_tiles() -> int:
	return int(LOOKS[type_id]["tuiles"]) if LOOKS.has(type_id) else super._drawing_tiles()

func _drawing_bar_height() -> float:
	return float(LOOKS[type_id]["barre"]) if LOOKS.has(type_id) else 0.0

func _fire_spots() -> Array[Vector2]:
	var out: Array[Vector2] = []
	if LOOKS.has(type_id):
		out.assign(_look("feu"))
	return out

func _drawing_hit_polygon() -> Array[Vector2]:
	var out: Array[Vector2] = []
	if LOOKS.has(type_id):
		out.assign(_look("clic_ruine" if _ruined else "clic"))
	return out

func _refresh_look() -> void:
	super._refresh_look()
	var flip: bool = built and is_mirrored() and not _state_textures().is_empty()
	_sprite.flip_h = flip
	_snow.flip_h = flip
	if flip:
		_sprite.offset.x = -_sprite.offset.x
		_snow.offset.x = _sprite.offset.x
	_flames.scale.x = -1.0 if flip else 1.0

func _hit_polygon() -> Array[Vector2]:
	var out: Array[Vector2] = super._hit_polygon()
	if is_mirrored() and not _drawing_hit_polygon().is_empty():
		out = out.duplicate()
		for i in out.size():
			out[i].x = -out[i].x
	return out

func to_dict() -> Dictionary:
	return {"apporte": brought}

func load_dict(d: Dictionary) -> void:
	brought = int(d.get("apporte", 0))
