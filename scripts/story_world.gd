extends RefCounted

class_name StoryWorld

## Le monde du mode Histoire (décision 113, #270) : plusieurs lieux, chacun sa
## carte et sa sauvegarde (SaveGame.place_path), et ce qui voyage avec Ewen.
## Un lieu où il n'est pas reste tel qu'il l'a laissé. Les lieux :
## resources/monde.cfg ; ce qu'il y a dans chacun : le fichier du lieu.

const PATH: String = "res://resources/monde.cfg"
## Là où l'histoire commence.
const HOME: String = "ville"

## Le lieu de la partie en cours.
static var here: String = HOME

static var _cfg: ConfigFile = null
static var _places: Dictionary = {}

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = _read(PATH)
	return _cfg

static func _read(path: String) -> ConfigFile:
	var c := ConfigFile.new()
	var err: Error = c.load(path)
	if err != OK:
		push_error("Lieu illisible (%s) : erreur %d" % [path, err])
	return c

static func ids() -> Array[String]:
	var out: Array[String] = []
	for id: Variant in cfg().get_value("monde", "lieux", [HOME]):
		out.append(str(id))
	return out

static func value(id: String, key: String, fallback: Variant) -> Variant:
	return cfg().get_value(id, key, fallback)

static func name_of(id: String) -> String:
	return str(value(id, "nom", id))

static func is_home() -> bool:
	return here == HOME

## Combien de personnes partent avec Ewen, au plus.
static func party_max() -> int:
	return int(value("monde", "compagnons", 7))

## Le voyage de toute l'armée (clé armee) : à l'aller, quand la quête y attend ;
## au retour, personne ne reste sur place. On ne choisit pas qui part.
static func all_aboard(to: String, quest: String) -> bool:
	return bool(value(here, "armee", false)) or (bool(value(to, "armee", false)) and quest != "" and place_of_quest(quest) == to)

## Un lieu n'est sur la carte qu'à partir de la quête qui en parle (clé des).
static func is_known(id: String, reached: int) -> bool:
	var from: String = str(value(id, "des", ""))
	return from == "" or reached >= (StoryVillage.cfg().get_value("general", "etapes", []) as Array).find(from)

## La carte, la ville et les réserves du lieu en cours.
static func place_cfg() -> ConfigFile:
	var file: String = str(value(here, "fichier", ""))
	if file == "":
		return StoryVillage.cfg()
	if not _places.has(here):
		_places[here] = _read(file)
	return _places[here]

static func map_value(key: String, fallback: Variant) -> Variant:
	return place_cfg().get_value("carte", key, fallback)

## La taille de sa carte (`usual` : celle du jeu).
static func map_size(usual: Vector2i) -> Vector2i:
	var t: Array = map_value("taille", [])
	return Vector2i(int(t[0]), int(t[1])) if t.size() == 2 else usual

## Le lieu où se joue cette quête.
static func place_of_quest(quest: String) -> String:
	return str(StoryVillage.cfg().get_value(quest, "lieu", HOME))

## Les toits d'ardoise, un même habillage pour tous les bâtiments du lieu.
static var _slate: ShaderMaterial = null

static func slate() -> ShaderMaterial:
	if _slate == null:
		_slate = ShaderMaterial.new()
		_slate.shader = load("res://scenes/world/slate_roof.gdshader")
	return _slate

# --- La vase ------------------------------------------------------------------------
## Une image d'un pixel par tuile, comme celle du tsunami (Tsunami._paint) :
## bleu = la boue, plus épaisse près de l'eau. null : pas de vase ici.
static func mud_texture(plan: MapGen) -> Texture2D:
	var wide: int = int(map_value("vase", 0))
	if wide <= 0 or plan == null:
		return null
	var img := Image.create(plan.width, plan.height, false, Image.FORMAT_RGB8)
	var shore: PackedByteArray = plan.shore_distances(wide)
	for y in plan.height:
		for x in plan.width:
			var t := Vector2i(x, y)
			var d: int = shore[plan.index(t)]
			if d > 0 and not plan.is_water(t):
				img.set_pixel(x, y, Color(0.0, 0.0, minf(1.0, 1.6 * (1.0 - float(d - 1) / wide))))
	return ImageTexture.create_from_image(img)
