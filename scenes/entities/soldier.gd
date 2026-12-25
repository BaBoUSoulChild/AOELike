extends Human

class_name Soldier

## Le soldat (#46) : la première unité militaire, produite à la caserne.
## Ses valeurs viennent de sa fiche (resources/classes.cfg) : fort au combat
## (45 PV, attaque 6, défense 2), il riposte toujours. Comme tous les
## humains, il sait aussi récolter et bâtir, mais mal : il progressera dans
## ce qu'il pratique (#64).
## Ses dessins viennent de ceux du villageois, transformés par
## tools/pixel-art/make_soldier.py : cotte d'armes blanche semée d'hermine,
## casque d'acier, épée.

const TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/soldier/soldier.png")
const TEX_CARRY_WOOD: Texture2D = preload("res://assets/civilizations/bretons/units/soldier/soldier_carry_wood.png")
const TEX_CARRY_GOLD: Texture2D = preload("res://assets/civilizations/bretons/units/soldier/soldier_carry_gold.png")
const TEX_CARRY_METAL: Texture2D = preload("res://assets/civilizations/bretons/units/soldier/soldier_carry_metal.png")
const TEX_CARRY_STONE: Texture2D = preload("res://assets/civilizations/bretons/units/soldier/soldier_carry_stone.png")
const TEX_CARRY_MEAT: Texture2D = preload("res://assets/civilizations/bretons/units/soldier/soldier_carry_meat.png")
const TEX_CARRY_BERRIES: Texture2D = preload("res://assets/civilizations/bretons/units/soldier/soldier_carry_berries.png")
const TEX_CARRY_FISH: Texture2D = preload("res://assets/civilizations/bretons/units/soldier/soldier_carry_fish.png")
## Mêmes bandes et même ordre des directions que le villageois.
const WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/soldier/soldier_walk_e.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_walk_se.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_walk_s.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_walk_sw.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_walk_w.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_walk_nw.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_walk_n.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_walk_ne.png"),
]
## Coup d'épée.
const ATTACK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/soldier/soldier_attack_e.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_attack_se.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_attack_s.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_attack_sw.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_attack_w.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_attack_nw.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_attack_n.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_attack_ne.png"),
]
## Coup de pioche (21/12), sur la pierre, l'or et le métal céleste : 5
## directions dessinées, le jeu retourne les 3 autres.
const MINE_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/soldier/soldier_mine_e.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_mine_se.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_mine_s.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_mine_ne.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_mine_n.png"),
]
## Coup de marteau (22/12), pour bâtir et réparer : 5
## directions dessinées, le jeu retourne les 3 autres.
const BUILD_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/soldier/soldier_build_e.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_build_se.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_build_s.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_build_ne.png"),
	preload("res://assets/civilizations/bretons/units/soldier/soldier_build_n.png"),
]
const DEATH_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/soldier/soldier_death.png")
## Coucou de la main, de face (21/12).
const WAVE_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/soldier/soldier_wave.png")
## Portrait : bouton de production et toast d'arrivée.
const PORTRAIT: Texture2D = preload("res://assets/civilizations/bretons/units/soldier/portrait_soldier.png")

static var _shared_anims: UnitAnimations = null

func _init() -> void:
	class_id = "soldat"
	sprite_scale = Villager.SPRITE_SCALE
	sprite_offset = Villager.SPRITE_OFFSET
	hit_rect = Villager.HIT_RECT
	tool = &"sword"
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
		Villager.add_carry_walks(_shared_anims, "soldier")
		_shared_anims.add_gaits("soldier").add_training("soldier")
		_shared_anims.add_swing(UnitAnimations.ATTACK, ATTACK_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		_shared_anims.add_swing(UnitAnimations.MINE, MINE_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		Villager.add_food_swings(_shared_anims, "soldier")
		_shared_anims.add_swing(UnitAnimations.BUILD, BUILD_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		_shared_anims.add_clip(UnitAnimations.DEATH, [DEATH_TEXTURE], Villager.DEATH_FRAMES, Villager.DEATH_FPS, false)
		_shared_anims.add_clip(UnitAnimations.WAVE, [WAVE_TEXTURE], Villager.WAVE_FRAMES, Villager.WAVE_FPS)
	return _shared_anims
