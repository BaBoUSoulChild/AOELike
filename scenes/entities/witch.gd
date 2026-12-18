extends Human

class_name Witch

## La sorcière (#78) : elle vit dans sa hutte et pressent les apocalypses.
## Tant que le village en a une, toute vraie apocalypse est annoncée à
## l'avance (une journée de jeu), sans exception ; mais il y a de fausses
## alertes, 4 sur 10 au début, de moins en moins à mesure qu'elle gagne en
## intelligence et en expérience (resources/apocalypses.cfg [sorciere]).
## Comme tous les humains, elle sait aussi récolter, bâtir et se battre.
## Ses dessins viennent de ceux du villageois, recolorés par
## tools/pixel-art/make_witch.py : robe violette, chapeau pointu, bâton à la
## pierre verte.

const TEXTURE: Texture2D = preload("res://assets/shared/units/witch.png")
const TEX_CARRY_WOOD: Texture2D = preload("res://assets/shared/units/witch_carry_wood.png")
const TEX_CARRY_GOLD: Texture2D = preload("res://assets/shared/units/witch_carry_gold.png")
const TEX_CARRY_STONE: Texture2D = preload("res://assets/shared/units/witch_carry_stone.png")
const TEX_CARRY_MEAT: Texture2D = preload("res://assets/shared/units/witch_carry_meat.png")
const TEX_CARRY_BERRIES: Texture2D = preload("res://assets/shared/units/witch_carry_berries.png")
## Mêmes bandes et même ordre des directions que le villageois.
const WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/witch_walk_e.png"),
	preload("res://assets/shared/units/witch_walk_se.png"),
	preload("res://assets/shared/units/witch_walk_s.png"),
	preload("res://assets/shared/units/witch_walk_sw.png"),
	preload("res://assets/shared/units/witch_walk_w.png"),
	preload("res://assets/shared/units/witch_walk_nw.png"),
	preload("res://assets/shared/units/witch_walk_n.png"),
	preload("res://assets/shared/units/witch_walk_ne.png"),
]
## Le bâton levé : joué au combat, au chantier et à la réparation.
const ATTACK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/witch_attack_e.png"),
	preload("res://assets/shared/units/witch_attack_se.png"),
	preload("res://assets/shared/units/witch_attack_s.png"),
	preload("res://assets/shared/units/witch_attack_sw.png"),
	preload("res://assets/shared/units/witch_attack_w.png"),
	preload("res://assets/shared/units/witch_attack_nw.png"),
	preload("res://assets/shared/units/witch_attack_n.png"),
	preload("res://assets/shared/units/witch_attack_ne.png"),
]
const DEATH_TEXTURE: Texture2D = preload("res://assets/shared/units/witch_death.png")
## Portrait : bouton de production et toast d'arrivée.
const PORTRAIT: Texture2D = preload("res://assets/shared/ui/portrait_witch.png")

static var _shared_anims: UnitAnimations = null

func _init() -> void:
	class_id = "sorciere"
	sprite_scale = Villager.SPRITE_SCALE
	sprite_offset = Villager.SPRITE_OFFSET
	hit_rect = Villager.HIT_RECT
	carry_textures = {
		ResourceNode.Type.WOOD: TEX_CARRY_WOOD,
		ResourceNode.Type.GOLD: TEX_CARRY_GOLD,
		ResourceNode.Type.STONE: TEX_CARRY_STONE,
		ResourceNode.Type.FOOD: TEX_CARRY_MEAT,
		ResourceNode.CARRY_BERRIES: TEX_CARRY_BERRIES,
	}

## Toujours une femme : « la sorcière ».
func _ready() -> void:
	if first_name == "":
		female = true
		first_name = pick_name(true, _names_in_use())
	super._ready()

## Sa part de fausses alertes (0 à 1) : 0,4 au début, moins avec
## l'intelligence gagnée et les mois passés au village.
func false_rate() -> float:
	var top: float = Apocalypses.num("sorciere", "fausses", 0.4)
	var gained: float = 0.0
	var months: float = 0.0
	if stats != null and life != null:
		gained = maxf(0.0, stats.get_stat("intelligence") - float(life.base.get("intelligence", stats.get_stat("intelligence"))))
		months = life.age
	var rate: float = top - gained * Apocalypses.num("sorciere", "baisse_intelligence", 0.03) \
		- months * Apocalypses.num("sorciere", "baisse_mois", 0.01)
	return clampf(rate, Apocalypses.num("sorciere", "plancher", 0.15), top)

func _make_animations() -> UnitAnimations:
	if _shared_anims == null:
		_shared_anims = UnitAnimations.new()
		_shared_anims.add_clip(UnitAnimations.IDLE, [TEXTURE])
		_shared_anims.add_clip(UnitAnimations.WALK, WALK_TEXTURES, Villager.WALK_FRAMES, Villager.WALK_FPS)
		_shared_anims.add_clip(UnitAnimations.ATTACK, ATTACK_TEXTURES, Villager.ATTACK_FRAMES, Villager.ATTACK_FPS, false)
		_shared_anims.add_clip(UnitAnimations.DEATH, [DEATH_TEXTURE], Villager.DEATH_FRAMES, Villager.DEATH_FPS, false)
	return _shared_anims
