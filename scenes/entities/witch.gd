extends Human

class_name Witch

## La sorcière de la forêt (#183) : elle n'est pas du village. Elle vit
## seule dans sa hutte, au milieu d'une forêt (camp « sauvage », comme la
## faune), amadoue les habitants et crie à l'apocalypse (ForestWitch). Elle
## ne meurt pas : frappée, elle s'enfuit. Ses dessins viennent de ceux du
## villageois, recolorés par tools/pixel-art/make_witch.py : robe violette,
## chapeau pointu, bâton à la pierre verte.

const TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/witch/witch.png")
const TEX_CARRY_WOOD: Texture2D = preload("res://assets/civilizations/bretons/units/witch/witch_carry_wood.png")
const TEX_CARRY_GOLD: Texture2D = preload("res://assets/civilizations/bretons/units/witch/witch_carry_gold.png")
const TEX_CARRY_METAL: Texture2D = preload("res://assets/civilizations/bretons/units/witch/witch_carry_metal.png")
const TEX_CARRY_STONE: Texture2D = preload("res://assets/civilizations/bretons/units/witch/witch_carry_stone.png")
const TEX_CARRY_MEAT: Texture2D = preload("res://assets/civilizations/bretons/units/witch/witch_carry_meat.png")
const TEX_CARRY_BERRIES: Texture2D = preload("res://assets/civilizations/bretons/units/witch/witch_carry_berries.png")
const TEX_CARRY_FISH: Texture2D = preload("res://assets/civilizations/bretons/units/witch/witch_carry_fish.png")
## Mêmes bandes et même ordre des directions que le villageois.
const WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/witch/witch_walk_e.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_walk_se.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_walk_s.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_walk_sw.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_walk_w.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_walk_nw.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_walk_n.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_walk_ne.png"),
]
## Le bâton levé : joué au combat, au chantier et à la réparation.
const ATTACK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/witch/witch_attack_e.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_attack_se.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_attack_s.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_attack_sw.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_attack_w.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_attack_nw.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_attack_n.png"),
	preload("res://assets/civilizations/bretons/units/witch/witch_attack_ne.png"),
]
const ATTACK_FRAMES: int = 4
const ATTACK_FPS: float = 12.0
const DEATH_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/witch/witch_death.png")
## Coucou de la main, de face (21/12).
const WAVE_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/witch/witch_wave.png")
## Portrait : la fiche, et les toasts.
const PORTRAIT: Texture2D = preload("res://assets/civilizations/bretons/units/witch/portrait_witch.png")

static var _shared_anims: UnitAnimations = null

func _init() -> void:
	class_id = "sorciere"
	sprite_scale = Villager.SPRITE_SCALE
	sprite_offset = Villager.SPRITE_OFFSET
	hit_rect = Villager.HIT_RECT
	carry_textures = {
		ResourceNode.Type.WOOD: TEX_CARRY_WOOD,
		ResourceNode.Type.GOLD: TEX_CARRY_GOLD,
		ResourceNode.Type.METAL: TEX_CARRY_METAL,
		ResourceNode.Type.STONE: TEX_CARRY_STONE,
		ResourceNode.Type.FOOD: TEX_CARRY_MEAT,
		ResourceNode.CARRY_BERRIES: TEX_CARRY_BERRIES,
		Shoal.CARRY_FISH: TEX_CARRY_FISH,
	}

## Toujours une femme : « la sorcière ».
func _ready() -> void:
	if first_name == "":
		female = true
		first_name = pick_name(true, _names_in_use())
	super._ready()

## On ne la tue pas : à un point de vie, elle s'enfuit (ForestWitch.chase).
func take_damage(amount: float, source: Node = null) -> float:
	if health != null:
		amount = minf(amount, maxf(0.0, health.hp - 1.0))
	return super(amount, source)

func _make_animations() -> UnitAnimations:
	if _shared_anims == null:
		_shared_anims = UnitAnimations.new()
		_shared_anims.add_clip(UnitAnimations.IDLE, [TEXTURE])
		_shared_anims.add_clip(UnitAnimations.WALK, WALK_TEXTURES, Villager.WALK_FRAMES, Villager.WALK_FPS)
		Villager.add_carry_walks(_shared_anims, "witch")
		_shared_anims.add_gaits("witch").add_training("witch")
		_shared_anims.add_clip(UnitAnimations.ATTACK, ATTACK_TEXTURES, ATTACK_FRAMES, ATTACK_FPS, false)
		_shared_anims.add_clip(UnitAnimations.DEATH, [DEATH_TEXTURE], Villager.DEATH_FRAMES, Villager.DEATH_FPS, false)
		_shared_anims.add_clip(UnitAnimations.WAVE, [WAVE_TEXTURE], Villager.WAVE_FRAMES, Villager.WAVE_FPS)
	return _shared_anims
