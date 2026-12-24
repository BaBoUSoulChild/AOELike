extends Node2D

class_name ResourceNode

## Bois, or, nourriture (une carcasse d'animal, #52, ou un buisson de
## baies, #103) et pierre (une carrière, #70).
enum Type { WOOD, GOLD, FOOD, STONE, METAL }

signal depleted(node: ResourceNode)

## Groupe des ressources encore exploitables : les villageois y cherchent une
## voisine du même type quand la leur est épuisée (#102).
const GROUP: StringName = &"resources"

var resource_type: Type = Type.WOOD
var quantity: int = 50
var _is_depleted: bool = false

const SPRITE_SCALE: float = 0.72
## À l'échelle (#127) : les rochers d'or et de pierre font 2,5 m de haut, les
## buissons de baies 1,2 m. Leurs dessins (et leurs zones de clic, calculées à
## SPRITE_SCALE) sont agrandis d'autant.
## Nouveau style : les dessins sont faits à leur taille d'affichage
## (tools/pixel-art/make_resources_v2.py), donc SPRITE_SCALE × ROCK_SCALE et
## SPRITE_SCALE × BUSH_SCALE valent 1 : montrés pixel pour pixel.
const ROCK_SCALE: float = 1.0 / SPRITE_SCALE
## Le rocher grandit autour de son centre (celui de sa zone de clic) : il
## reste posé au milieu de sa tuile.
const ROCK_CENTER: Vector2 = Vector2(-4.0, 10.0)
const BUSH_SCALE: float = 1.0 / SPRITE_SCALE

const TEX_GOLD: Texture2D = preload("res://assets/shared/resources/gold_rock.png")
const TEX_GOLD_EMPTY: Texture2D = preload("res://assets/shared/resources/gold_rock_empty.png")
## Le métal céleste (#77) : laissé par une météorite au fond de son cratère ;
## il se récolte comme l'or (tools/pixel-art/make_celestial_metal.py).
const TEX_METAL: Texture2D = preload("res://assets/shared/resources/celestial_metal.png")
const TEX_METAL_EMPTY: Texture2D = preload("res://assets/shared/resources/celestial_metal_empty.png")
const OFFSET_GOLD: Vector2 = Vector2(2.0, 5.0)
## La carrière de pierre (#70) : le rocher d'or retaillé dans le granit
## (tools/pixel-art/make_stone.py), même taille, même ancrage, même zone de clic.
const TEX_STONE: Texture2D = preload("res://assets/shared/resources/stone_rock.png")
const TEX_STONE_EMPTY: Texture2D = preload("res://assets/shared/resources/stone_rock_empty.png")
const OFFSET_STONE: Vector2 = Vector2(2.0, 5.0)

## Étapes de coupe de l'arbre (#44) : entaillé dès le premier coup de hache
## (sous 90 % de son bois), penché sous la moitié (#104). Au nouveau style,
## chaque espèce a un dessin par taille et par saison
## (tools/pixel-art/make_trees_v2.py) : l'arbre entaillé garde son dessin,
## penché il tourne un peu autour de son pied ; au dernier coup, il tombe
## tout entier depuis son pied et laisse sa souche.
const CUT_NOTCHED_BELOW: float = 0.9
const CUT_LEANING_BELOW: float = 0.5
## Une petite secousse à chaque coup de hache, au moment de l'impact (la
## troisième image du coup, Villager.ATTACK_TIMES).
const SHAKE_DELAY: float = 0.06
const SHAKE_PIXELS: float = 3.0
const SHAKE_TIME: float = 0.3
## L'arbre selon la saison (#72) : vert, feuilles d'automne, nu en hiver.
## La souche ne change pas.
## L'aspect d'un arbre selon la saison (#72) : vert (été), roux, nu, et en
## fleurs ou en vert tendre au printemps (SPRING).
enum Look { GREEN, AUTUMN, BARE, SPRING }
const FALL_ANGLE: float = 1.35
const FALL_TIME: float = 0.8
const FALL_FADE: float = 0.3
const LEAN_ANGLE: float = 0.07

## Zones de clic du sprite : enveloppe convexe des pixels opaques, en
## coordonnées locales du nœud (échelle et décalage déjà appliqués).
## Générées par tools/hit_shapes.py ; à régénérer si le PNG, SPRITE_SCALE
## ou les décalages changent (le test des zones de clic le vérifie).
const HIT_GOLD: Array[Vector2] = [Vector2(-41.8, 5.8), Vector2(-36.0, -1.4), Vector2(-16.6, -19.4), Vector2(-7.2, -22.3), Vector2(9.4, -21.6), Vector2(15.1, -18.7), Vector2(42.5, 5.8), Vector2(44.6, 11.5), Vector2(43.2, 19.4), Vector2(37.4, 25.2), Vector2(20.2, 33.8), Vector2(-28.1, 31.0), Vector2(-36.0, 25.9), Vector2(-41.8, 13.7)]

## Buisson de baies (#103) : de la nourriture sûre, près de la Maison commune.
## Plein, puis cueilli (il reste sur place, comme une souche). Dessins tirés
## par tools/pixel-art/make_berry_bush.py.
const TEX_BERRY: Texture2D = preload("res://assets/shared/resources/berry_bush.png")
const TEX_BERRY_EMPTY: Texture2D = preload("res://assets/shared/resources/berry_bush_empty.png")
## En hiver, le buisson est nu : des rameaux, avec quelques baies s'il en
## reste (tools/pixel-art/make_resources_v2.py).
const TEX_BERRY_WINTER: Texture2D = preload("res://assets/shared/resources/berry_bush_winter.png")
const TEX_BERRY_WINTER_EMPTY: Texture2D = preload("res://assets/shared/resources/berry_bush_winter_empty.png")
## La neige de l'hiver (tools/pixel-art/make_snow_caps.py) : une couche posée
## sur le dessin, de même taille, pour chaque dessin qui peut s'enneiger.
const SNOW_LAYERS: Dictionary = {
	"gold_rock": preload("res://assets/shared/resources/gold_rock_snow.png"),
	"gold_rock_empty": preload("res://assets/shared/resources/gold_rock_empty_snow.png"),
	"stone_rock": preload("res://assets/shared/resources/stone_rock_snow.png"),
	"stone_rock_empty": preload("res://assets/shared/resources/stone_rock_empty_snow.png"),
	"berry_bush_winter": preload("res://assets/shared/resources/berry_bush_winter_snow.png"),
	"berry_bush_winter_empty": preload("res://assets/shared/resources/berry_bush_winter_empty_snow.png"),
}
## Un seul matériau pour toute la neige du décor (rochers, buissons, grotte) :
## set_snow() la fait apparaître ou fondre partout d'un coup.
static var SNOW_MATERIAL: ShaderMaterial = null

static func snow_material() -> ShaderMaterial:
	if SNOW_MATERIAL == null:
		var shader := Shader.new()
		shader.code = "shader_type canvas_item;\nuniform float amount = 0.0;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tCOLOR = vec4(c.rgb, c.a * amount);\n}\n"
		SNOW_MATERIAL = ShaderMaterial.new()
		SNOW_MATERIAL.shader = shader
	return SNOW_MATERIAL

## La neige du décor, de 0 (aucune) à 1 (tout enneigé).
static func set_snow(amount: float) -> void:
	snow_material().set_shader_parameter("amount", clampf(amount, 0.0, 1.0))

static func snow_amount() -> float:
	return float(snow_material().get_shader_parameter("amount")) if SNOW_MATERIAL != null else 0.0

## La couche de neige d'un dessin, ou null s'il n'en a pas.
static func snow_layer(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	return SNOW_LAYERS.get(tex.resource_path.get_file().get_basename(), null)
const OFFSET_BERRY: Vector2 = Vector2(0.0, -14.0)
const HIT_BERRY: Array[Vector2] = [Vector2(-14.4, -14.4), Vector2(-7.9, -22.3), Vector2(-2.2, -23.0), Vector2(11.5, -15.8), Vector2(15.1, -9.4), Vector2(14.4, -3.6), Vector2(11.5, -0.7), Vector2(2.9, 3.6), Vector2(-3.6, 3.6), Vector2(-13.0, 1.4), Vector2(-16.6, -2.2), Vector2(-17.3, -4.3)]
## Ce qu'il donne (comme dans Age of Empires II, provisoire).
const BERRY_FOOD: int = 125
## Ce que porte un villageois qui en revient : un panier, pas un jambon.
const CARRY_BERRIES: StringName = &"baies"

## Zone de clic d'une carcasse (#52) : un ovale autour du corps couché.
const HIT_FOOD: Array[Vector2] = [Vector2(22.0, -7.0), Vector2(15.6, 2.2), Vector2(0.0, 6.0), Vector2(-15.6, 2.2), Vector2(-22.0, -7.0), Vector2(-15.6, -16.2), Vector2(0.0, -20.0), Vector2(15.6, -16.2)]
## Une carcasse est entamée sous la moitié de sa nourriture : son dessin change.
const EATEN_BELOW: float = 0.5

## Carcasse (#52) : ses dessins (pleine, puis entamée), retournés ou non,
## avec le cadrage de l'animal mort. Elle disparaît quand elle est vide.
var food_textures: Array[Texture2D] = []
var food_flip: bool = false
var food_offset: Vector2 = Vector2.ZERO
var food_scale: float = SPRITE_SCALE
## Vrai pour un buisson de baies (#103), faux pour une carcasse.
var berries: bool = false
## Un banc de poissons (#224) : la classe Shoal, dans l'eau.
var fish: bool = false
## Un tas de débris (#74) : ce que la faille du séisme a rejeté sur ses bords
## (rondins, pierres, or). Bas, il se traverse ; vide, il disparaît.
var debris: bool = false
const TEX_DEBRIS: Dictionary = {
	Type.WOOD: preload("res://assets/shared/resources/debris_wood.png"),
	Type.STONE: preload("res://assets/shared/resources/debris_stone.png"),
	Type.GOLD: preload("res://assets/shared/resources/debris_gold.png"),
	Type.METAL: preload("res://assets/shared/resources/debris_metal.png"),
	# les poissons échoués du tsunami (#76, make_fish.py)
	Type.FOOD: preload("res://assets/shared/resources/debris_fish.png"),
}
## Vrai pour un tas de coquillages (#286) : un tas de débris de nourriture,
## avec son dessin à lui (tools/pixel-art/make_shells.py).
var shells: bool = false
const TEX_SHELLS: Texture2D = preload("res://assets/shared/resources/debris_shells.png")
## Le dessin (tools/pixel-art/make_debris_v2.py, 84 × 56) posé sur sa tuile.
const OFFSET_DEBRIS: Vector2 = Vector2(0.0, -10.0)
const HIT_DEBRIS: Array[Vector2] = [Vector2(-36.0, -8.0), Vector2(-20.0, -24.0), Vector2(20.0, -24.0),
	Vector2(38.0, -6.0), Vector2(26.0, 10.0), Vector2(-26.0, 10.0)]
## Le champ d'une ferme (#71) : la ferme le dessine ; épuisé, il reste en
## chaume jusqu'à ce qu'on le ressème.
var farm: Node2D = null
## La saison (#71) : faux quand rien ne pousse (l'hiver tempéré) ; la
## cueillette des baies, multipliée (plus abondantes l'été). Le jeu les règle
## à chaque saison.
static var crops_grow: bool = true
static var berry_factor: float = 1.0
var _initial: int = 0

var _sprite: Sprite2D = null
## Taille de l'arbre (#126) : jeune, adulte ou grand (resources/arbres.cfg).
## Sa hauteur à l'écran suit sa hauteur réelle.
var tree_size: String = TreeSizes.DEFAULT
## Son espèce (#136) : chêne, sapin, pin parasol, bouleau, saule pleureur,
## érable roux.
var tree_species: String = TreeSizes.DEFAULT_SPECIES
## L'aspect de l'arbre en ce moment (Look).
var look: int = Look.GREEN
## Son tour au changement de saison (0 à 1) : les arbres ne changent pas
## tous en même temps (Climate.tree_look_at).
var season_turn: float = 0.0
var _shake_tween: Tween = null
## Le haut de l'arbre qui tombe (#44), le temps de sa chute.
var _falling: Sprite2D = null

## Places de récolte : les récolteurs se répartissent tout autour, sur une
## ellipse assez large pour que deux places voisines soient à plus d'un corps
## l'une de l'autre (voir Unit.PERSONAL_SPACE).
const SLOT_COUNT: int = 8
const SLOT_RADIUS: Vector2 = Vector2(56.0, 28.0)
## Autour d'un buisson : à portée de main, sans faire un pas à chaque baie (22/12).
const BUSH_SLOT_RADIUS: Vector2 = Vector2(38.0, 24.0)
## Autour d'une carcasse, à portée de couteau : un lapin est tout petit (son
## dessin fait moins de SMALL_CARCASS pixels de large), on s'en approche plus.
const CARCASS_SLOT_RADIUS: Vector2 = Vector2(36.0, 22.0)
const SMALL_CARCASS_SLOT_RADIUS: Vector2 = Vector2(24.0, 16.0)
const SMALL_CARCASS: int = 32
## Autour d'un rocher : SLOT_RADIUS × ROCK_SCALE × ROCK_SLOT_FACTOR.
const ROCK_SLOT_FACTOR: float = 1.22
var _slot_owners: Array = []

## L'index spatial des ressources de la partie en cours (#130) : chaque
## ressource s'y range en entrant dans la scène et s'en retire en la
## quittant. Les recherches de voisinage (la plus proche, celles à l'écran)
## ne parcourent plus toute la carte.
static var index: SpatialGrid = null
## Prévenu quand une ressource entre dans la scène ou la quitte (la grille de
## la recherche de chemin, #131).
static var on_enter: Callable = Callable()
static var on_exit: Callable = Callable()

func _enter_tree() -> void:
	if index != null:
		index.add(self)
		# une ressource déplacée (les tests le font) change de case
		set_notify_transform(true)
	if on_enter.is_valid():
		on_enter.call(self)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and index != null and is_inside_tree():
		index.update(self)

func _exit_tree() -> void:
	if index != null:
		index.remove(self)
	if on_exit.is_valid():
		on_exit.call(self)

func _ready() -> void:
	add_to_group(GROUP)
	_initial = quantity
	# jamais tout au début : au premier jour de la saison, tous sont encore
	# comme avant (un arbre à 0 changeait dès la première seconde)
	season_turn = 0.02 + 0.98 * float(absi(hash(position)) % 1000) / 1000.0
	_build_visual()

func _build_visual() -> void:
	_sprite = Sprite2D.new()
	_sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)
	if debris:
		_sprite.texture = TEX_SHELLS if shells else TEX_DEBRIS.get(resource_type, null)
		_sprite.offset = OFFSET_DEBRIS
		_sprite.scale = Vector2.ONE
		add_child(_sprite)
		return
	match resource_type:
		Type.WOOD:
			_sprite.texture = wood_texture(0)
			_sprite.offset = wood_offset(tree_species, tree_size)
			_sprite.scale = Vector2(wood_scale(), wood_scale())
		Type.GOLD, Type.METAL:
			_sprite.texture = TEX_METAL if resource_type == Type.METAL else TEX_GOLD
			_sprite.offset = OFFSET_GOLD
			_sprite.scale = Vector2.ONE * SPRITE_SCALE * ROCK_SCALE
			_sprite.position = ROCK_CENTER * (1.0 - ROCK_SCALE)
		Type.STONE:
			_sprite.texture = TEX_STONE
			_sprite.offset = OFFSET_STONE
			_sprite.scale = Vector2.ONE * SPRITE_SCALE * ROCK_SCALE
			_sprite.position = ROCK_CENTER * (1.0 - ROCK_SCALE)
		Type.FOOD when farm != null:
			_sprite.visible = false
		Type.FOOD when berries:
			_sprite.texture = TEX_BERRY
			_sprite.offset = OFFSET_BERRY
			_sprite.scale = Vector2.ONE * SPRITE_SCALE * BUSH_SCALE
		Type.FOOD:
			_sprite.texture = food_textures[0] if not food_textures.is_empty() else null
			_sprite.offset = food_offset
			_sprite.scale = Vector2(food_scale, food_scale)
			_sprite.flip_h = food_flip
			_sprite.modulate = Unit.CORPSE_TINT  # la teinte du corps qu'elle remplace
	add_child(_sprite)
	if resource_type in [Type.GOLD, Type.STONE, Type.METAL] or (resource_type == Type.FOOD and berries and farm == null):
		_snow = Sprite2D.new()
		_snow.name = "Neige"
		_snow.material = snow_material()
		_sprite.add_child(_snow)
		_sync_snow()

var _snow: Sprite2D = null

## La couche de neige suit le dessin (plein, vide, buisson d'hiver).
func _sync_snow() -> void:
	if _snow == null:
		return
	_snow.texture = snow_layer(_sprite.texture)
	_snow.offset = _sprite.offset
	_snow.centered = _sprite.centered

## La texture du buisson de baies selon la saison et ce qu'il lui reste.
func berry_texture() -> Texture2D:
	if look == Look.BARE:
		return TEX_BERRY_WINTER_EMPTY if _is_depleted else TEX_BERRY_WINTER
	return TEX_BERRY_EMPTY if _is_depleted else TEX_BERRY

## Échelle du dessin de l'arbre : sa hauteur réelle à l'écran (#126).
func wood_scale() -> float:
	return TreeSizes.sprite_scale(tree_size, tree_species)

## Décalage du dessin de l'arbre : son pied sur le nœud.
static func wood_offset(species: String, size: String = TreeSizes.DEFAULT) -> Vector2:
	return TreeSizes.sprite_offset(species, size)

## Agrandissement par rapport au dessin d'avant le sprint 14 (zones de clic,
## chute, secousse, l'oiseau posé) : la hauteur de l'arbre, ROCK_SCALE pour
## un rocher, BUSH_SCALE pour un buisson ; 1 pour une carcasse ou un champ.
func look_scale() -> float:
	if debris:
		return 1.0
	match resource_type:
		Type.WOOD:
			return Echelle.height_px(TreeSizes.height(tree_size)) / (TreeSizes.DRAWN_HEIGHT * SPRITE_SCALE)
		Type.GOLD, Type.STONE, Type.METAL:
			return ROCK_SCALE
	return BUSH_SCALE if berries and farm == null else 1.0

## Nom de l'arbre (« Jeune sapin », « Grand chêne »).
func tree_name() -> String:
	return TreeSizes.display_name(tree_size, tree_species)

## Rectangle du dessin en coordonnées locales, avant que le nœud existe :
## sert à placer les ressources en début de partie.
static func sprite_rect(type: Type, bush: bool = false, size: String = TreeSizes.DEFAULT,
		species: String = TreeSizes.DEFAULT_SPECIES) -> Rect2:
	if type == Type.FOOD and bush:
		var s: Vector2 = TEX_BERRY.get_size()
		var kb: float = SPRITE_SCALE * BUSH_SCALE
		return Rect2((OFFSET_BERRY - s / 2.0) * kb, s * kb)
	if type == Type.FOOD:
		return Rect2(-24.0, -24.0, 48.0, 32.0)  # jamais placée en début de partie
	if type == Type.WOOD:
		var wt: Texture2D = TreeSizes.texture(species, Look.GREEN, size)
		var k: float = TreeSizes.sprite_scale(size, species)
		return Rect2((wood_offset(species, size) - wt.get_size() / 2.0) * k, wt.get_size() * k)
	var tex: Texture2D = {Type.GOLD: TEX_GOLD, Type.STONE: TEX_STONE, Type.METAL: TEX_METAL}[type]
	var offset: Vector2 = {Type.GOLD: OFFSET_GOLD, Type.STONE: OFFSET_STONE, Type.METAL: OFFSET_GOLD}[type]
	var px: Vector2 = tex.get_size()
	var kr: float = SPRITE_SCALE * ROCK_SCALE
	return Rect2((offset - px / 2.0) * kr + ROCK_CENTER * (1.0 - ROCK_SCALE), px * kr)

func collect(amount: int) -> int:
	if _is_depleted:
		return 0
	if farm != null and not crops_grow:
		return 0  # rien ne pousse en hiver (#71)
	var asked: int = amount
	if farm != null and amount > 0:
		amount = maxi(1, roundi(float(amount) * Farm.harvest_share()))
	if berries and amount > 0:
		amount = maxi(1, roundi(float(amount) * berry_factor))
	var taken: int = mini(amount, quantity)
	quantity -= taken
	if farm != null:
		# le limon d'un tsunami (#285) : plus de récolte, sans vider le champ
		taken += (farm as Farm).silt_extra(taken, asked - taken)
	if is_tree() and taken > 0:
		_show_cut_stage()
	if resource_type == Type.FOOD and food_textures.size() > 1 \
			and quantity < _initial * EATEN_BELOW:
		_sprite.texture = food_textures[1]  # entamée
	if quantity <= 0:
		_is_depleted = true
		remove_from_group(GROUP)
		if debris:
			# un tas ramassé disparaît
			emit_signal("depleted", self)
			queue_free()
			return taken
		if farm != null:
			# un champ moissonné reste en chaume, à ressemer (#71)
			emit_signal("depleted", self)
			return taken
		if resource_type == Type.FOOD and berries:
			# un buisson cueilli reste là, dégarni
			_sprite.texture = berry_texture()
			_sync_snow()
			emit_signal("depleted", self)
			return taken
		if resource_type == Type.FOOD:
			# une carcasse vide disparaît
			emit_signal("depleted", self)
			queue_free()
			return taken
		# souche / mine vide à la place du grisage ; mêmes dimensions et ancrage
		if resource_type == Type.WOOD:
			_fall()
			_show_stump()
		else:
			_sprite.texture = {Type.GOLD: TEX_GOLD_EMPTY, Type.STONE: TEX_STONE_EMPTY, Type.METAL: TEX_METAL_EMPTY}[resource_type]
			_sync_snow()
		emit_signal("depleted", self)
	return taken

## Ce que porte un villageois qui en revient (clé de Human.carry_textures) :
## le type de ressource, CARRY_BERRIES, ou le panier du pêcheur pour ce que
## la mer a laissé sur la plage.
func carry_look() -> Variant:
	if is_beached():
		return Shoal.CARRY_FISH
	return CARRY_BERRIES if berries or farm != null else int(resource_type)

## Étape de coupe de l'arbre (#44) : 0 intact, 1 entaillé, 2 penché, 3 souche.
func cut_stage() -> int:
	if _is_depleted:
		return 3
	if knocked:
		return 2
	var left: float = float(quantity) / float(maxi(1, _initial))
	if left <= CUT_LEANING_BELOW:
		return 2
	if left <= CUT_NOTCHED_BELOW:
		return 1
	return 0

## Le dessin de l'étape en cours, et la secousse du coup de hache.
func _show_cut_stage() -> void:
	if _sprite == null or not is_tree():
		return
	if cut_stage() < 3:
		_sprite.texture = wood_texture(cut_stage())
		_sprite.rotation = LEAN_ANGLE if cut_stage() == 2 else 0.0
	if _shake_tween != null:
		_shake_tween.kill()
	_sprite.position.x = 0.0
	if cut_stage() == 3:
		return  # le dernier coup le fait tomber, sans secousse
	var step: float = SHAKE_TIME / 4.0
	_shake_tween = create_tween()
	_shake_tween.tween_interval(SHAKE_DELAY)
	_shake_tween.tween_property(_sprite, "position:x", SHAKE_PIXELS * look_scale(), step)
	_shake_tween.tween_property(_sprite, "position:x", -SHAKE_PIXELS * look_scale(), step * 1.5)
	_shake_tween.tween_property(_sprite, "position:x", 0.0, step * 1.5)

## Le dessin de l'arbre dans l'aspect de la saison. Une espèce a un seul
## dessin par taille et par saison : l'étape de coupe (0 à 3) ne le change
## pas, le jeu le fait pencher.
func wood_texture(_stage: int = 0) -> Texture2D:
	return TreeSizes.texture(tree_species, look, tree_size)

## La souche de l'espèce, à sa taille, posée au pied, à l'échelle 1.
func _show_stump() -> void:
	var tex: Texture2D = TreeSizes.stump_texture(tree_species, tree_size)
	_sprite.texture = tex
	_sprite.rotation = 0.0
	_sprite.offset = TreeSizes.offset_of(tex)
	_sprite.scale = Vector2.ONE

## Change l'aspect de l'arbre (#72). Une souche reste une souche.
func set_look(value: int) -> void:
	if value == look or debris:
		return
	if resource_type == Type.FOOD and berries and farm == null:
		# le buisson de baies : nu en hiver, feuillu le reste de l'année
		look = value
		if _sprite != null:
			_sprite.texture = berry_texture()
			_sync_snow()
		return
	if resource_type != Type.WOOD:
		return
	look = value
	if _sprite != null and not _is_depleted:
		_sprite.texture = wood_texture(cut_stage())

## Le vent dans le feuillage (#51) : l'arbre penche un peu, depuis son pied.
func sway(amount: float) -> void:
	if _sprite != null and is_tree() and not _is_depleted:
		_sprite.skew = amount

func get_sway() -> float:
	return _sprite.skew if _sprite != null else 0.0

## Vrai pendant la petite secousse d'un coup de hache.
func is_shaking() -> bool:
	return _shake_tween != null and _shake_tween.is_running()

## La chute (#44) : l'arbre tombe tout entier depuis son pied, de plus en
## plus vite, et s'efface ; la souche est déjà là.
func _fall() -> void:
	if _sprite == null:
		return
	_falling = Sprite2D.new()
	_falling.texture = wood_texture(3)
	_falling.scale = Vector2(wood_scale(), wood_scale())
	# tout l'arbre bascule depuis son pied, déjà penché
	_falling.offset = wood_offset(tree_species, tree_size)
	_falling.rotation = LEAN_ANGLE
	add_child(_falling)
	var tw: Tween = create_tween()
	tw.tween_property(_falling, "rotation", FALL_ANGLE, FALL_TIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_falling, "modulate:a", 0.0, FALL_FADE).set_delay(FALL_TIME - FALL_FADE)
	tw.tween_callback(_falling.queue_free)

## Vrai pendant la chute de l'arbre.
func is_falling() -> bool:
	return is_instance_valid(_falling) and not _falling.is_queued_for_deletion()

## Le séisme (#74) l'a fait pencher : il garde son bois, mais il penche.
var knocked: bool = false
## Abattu par la faille (#74) : il tombe tout seul, sans bûcheron ; le jeu
## n'en fait pas un récit.
var toppled: bool = false

## La faille abat l'arbre : il tombe et laisse sa souche. Faux si ce n'est
## pas un arbre debout.
func topple() -> bool:
	if not is_tree() or _is_depleted:
		return false
	toppled = true
	collect(quantity)
	return true

## Le séisme fait pencher l'arbre. Faux si ce n'est pas un arbre debout.
func knock() -> bool:
	if not is_tree() or _is_depleted or knocked:
		return false
	knocked = true
	if _sprite != null:
		_sprite.texture = wood_texture(2)
		_sprite.rotation = LEAN_ANGLE
	return true

## Un arbre debout ou abattu (pas un tas de rondins, #74).
func is_tree() -> bool:
	return resource_type == Type.WOOD and not debris and farm == null

## Ce que la mer a laissé à manger sur la plage : poissons (#76) ou
## coquillages (#286). Il se ramasse à la main.
func is_beached() -> bool:
	return debris and resource_type == Type.FOOD

## Vrai si elle occupe sa tuile et se garde dans la sauvegarde avec elle : un
## arbre, un rocher, un buisson, un tas. Pas un champ (gardé avec sa ferme), un
## banc de poissons, ni une carcasse.
func holds_tile() -> bool:
	return farm == null and not fish and (resource_type != Type.FOOD or berries or debris)

## Quantité de départ.
func initial_quantity() -> int:
	return _initial

## Place de récolte (décalage depuis le pied de la ressource) de ce villageois :
## celle qu'il a déjà, sinon la place libre la plus proche de lui. Une place
## est libre si son occupant vise une autre ressource. Toutes prises : la plus
## proche, partagée (l'écartement doux les sépare).
func claim_slot(who: Node2D) -> Vector2:
	if _slot_owners.size() != SLOT_COUNT:
		_slot_owners.resize(SLOT_COUNT)
	var mine: int = _slot_owners.find(who)
	if mine >= 0 and not _slot_walled(mine):
		return _slot(mine)
	var best: int = -1
	var best_free: bool = false
	var best_d: float = INF
	for i in SLOT_COUNT:
		if _slot_walled(i):
			continue
		var owner: Object = _slot_owners[i]
		var free: bool = owner == null or not is_instance_valid(owner) or owner.get("_target_resource") != self
		var d: float = who.position.distance_squared_to(position + _slot(i))
		if (free and not best_free) or (free == best_free and d < best_d):
			best = i
			best_free = free
			best_d = d
	if best < 0:
		return _slot(maxi(0, mine))  # entourée de digues : on s'arrêtera au pied du mur
	if best_free:
		if mine >= 0:
			_slot_owners[mine] = null
		_slot_owners[best] = who
	return _slot(best)

## Vrai si la place i est sur une digue voisine : personne ne s'y tient.
func _slot_walled(i: int) -> bool:
	return PathGrid.current != null and PathGrid.current.is_wall_at(position + _slot(i))

## Place i autour de cette ressource : plus loin autour d'un gros rocher
## (#127), autour de son centre, pour rester hors du dessin.
func _slot(i: int) -> Vector2:
	if resource_type in [Type.GOLD, Type.STONE, Type.METAL]:
		return ROCK_CENTER + slot_offset(i) * ROCK_SCALE * ROCK_SLOT_FACTOR
	if (berries and farm == null) or is_beached():
		return slot_offset(i, BUSH_SLOT_RADIUS)
	if not food_textures.is_empty():
		var small: bool = food_textures[0].get_width() < SMALL_CARCASS
		return slot_offset(i, SMALL_CARCASS_SLOT_RADIUS if small else CARCASS_SLOT_RADIUS)
	return slot_offset(i)

static func slot_offset(i: int, radius: Vector2 = SLOT_RADIUS) -> Vector2:
	var angle: float = TAU * float(i) / float(SLOT_COUNT)
	return Vector2(cos(angle), sin(angle)) * radius

func is_depleted() -> bool:
	return _is_depleted

## Vrai si le point touche la ressource : losange de la tuile au sol ou
## sprite (feuillage, rocher). Une souche ou une mine vide n'est plus ciblable.
func contains_point(world_pos: Vector2) -> bool:
	if _is_depleted:
		return false
	var local: Vector2 = world_pos - global_position
	# une carcasse est petite : seul son corps compte, pas toute la tuile
	if resource_type != Type.FOOD and _on_tile(local):
		return true
	return Geometry2D.is_point_in_polygon(local, get_hit_shape())

## Vrai si le point touche la tuile d'une ressource épuisée (souche, mine
## vide) : sert à répondre « Ressource épuisée » au lieu d'un déplacement.
func is_depleted_at(world_pos: Vector2) -> bool:
	return _is_depleted and _on_tile(world_pos - global_position)

func _on_tile(local: Vector2) -> bool:
	return (absf(local.x) / 64.0 + absf(local.y) / 32.0) <= 1.0

## La zone de clic de chaque arbre, à son échelle, et le rectangle qui la
## contient (un pixel de marge) : calculés une fois par espèce et par taille.
static var _tree_shapes: Dictionary = {}

func _tree_shape() -> Array:
	var w: float = wood_scale()
	var raw: PackedVector2Array = TreeSizes.hit_shape(tree_species, tree_size)
	var key: String = tree_species + "/" + tree_size
	var known: Variant = _tree_shapes.get(key)
	if known != null and known[2] == w and known[3] == raw:
		return known
	var out := PackedVector2Array()
	var r := Rect2()
	for p: Vector2 in raw:
		out.append(p * w)
		r = r.expand(p * w)
	_tree_shapes[key] = [out, r.grow(1.0), w, raw]
	return _tree_shapes[key]

## Le rectangle, en coordonnées locales, hors duquel l'arbre ne cache rien.
func tree_bounds() -> Rect2:
	return _tree_shape()[1]

func get_hit_shape() -> PackedVector2Array:
	if debris:
		return PackedVector2Array(HIT_DEBRIS)
	match resource_type:
		Type.WOOD:
			return _tree_shape()[0]
		Type.GOLD, Type.STONE, Type.METAL:
			var rock := PackedVector2Array()
			for p: Vector2 in HIT_GOLD:
				rock.append(ROCK_CENTER + (p - ROCK_CENTER) * ROCK_SCALE)
			return rock
	if farm != null:
		var h: Vector2 = farm.get_footprint_half() * 0.95
		return PackedVector2Array([Vector2(0.0, -h.y), Vector2(h.x, 0.0), Vector2(0.0, h.y), Vector2(-h.x, 0.0)])
	return _scaled(HIT_BERRY, BUSH_SCALE) if berries else PackedVector2Array(HIT_FOOD)

static func _scaled(points: Array[Vector2], k: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in points:
		out.append(p * k)
	return out

## Ressemer un champ (#71) : il redonne sa nourriture.
func refill(amount: int) -> void:
	quantity = amount
	_initial = amount
	if _is_depleted:
		_is_depleted = false
		add_to_group(GROUP)
