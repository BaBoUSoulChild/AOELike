extends RefCounted

class_name TreeSizes

## Les arbres (#126, #136) : chaque arbre a une taille (jeune, adulte, grand)
## et une espèce (chêne, sapin, pin parasol, bouleau, saule pleureur, érable
## roux). Leurs
## hauteurs, leur bois, leurs parts de la carte et les dessins des espèces sont
## dans resources/arbres.cfg.

const PATH: String = "res://resources/arbres.cfg"
## Taille et espèce par défaut : celles des arbres posés sans tirage (tests).
const DEFAULT: String = "jeune"
const DEFAULT_SPECIES: String = "chene"
## Hauteur dessinée de l'ancien chêne (tree.png, avant le nouveau style), en
## pixels du dessin : la mesure de look_scale (secousse, oiseau posé).
const DRAWN_HEIGHT: float = 97.0
## Nouveau style (tools/pixel-art/make_trees_v2.py) : une image par espèce,
## par taille et par saison, dessinée à sa taille d'affichage (échelle 1).
## Le pied du tronc est au milieu de la largeur, FOOT_BOTTOM pixels au-dessus
## du bas de l'image ; le sommet est TOP_MARGIN pixels sous le haut.
const FOOT_BOTTOM: int = 10
const TOP_MARGIN: int = 2
## Suffixe des dessins d'une espèce, pour chaque aspect (ResourceNode.Look).
const LOOK_SUFFIX: Array[String] = ["", "_autumn", "_winter", "_spring"]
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

## Le dessin de l'espèce à cette taille, dans cet aspect (vert, automne,
## hiver). Au nouveau style, toutes les espèces penchent et tombent par le
## jeu (rotation autour du pied).
static func texture(species: String, look: int, size: String = DEFAULT) -> Texture2D:
	return _load("res://assets/shared/resources/tree_%s_%s%s.png" % [
		cfg().get_value(species, "dessin", species), size, LOOK_SUFFIX[clampi(look, 0, LOOK_SUFFIX.size() - 1)]])

## La souche de l'espèce à cette taille.
static func stump_texture(species: String, size: String = DEFAULT) -> Texture2D:
	return _load("res://assets/shared/resources/tree_%s_%s_stump.png" % [
		cfg().get_value(species, "dessin", species), size])

static func _load(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path)
	return _textures[path]

## Hauteur de l'arbre dans son dessin, du pied au sommet, en pixels du dessin.
static func drawn_height(species: String, size: String = DEFAULT) -> float:
	return texture(species, 0, size).get_height() - FOOT_BOTTOM - TOP_MARGIN

## Pied du tronc dans un dessin d'arbre (ou de souche), en pixels.
static func foot_of(tex: Texture2D) -> Vector2:
	return Vector2(tex.get_width() / 2.0, tex.get_height() - FOOT_BOTTOM)

static func foot(species: String, size: String = DEFAULT) -> Vector2:
	return foot_of(texture(species, 0, size))

## Décalage d'un dessin (centré) qui pose le pied du tronc sur le nœud.
static func offset_of(tex: Texture2D) -> Vector2:
	return tex.get_size() / 2.0 - foot_of(tex)

static func sprite_offset(species: String, size: String = DEFAULT) -> Vector2:
	return offset_of(texture(species, 0, size))

## Échelle du dessin pour que l'arbre ait sa hauteur réelle à l'écran : 1
## tant que les dessins suivent les hauteurs de ce fichier (sinon relancer
## make_trees_v2.py).
static func sprite_scale(id: String, species: String = DEFAULT_SPECIES) -> float:
	return Echelle.height_px(height(id)) / drawn_height(species, id)

## Zone de clic de l'espèce, en pixels du dessin depuis le pied : l'enveloppe
## de ses pixels opaques, dans les trois aspects. Calculée une fois, sur les
## dessins eux-mêmes : elle suit toute retouche.
static func hit_shape(species: String, size: String = DEFAULT) -> PackedVector2Array:
	var key: String = species + "/" + size
	if _hit_shapes.has(key):
		return _hit_shapes[key]
	var points := PackedVector2Array()
	for look: int in LOOK_SUFFIX.size():
		var tex: Texture2D = texture(species, look, size)
		var img: Image = tex.get_image()
		if img.is_compressed():
			img.decompress()
		var bits := BitMap.new()
		bits.create_from_image_alpha(img, HIT_ALPHA)
		var f: Vector2 = foot_of(tex)
		for poly: PackedVector2Array in bits.opaque_to_polygons(Rect2i(Vector2i.ZERO, img.get_size()), 1.0):
			for p: Vector2 in poly:
				points.append(p - f)
	# le contour simplifié coupe parfois un coin de pixel : on l'élargit d'un
	# pixel et demi
	var hull: PackedVector2Array = Geometry2D.offset_polygon(Geometry2D.convex_hull(points), 1.5)[0]
	_hit_shapes[key] = hull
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
