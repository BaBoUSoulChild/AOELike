extends Soldier

class_name Hero

## Ewen, « le jeune guerrier », le héros du mode Histoire (demande du PO du
## 22/12) : un soldat qui sait aussi récolter, pêcher et bâtir, et qu'on
## reconnaît de loin (tête nue et brune, cape rouge, son nom au-dessus de
## lui). Il ne meurt pas, ne se fatigue pas et ne vieillit pas : l'histoire
## a besoin de lui jusqu'au bout. Son nom et ses valeurs : section [heros] de
## resources/histoire.cfg. Dessins : tools/pixel-art/make_humans_v2.py ewen.

const HERO_TEXTURE: Texture2D = preload("res://assets/shared/units/ewen.png")
const HERO_PORTRAIT: Texture2D = preload("res://assets/shared/ui/portrait_ewen.png")
const HERO_CARRY_WOOD: Texture2D = preload("res://assets/shared/units/ewen_carry_wood.png")
const HERO_CARRY_GOLD: Texture2D = preload("res://assets/shared/units/ewen_carry_gold.png")
const HERO_CARRY_METAL: Texture2D = preload("res://assets/shared/units/ewen_carry_metal.png")
const HERO_CARRY_STONE: Texture2D = preload("res://assets/shared/units/ewen_carry_stone.png")
const HERO_CARRY_MEAT: Texture2D = preload("res://assets/shared/units/ewen_carry_meat.png")
const HERO_CARRY_BERRIES: Texture2D = preload("res://assets/shared/units/ewen_carry_berries.png")
const HERO_CARRY_FISH: Texture2D = preload("res://assets/shared/units/ewen_carry_fish.png")
const HERO_WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/ewen_walk_e.png"),
	preload("res://assets/shared/units/ewen_walk_se.png"),
	preload("res://assets/shared/units/ewen_walk_s.png"),
	preload("res://assets/shared/units/ewen_walk_sw.png"),
	preload("res://assets/shared/units/ewen_walk_w.png"),
	preload("res://assets/shared/units/ewen_walk_nw.png"),
	preload("res://assets/shared/units/ewen_walk_n.png"),
	preload("res://assets/shared/units/ewen_walk_ne.png"),
]
const HERO_ATTACK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/ewen_attack_e.png"),
	preload("res://assets/shared/units/ewen_attack_se.png"),
	preload("res://assets/shared/units/ewen_attack_s.png"),
	preload("res://assets/shared/units/ewen_attack_sw.png"),
	preload("res://assets/shared/units/ewen_attack_w.png"),
	preload("res://assets/shared/units/ewen_attack_nw.png"),
	preload("res://assets/shared/units/ewen_attack_n.png"),
	preload("res://assets/shared/units/ewen_attack_ne.png"),
]
const HERO_MINE_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/ewen_mine_e.png"),
	preload("res://assets/shared/units/ewen_mine_se.png"),
	preload("res://assets/shared/units/ewen_mine_s.png"),
	preload("res://assets/shared/units/ewen_mine_ne.png"),
	preload("res://assets/shared/units/ewen_mine_n.png"),
]
const HERO_BUILD_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/ewen_build_e.png"),
	preload("res://assets/shared/units/ewen_build_se.png"),
	preload("res://assets/shared/units/ewen_build_s.png"),
	preload("res://assets/shared/units/ewen_build_ne.png"),
	preload("res://assets/shared/units/ewen_build_n.png"),
]
const HERO_DEATH: Texture2D = preload("res://assets/shared/units/ewen_death.png")
const HERO_WAVE: Texture2D = preload("res://assets/shared/units/ewen_wave.png")
## Une vie bien plus longue qu'une partie, en mois.
const LONG_LIFE: float = 1000.0

static var _hero_anims: UnitAnimations = null

static func value(key: String, fallback: Variant) -> Variant:
	return StoryVillage.cfg().get_value("heros", key, fallback)

func _init() -> void:
	super._init()
	carry_textures = {
		ResourceNode.Type.WOOD: HERO_CARRY_WOOD,
		ResourceNode.Type.GOLD: HERO_CARRY_GOLD,
		ResourceNode.Type.METAL: HERO_CARRY_METAL,
		ResourceNode.Type.STONE: HERO_CARRY_STONE,
		ResourceNode.Type.FOOD: HERO_CARRY_MEAT,
		ResourceNode.CARRY_BERRIES: HERO_CARRY_BERRIES,
		Shoal.CARRY_FISH: HERO_CARRY_FISH,
	}
	first_name = str(value("nom", "Ewen"))
	female = bool(value("fille", false))

func _ready() -> void:
	if stats == null:
		stats = UnitStats.roll(class_id)
		stats.values.merge(value("valeurs", {}), true)
	super._ready()
	health.floor_hp = 1.0
	life.lifespan = LONG_LIFE

func _process(delta: float) -> void:
	super._process(delta)
	life.fatigue = 0.0

## Ses forces à la dernière de ces quêtes (progres, dans [heros]) : celles du
## départ, puis ce que chaque quête passée lui a appris.
static func strength_after(quests: Array) -> Dictionary:
	var start: Dictionary = value("valeurs", {})
	var gains: Dictionary = value("progres", {})
	var out: Dictionary = {}
	for quest: String in gains:
		for key: String in gains[quest]:
			out[key] = float(start.get(key, 0.0))
	for quest: String in quests:
		out.merge(gains.get(quest, {}), true)
	return out

## Il a grandi : ses forces changent, sur sa fiche et au combat. Vrai s'il est
## plus fort qu'avant. Une partie d'avant peut au contraire le ramener à son
## niveau.
func grow(strength: Dictionary) -> bool:
	var stronger: bool = false
	for key: String in strength:
		stronger = stronger or float(strength[key]) > stats.get_stat(key)
		stats.values[key] = float(strength[key])
		life.base[key] = float(strength[key])
	health.max_hp = maxf(1.0, stats.get_stat("pv"))
	health.hp = minf(health.hp, health.max_hp)
	return stronger

## « Jeune guerrier » : son surnom, sur sa fiche.
func get_class_label() -> String:
	return str(value("surnom", super.get_class_label()))

## Sa tunique reste blanche sous sa cape rouge : pas la couleur du camp.
func apply_team_color() -> void:
	super.apply_team_color()
	if _sprite != null:
		_sprite.material = null

func _make_animations() -> UnitAnimations:
	if _hero_anims == null:
		_hero_anims = UnitAnimations.new()
		_hero_anims.add_clip(UnitAnimations.IDLE, [HERO_TEXTURE])
		_hero_anims.add_clip(UnitAnimations.WALK, HERO_WALK_TEXTURES, Villager.WALK_FRAMES, Villager.WALK_FPS)
		_hero_anims.add_swing(UnitAnimations.ATTACK, HERO_ATTACK_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		_hero_anims.add_swing(UnitAnimations.MINE, HERO_MINE_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		Villager.add_food_swings(_hero_anims, "ewen")
		_hero_anims.add_swing(UnitAnimations.BUILD, HERO_BUILD_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		_hero_anims.add_clip(UnitAnimations.DEATH, [HERO_DEATH], Villager.DEATH_FRAMES, Villager.DEATH_FPS, false)
		_hero_anims.add_clip(UnitAnimations.WAVE, [HERO_WAVE], Villager.WAVE_FRAMES, Villager.WAVE_FPS)
	return _hero_anims
