extends Human

class_name Scholar

## L'intellectuel (demande du PO du 25/12) : châtain clair, lunettes rondes et
## fines, longue robe et livre sous le bras. Il naît parfois à la place d'un
## villageois (Game.scholar_chance). Il ne sait ni bâtir, ni forger, ni se
## battre (classes.cfg, clé `interdits`) : attaqué, il fuit. Sa place est à la
## bibliothèque et à l'observatoire ; c'est lui qui apprendra la langue du
## peuple ancien (#276). Il peut récolter, très mal.
## Dessins : tools/pixel-art/make_humans_v2.py scholar.

const TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/scholar/scholar.png")
const TEX_CARRY_WOOD: Texture2D = preload("res://assets/civilizations/bretons/units/scholar/scholar_carry_wood.png")
const TEX_CARRY_GOLD: Texture2D = preload("res://assets/civilizations/bretons/units/scholar/scholar_carry_gold.png")
const TEX_CARRY_METAL: Texture2D = preload("res://assets/civilizations/bretons/units/scholar/scholar_carry_metal.png")
const TEX_CARRY_STONE: Texture2D = preload("res://assets/civilizations/bretons/units/scholar/scholar_carry_stone.png")
const TEX_CARRY_MEAT: Texture2D = preload("res://assets/civilizations/bretons/units/scholar/scholar_carry_meat.png")
const TEX_CARRY_BERRIES: Texture2D = preload("res://assets/civilizations/bretons/units/scholar/scholar_carry_berries.png")
const TEX_CARRY_FISH: Texture2D = preload("res://assets/civilizations/bretons/units/scholar/scholar_carry_fish.png")
## Mêmes bandes et même ordre des directions que le villageois.
const WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/scholar/scholar_walk_e.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_walk_se.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_walk_s.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_walk_sw.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_walk_w.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_walk_nw.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_walk_n.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_walk_ne.png"),
]
## Coup de hache : seulement pour couper du bois.
const ATTACK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/scholar/scholar_attack_e.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_attack_se.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_attack_s.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_attack_sw.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_attack_w.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_attack_nw.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_attack_n.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_attack_ne.png"),
]
## Coup de pioche (21/12), sur la pierre, l'or et le métal céleste : 5
## directions dessinées, le jeu retourne les 3 autres.
const MINE_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/scholar/scholar_mine_e.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_mine_se.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_mine_s.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_mine_ne.png"),
	preload("res://assets/civilizations/bretons/units/scholar/scholar_mine_n.png"),
]
const DEATH_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/scholar/scholar_death.png")
## Coucou de la main, de face (21/12).
const WAVE_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/scholar/scholar_wave.png")
## Portrait : toast d'arrivée et liste des jumelles.
const PORTRAIT: Texture2D = preload("res://assets/civilizations/bretons/units/scholar/portrait_scholar.png")

static var _shared_anims: UnitAnimations = null

func _init() -> void:
	class_id = "intellectuel"
	sprite_scale = Villager.SPRITE_SCALE
	sprite_offset = Villager.SPRITE_OFFSET
	hit_rect = Villager.HIT_RECT
	tool = &"axe"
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
		Villager.add_carry_walks(_shared_anims, "scholar")
		_shared_anims.add_gaits("scholar").add_training("scholar")
		_shared_anims.add_swing(UnitAnimations.ATTACK, ATTACK_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		_shared_anims.add_swing(UnitAnimations.MINE, MINE_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		Villager.add_food_swings(_shared_anims, "scholar")
		_shared_anims.add_clip(UnitAnimations.DEATH, [DEATH_TEXTURE], Villager.DEATH_FRAMES, Villager.DEATH_FPS, false)
		_shared_anims.add_clip(UnitAnimations.WAVE, [WAVE_TEXTURE], Villager.WAVE_FRAMES, Villager.WAVE_FPS)
	return _shared_anims
