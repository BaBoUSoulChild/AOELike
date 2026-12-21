extends Human

class_name Villager

## Le villageois : ses dessins et leur cadrage. Tout son comportement vient de
## Human (récolte, dépôt) et de Unit (déplacement, sélection, combat).

const TEXTURE: Texture2D = preload("res://assets/shared/units/villager.png")
const TEX_CARRY_WOOD: Texture2D = preload("res://assets/shared/units/villager_carry_wood.png")
const TEX_CARRY_GOLD: Texture2D = preload("res://assets/shared/units/villager_carry_gold.png")
## Des pierres (#70), tirées par tools/pixel-art/make_stone.py.
const TEX_CARRY_STONE: Texture2D = preload("res://assets/shared/units/villager_carry_stone.png")
const TEX_CARRY_MEAT: Texture2D = preload("res://assets/shared/units/villager_carry_meat.png")
## Un panier de baies (#103), tiré par tools/pixel-art/make_berry_bush.py.
const TEX_CARRY_BERRIES: Texture2D = preload("res://assets/shared/units/villager_carry_berries.png")
## Marche : une bande de 4 images 64x92 par direction, dans l'ordre des
## secteurs de 45° comptés depuis l'est dans le sens horaire de l'écran.
const WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/villager_walk_e.png"),
	preload("res://assets/shared/units/villager_walk_se.png"),
	preload("res://assets/shared/units/villager_walk_s.png"),
	preload("res://assets/shared/units/villager_walk_sw.png"),
	preload("res://assets/shared/units/villager_walk_w.png"),
	preload("res://assets/shared/units/villager_walk_nw.png"),
	preload("res://assets/shared/units/villager_walk_n.png"),
	preload("res://assets/shared/units/villager_walk_ne.png"),
]
const WALK_FRAMES: int = 4
const WALK_FPS: float = 8.0
## Coup de hache (#40) : une bande de 4 images par direction, même ordre que
## la marche (hache levée, coup, fin du geste, garde). Joué une fois par
## coup ; la dernière image (la garde) reste affichée jusqu'au coup suivant.
const ATTACK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/villager_attack_e.png"),
	preload("res://assets/shared/units/villager_attack_se.png"),
	preload("res://assets/shared/units/villager_attack_s.png"),
	preload("res://assets/shared/units/villager_attack_sw.png"),
	preload("res://assets/shared/units/villager_attack_w.png"),
	preload("res://assets/shared/units/villager_attack_nw.png"),
	preload("res://assets/shared/units/villager_attack_n.png"),
	preload("res://assets/shared/units/villager_attack_ne.png"),
]
const ATTACK_FRAMES: int = 4
const ATTACK_FPS: float = 12.0
## Mort : une bande de 4 images vue de profil, regard à droite (retournée
## quand il regarde à gauche) ; la dernière, le corps au sol, reste affichée.
const DEATH_TEXTURE: Texture2D = preload("res://assets/shared/units/villager_death.png")
## Coucou de la main, de face (21/12).
const WAVE_TEXTURE: Texture2D = preload("res://assets/shared/units/villager_wave.png")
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
	carry_textures = {
		ResourceNode.Type.WOOD: TEX_CARRY_WOOD,
		ResourceNode.Type.GOLD: TEX_CARRY_GOLD,
		ResourceNode.Type.METAL: TEX_CARRY_GOLD,  # le métal céleste (#77) : des pépites
		ResourceNode.Type.STONE: TEX_CARRY_STONE,
		ResourceNode.Type.FOOD: TEX_CARRY_MEAT,
		ResourceNode.CARRY_BERRIES: TEX_CARRY_BERRIES,
	}

func _make_animations() -> UnitAnimations:
	if _shared_anims == null:
		_shared_anims = UnitAnimations.new()
		_shared_anims.add_clip(UnitAnimations.IDLE, [TEXTURE])
		_shared_anims.add_clip(UnitAnimations.WALK, WALK_TEXTURES, WALK_FRAMES, WALK_FPS)
		_shared_anims.add_clip(UnitAnimations.ATTACK, ATTACK_TEXTURES, ATTACK_FRAMES, ATTACK_FPS, false)
		_shared_anims.add_clip(UnitAnimations.DEATH, [DEATH_TEXTURE], DEATH_FRAMES, DEATH_FPS, false)
		_shared_anims.add_clip(UnitAnimations.WAVE, [WAVE_TEXTURE], WAVE_FRAMES, WAVE_FPS)
	return _shared_anims
