extends Human

class_name Artisan

## L'artisan (#54) : le bâtisseur de métier. Sa force de construction (10,
## dans resources/classes.cfg) le fait bâtir et réparer dix fois plus vite
## qu'un villageois, et ses fondations sont solides (maîtrise 80 %). Comme
## tous les humains, il sait aussi récolter et se battre, en moins bien.
## Ses dessins viennent de ceux du villageois, recolorés par
## tools/pixel-art/make_artisan.py : chemise bleu-gris, tablier de cuir,
## marteau.

const TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/artisan/artisan.png")
const TEX_CARRY_WOOD: Texture2D = preload("res://assets/civilizations/bretons/units/artisan/artisan_carry_wood.png")
const TEX_CARRY_GOLD: Texture2D = preload("res://assets/civilizations/bretons/units/artisan/artisan_carry_gold.png")
const TEX_CARRY_METAL: Texture2D = preload("res://assets/civilizations/bretons/units/artisan/artisan_carry_metal.png")
const TEX_CARRY_STONE: Texture2D = preload("res://assets/civilizations/bretons/units/artisan/artisan_carry_stone.png")
const TEX_CARRY_MEAT: Texture2D = preload("res://assets/civilizations/bretons/units/artisan/artisan_carry_meat.png")
const TEX_CARRY_BERRIES: Texture2D = preload("res://assets/civilizations/bretons/units/artisan/artisan_carry_berries.png")
const TEX_CARRY_FISH: Texture2D = preload("res://assets/civilizations/bretons/units/artisan/artisan_carry_fish.png")
## Mêmes bandes et même ordre des directions que le villageois.
const WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/artisan/artisan_walk_e.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_walk_se.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_walk_s.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_walk_sw.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_walk_w.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_walk_nw.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_walk_n.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_walk_ne.png"),
]
## Coup de marteau : joué au combat, au chantier et à la réparation.
const ATTACK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/artisan/artisan_attack_e.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_attack_se.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_attack_s.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_attack_sw.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_attack_w.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_attack_nw.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_attack_n.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_attack_ne.png"),
]
## Coup de pioche (21/12), sur la pierre, l'or et le métal céleste : 5
## directions dessinées, le jeu retourne les 3 autres.
const MINE_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/artisan/artisan_mine_e.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_mine_se.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_mine_s.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_mine_ne.png"),
	preload("res://assets/civilizations/bretons/units/artisan/artisan_mine_n.png"),
]
const DEATH_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/artisan/artisan_death.png")
## Coucou de la main, de face (21/12).
const WAVE_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/artisan/artisan_wave.png")
## Portrait : bouton de production et toast d'arrivée.
const PORTRAIT: Texture2D = preload("res://assets/civilizations/bretons/units/artisan/portrait_artisan.png")

static var _shared_anims: UnitAnimations = null

func _init() -> void:
	class_id = "artisan"
	sprite_scale = Villager.SPRITE_SCALE
	sprite_offset = Villager.SPRITE_OFFSET
	hit_rect = Villager.HIT_RECT
	tool = &"hammer"
	impact_points = Villager.IMPACT_POINTS
	carry_textures = {
		ResourceNode.Type.WOOD: TEX_CARRY_WOOD,
		ResourceNode.Type.GOLD: TEX_CARRY_GOLD,
		ResourceNode.Type.METAL: TEX_CARRY_METAL,
		ResourceNode.Type.STONE: TEX_CARRY_STONE,
		ResourceNode.Type.FOOD: TEX_CARRY_MEAT,
		ResourceNode.CARRY_BERRIES: TEX_CARRY_BERRIES,
		Shoal.CARRY_FISH: TEX_CARRY_FISH,
	}

func _make_animations() -> UnitAnimations:
	if _shared_anims == null:
		_shared_anims = UnitAnimations.new()
		_shared_anims.add_clip(UnitAnimations.IDLE, [TEXTURE])
		_shared_anims.add_clip(UnitAnimations.WALK, WALK_TEXTURES, Villager.WALK_FRAMES, Villager.WALK_FPS)
		Villager.add_carry_walks(_shared_anims, "artisan")
		_shared_anims.add_gaits("artisan").add_training("artisan")
		_shared_anims.add_swing(UnitAnimations.ATTACK, ATTACK_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		_shared_anims.add_swing(UnitAnimations.MINE, MINE_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		Villager.add_food_swings(_shared_anims, "artisan")
		_shared_anims.add_clip(UnitAnimations.DEATH, [DEATH_TEXTURE], Villager.DEATH_FRAMES, Villager.DEATH_FPS, false)
		_shared_anims.add_clip(UnitAnimations.WAVE, [WAVE_TEXTURE], Villager.WAVE_FRAMES, Villager.WAVE_FPS)
	return _shared_anims
