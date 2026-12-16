extends RefCounted

class_name TreeSizes

## Les arbres (#126, #136) : chaque arbre a une taille (jeune, adulte, grand)
## et une espèce (chêne, sapin, pin parasol, bouleau, saule pleureur). Leurs
## hauteurs, leur bois, leurs parts de la carte et les dessins des espèces sont
## dans resources/arbres.cfg.

const PATH: String = "res://resources/arbres.cfg"
## Taille et espèce par défaut : celles des arbres posés sans tirage (tests).
const DEFAULT: String = "jeune"
const DEFAULT_SPECIES: String = "chene"
## Hauteur dessinée du chêne dans tree.png, en pixels du dessin (du pied au
## sommet du feuillage).
const DRAWN_HEIGHT: float = 97.0
## Suffixe des dessins d'une espèce, pour chaque aspect (ResourceNode.Look).
const LOOK_SUFFIX: Array[String] = ["", "_autumn", "_winter"]
## Opacité minimale d'un pixel pour la zone de clic (l'ombre au sol est
## translucide : elle ne compte pas).
const HIT_ALPHA: float = 0.99

static var _cfg: ConfigFile = null
static var _textures: Dictionary = {}
static var _hit_shapes: Dictionary = {}

static func cfg() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		var err: Error = _cfg.load(PATH)
		if err != OK:
			push_error("Arbres illisibles (%s) : erreur %d" % [PATH, err])
	return _cfg

# --- Tailles -----------------------------------------------------------------
## Les tailles, de la plus petite à la plus grande.
static func ids() -> Array[String]:
	return _list("tailles", DEFAULT)

## Nom affiché d'un arbre de cette taille et de cette espèce (« Jeune
## sapin », « Saule pleureur », « Grand chêne »).
static func display_name(id: String, species: String = DEFAULT_SPECIES) -> String:
	var sp: String = species_name(species)
	var text: String = str(cfg().get_value(id, "nom", "{Espece}"))
	return text.replace("{Espece}", sp.left(1).to_upper() + sp.substr(1)).replace("{espece}", sp)

## Hauteur de l'arbre, en mètres.
static func height(id: String) -> float:
	return float(cfg().get_value(id, "hauteur", 7.0))

## Le bois qu'il donne.
static func wood(id: String) -> int:
	return int(cfg().get_value(id, "bois", 50))

static func share(id: String) -> float:
	return float(cfg().get_value(id, "part", 0.0))

## Une taille tirée au hasard selon les parts.
static func pick(rng: RandomNumberGenerator) -> String:
	return _pick(ids(), rng)

# --- Espèces -----------------------------------------------------------------
static func species_ids() -> Array[String]:
	return _list("especes", DEFAULT_SPECIES)

## Nom de l'espèce, en minuscules (« pin parasol »).
static func species_name(species: String) -> String:
	return str(cfg().get_value(species, "nom", "arbre"))

static func species_share(species: String) -> float:
	return float(cfg().get_value(species, "part", 0.0))

## Une espèce tirée au hasard selon les parts.
static func pick_species(rng: RandomNumberGenerator) -> String:
	return _pick(species_ids(), rng)

## Vrai pour le chêne : son dessin d'origine (tree.png) a ses étapes de coupe
## dessinées. Les autres espèces penchent et tombent par le jeu.
static func has_drawn_stages(species: String) -> bool:
	return str(cfg().get_value(species, "dessin", "")) == ""

## Le dessin de l'espèce dans cet aspect (vert, automne, hiver) ; null pour
## le chêne (ResourceNode.WOOD_LOOKS).
static func texture(species: String, look: int) -> Texture2D:
	if has_drawn_stages(species):
		return null
	var path: String = "res://assets/shared/resources/tree_%s%s.png" % [
		cfg().get_value(species, "dessin"), LOOK_SUFFIX[clampi(look, 0, LOOK_SUFFIX.size() - 1)]]
	if not _textures.has(path):
		_textures[path] = load(path)
	return _textures[path]

## Hauteur de l'arbre dans son dessin, en pixels du dessin.
static func drawn_height(species: String) -> float:
	return float(cfg().get_value(species, "hauteur_dessin", DRAWN_HEIGHT))

## Pied du tronc dans le dessin de l'espèce, en pixels.
static func foot(species: String) -> Vector2:
	return cfg().get_value(species, "pied", Vector2.ZERO)

## Décalage du dessin (centré) qui pose le pied du tronc sur le nœud.
static func sprite_offset(species: String) -> Vector2:
	var tex: Texture2D = texture(species, 0)
	return tex.get_size() / 2.0 - foot(species) if tex != null else Vector2.ZERO

## Taille de la souche, par rapport à celle du chêne.
static func stump_factor(species: String) -> float:
	return float(cfg().get_value(species, "souche", 1.0))

## Échelle du dessin pour que l'arbre ait sa hauteur réelle à l'écran.
static func sprite_scale(id: String, species: String = DEFAULT_SPECIES) -> float:
	return Echelle.height_px(height(id)) / drawn_height(species)

## Zone de clic de l'espèce, en pixels du dessin depuis le pied : l'enveloppe
## de ses pixels opaques, dans les trois aspects. Calculée une fois, sur les
## dessins eux-mêmes : elle suit toute retouche.
static func hit_shape(species: String) -> PackedVector2Array:
	if _hit_shapes.has(species):
		return _hit_shapes[species]
	var points := PackedVector2Array()
	for look: int in LOOK_SUFFIX.size():
		var tex: Texture2D = texture(species, look)
		if tex == null:
			continue
		var img: Image = tex.get_image()
		if img.is_compressed():
			img.decompress()
		var bits := BitMap.new()
		bits.create_from_image_alpha(img, HIT_ALPHA)
		var f: Vector2 = foot(species)
		for poly: PackedVector2Array in bits.opaque_to_polygons(Rect2i(Vector2i.ZERO, img.get_size()), 1.0):
			for p: Vector2 in poly:
				points.append(p - f)
	# le contour simplifié coupe parfois un coin de pixel : on l'élargit d'un
	# pixel et demi
	var hull: PackedVector2Array = Geometry2D.offset_polygon(Geometry2D.convex_hull(points), 1.5)[0]
	_hit_shapes[species] = hull
	return hull

# --- Outils ------------------------------------------------------------------
static func _list(section: String, fallback: String) -> Array[String]:
	var out: Array[String] = []
	for id: Variant in cfg().get_value(section, "ordre", [fallback]):
		out.append(str(id))
	return out

static func _pick(list: Array[String], rng: RandomNumberGenerator) -> String:
	var total: float = 0.0
	for id: String in list:
		total += float(cfg().get_value(id, "part", 0.0))
	var roll: float = rng.randf() * total
	for id: String in list:
		roll -= float(cfg().get_value(id, "part", 0.0))
		if roll < 0.0:
			return id
	return list[-1]
