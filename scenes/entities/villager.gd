extends Human

class_name Villager

## Le villageois : ses dessins et leur cadrage. Tout son comportement vient de
## Human (récolte, dépôt) et de Unit (déplacement, sélection, combat).

const TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/villager/villager.png")
const TEX_CARRY_WOOD: Texture2D = preload("res://assets/civilizations/bretons/units/villager/villager_carry_wood.png")
const TEX_CARRY_GOLD: Texture2D = preload("res://assets/civilizations/bretons/units/villager/villager_carry_gold.png")
const TEX_CARRY_METAL: Texture2D = preload("res://assets/civilizations/bretons/units/villager/villager_carry_metal.png")
## Des pierres (#70), tirées par tools/pixel-art/make_stone.py.
const TEX_CARRY_STONE: Texture2D = preload("res://assets/civilizations/bretons/units/villager/villager_carry_stone.png")
const TEX_CARRY_MEAT: Texture2D = preload("res://assets/civilizations/bretons/units/villager/villager_carry_meat.png")
## Un panier de baies (#103), tiré par tools/pixel-art/make_berry_bush.py.
const TEX_CARRY_BERRIES: Texture2D = preload("res://assets/civilizations/bretons/units/villager/villager_carry_berries.png")
const TEX_CARRY_FISH: Texture2D = preload("res://assets/civilizations/bretons/units/villager/villager_carry_fish.png")
## Marche : une bande de 4 images 64x92 par direction, dans l'ordre des
## secteurs de 45° comptés depuis l'est dans le sens horaire de l'écran.
const WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/villager/villager_walk_e.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_walk_se.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_walk_s.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_walk_sw.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_walk_w.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_walk_nw.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_walk_n.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_walk_ne.png"),
]
const WALK_FRAMES: int = 4
const WALK_FPS: float = 8.0
## Coup de hache (#40, refait le 21/12) : une bande de 6 images 96x92 par
## direction, même ordre que la marche : élan, hache levée qui brille, coup
## lancé avec sa traînée, impact, rebond, garde. L'élan se joue juste avant le
## coup ; la garde reste affichée jusqu'à l'élan suivant.
const ATTACK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/villager/villager_attack_e.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_attack_se.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_attack_s.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_attack_sw.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_attack_w.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_attack_nw.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_attack_n.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_attack_ne.png"),
]
## Coup de pioche (21/12), sur la pierre, l'or et le métal céleste : 5
## directions dessinées, le jeu retourne les 3 autres.
const MINE_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/villager/villager_mine_e.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_mine_se.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_mine_s.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_mine_ne.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_mine_n.png"),
]
## Coup de marteau (22/12), pour bâtir et réparer : 5
## directions dessinées, le jeu retourne les 3 autres.
const BUILD_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/villager/villager_build_e.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_build_se.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_build_s.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_build_ne.png"),
	preload("res://assets/civilizations/bretons/units/villager/villager_build_n.png"),
]
const ATTACK_FRAMES: int = 6
## Durée de chaque image : l'impact dure le plus, pour qu'on le voie.
const ATTACK_TIMES: Array[float] = [0.12, 0.14, 0.06, 0.16, 0.12, 0.1]
const ATTACK_LEAD: int = 2
const ATTACK_IMPACT: int = 3
## Où tombe le coup, depuis le pied, par vue (e, se, s, ne, n) : donné par
## make_humans_v2.py --coups.
const IMPACT_POINTS: Array[Vector2] = [Vector2(25, -12), Vector2(24, -4), Vector2(17, -3), Vector2(31, -33), Vector2(19, -46)]
## Les mêmes pour la faucille et la cueillette, communs aux humains à pied.
const REAP_POINTS: Array[Vector2] = [Vector2(14, 2), Vector2(17, 3), Vector2(3, 3), Vector2(33, -16), Vector2(30, -30)]
const GATHER_POINTS: Array[Vector2] = [Vector2(17, -21), Vector2(20, -14), Vector2(12, -10), Vector2(22, -26), Vector2(17, -34)]
const BUTCHER_POINTS: Array[Vector2] = [Vector2(19, -6), Vector2(20, -3), Vector2(6, 1), Vector2(27, -15), Vector2(25, -25)]
## Le bout de la canne à pêche, depuis le pied, par vue puis par image du
## geste (#224) : le fil en part (make_humans_v2.py --coups).
const ROD_TIPS: Array = [
	[Vector2(32, -32), Vector2(34, -21), Vector2(15, -51), Vector2(2, -55), Vector2(23, -46), Vector2(33, -27)],
	[Vector2(38, -22), Vector2(35, -9), Vector2(25, -49), Vector2(10, -57), Vector2(33, -41), Vector2(37, -16)],
	[Vector2(36, -10), Vector2(28, 2), Vector2(33, -43), Vector2(20, -56), Vector2(38, -32), Vector2(32, -4)],
	[Vector2(32, -43), Vector2(37, -34), Vector2(11, -56), Vector2(-3, -56), Vector2(19, -53), Vector2(34, -39)],
	[Vector2(24, -51), Vector2(28, -46), Vector2(9, -57), Vector2(0, -57), Vector2(15, -55), Vector2(26, -48)],
]
## Mort : une bande de 4 images vue de profil, regard à droite (retournée
## quand il regarde à gauche) ; la dernière, le corps au sol, reste affichée.
const DEATH_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/villager/villager_death.png")
## Coucou de la main, de face (21/12).
const WAVE_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/villager/villager_wave.png")
const DEATH_FRAMES: int = 4
const DEATH_FPS: float = 8.0
const WAVE_FRAMES: int = 4
const WAVE_FPS: float = 6.0
## Cadrage du dessin (lu aussi par l'atelier de dessin, tools/pixel-editor).
## Nouveau style : le personnage est dessiné à sa taille d'affichage et montré
## à l'échelle 1, pour que chaque pixel du dessin tombe sur un nombre entier
## de pixels de l'écran. Les pieds restent au même endroit qu'avant (ligne 89
## de l'image, environ 2 pixels sous le point de la tuile).
const SPRITE_SCALE: float = 1.0
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -41.0)
## L'artisan, le soldat (et le pillard) et la sorcière, redessinés de la même
## façon, reprennent ce cadrage.
## Zone de clic sur le corps (en plus du losange au sol), calée sur le dessin.
const HIT_RECT: Rect2 = Rect2(-16.0, -50.0, 32.0, 54.0)

## Un seul jeu d'animations, partagé par tous les villageois.
static var _shared_anims: UnitAnimations = null

func _init() -> void:
	class_id = "villageois"
	sprite_scale = SPRITE_SCALE
	sprite_offset = SPRITE_OFFSET
	hit_rect = HIT_RECT
	tool = &"axe"
	impact_points = IMPACT_POINTS
	carry_textures = {
		ResourceNode.Type.WOOD: TEX_CARRY_WOOD,
		ResourceNode.Type.GOLD: TEX_CARRY_GOLD,
		ResourceNode.Type.METAL: TEX_CARRY_METAL,
		ResourceNode.Type.STONE: TEX_CARRY_STONE,
		ResourceNode.Type.FOOD: TEX_CARRY_MEAT,
		ResourceNode.CARRY_BERRIES: TEX_CARRY_BERRIES,
		Shoal.CARRY_FISH: TEX_CARRY_FISH,
	}

## Les gestes de la nourriture (22/12) : la faucille au champ, la main et le
## panier aux baies, le couteau à la carcasse, la canne devant l'eau (#224) ;
## <qui>_reap_<d>.png, _gather_, _butcher_ et _fish_, 5 directions.
static func add_food_swings(to: UnitAnimations, who: String) -> void:
	for clip: StringName in [UnitAnimations.REAP, UnitAnimations.GATHER, UnitAnimations.BUTCHER, UnitAnimations.FISH]:
		var textures: Array[Texture2D] = []
		for d: String in ["e", "se", "s", "ne", "n"]:
			textures.append(Art.texture("units", "%s_%s_%s" % [who, clip, d]))
		to.add_swing(clip, textures, ATTACK_TIMES, ATTACK_LEAD, ATTACK_IMPACT)

## La marche avec une charge (#48) : une planche par charge,
## <qui>_carry_walk_<charge>.png, 5 vues de haut en bas (e, se, s, ne, n) de
## 4 images. Le nom de la charge dans les fichiers, par type porté.
const CARRY_NAMES: Dictionary = {
	ResourceNode.Type.WOOD: "wood", ResourceNode.Type.GOLD: "gold", ResourceNode.Type.METAL: "metal",
	ResourceNode.Type.STONE: "stone", ResourceNode.Type.FOOD: "meat",
	ResourceNode.CARRY_BERRIES: "berries", Shoal.CARRY_FISH: "fish",
}
const CARRY_VIEWS: int = 5

static func add_carry_walks(to: UnitAnimations, who: String) -> void:
	for look: Variant in CARRY_NAMES:
		var sheet: Texture2D = Art.texture("units", "%s_carry_walk_%s" % [who, CARRY_NAMES[look]])
		var row: Vector2 = Vector2(sheet.get_width(), sheet.get_height() / float(CARRY_VIEWS))
		var views: Array[Texture2D] = []
		for i: int in CARRY_VIEWS:
			var view := AtlasTexture.new()
			view.atlas = sheet
			view.region = Rect2(Vector2(0.0, row.y * i), row)
			views.append(view)
		to.add_clip(UnitAnimations.walk_with(look), views, WALK_FRAMES, WALK_FPS)

func _make_animations() -> UnitAnimations:
	if _shared_anims == null:
		_shared_anims = UnitAnimations.new()
		_shared_anims.add_clip(UnitAnimations.IDLE, [TEXTURE])
		_shared_anims.add_clip(UnitAnimations.WALK, WALK_TEXTURES, WALK_FRAMES, WALK_FPS)
		_shared_anims.add_swing(UnitAnimations.ATTACK, ATTACK_TEXTURES, ATTACK_TIMES, ATTACK_LEAD, ATTACK_IMPACT)
		_shared_anims.add_swing(UnitAnimations.MINE, MINE_TEXTURES, ATTACK_TIMES, ATTACK_LEAD, ATTACK_IMPACT)
		add_food_swings(_shared_anims, "villager")
		add_carry_walks(_shared_anims, "villager")
		_shared_anims.add_swing(UnitAnimations.BUILD, BUILD_TEXTURES, ATTACK_TIMES, ATTACK_LEAD, ATTACK_IMPACT)
		_shared_anims.add_clip(UnitAnimations.DEATH, [DEATH_TEXTURE], DEATH_FRAMES, DEATH_FPS, false)
		_shared_anims.add_clip(UnitAnimations.WAVE, [WAVE_TEXTURE], WAVE_FRAMES, WAVE_FPS)
	return _shared_anims
