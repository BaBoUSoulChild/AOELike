extends Villager

class_name Artisan

## L'artisan (#54) : le bâtisseur de métier. Décision du PO : tous les humains
## savent tout faire ; l'artisan ne diffère du villageois que par ses valeurs
## (resources/classes.cfg : construction 10, intelligence 6, récolte 4) et
## par ses dessins. Il bâtit 10 fois plus vite, répare 10 fois plus vite
## (5 PV/s), et ses fondations sont solides (maîtrise 80 %, #55).
##
## Il hérite du villageois pour être commandé de la même façon (sélection,
## récolte, construction, réparation, combat, refuge) ; seuls ses dessins
## changent. Tenue : chemise bleu ardoise et tablier de cuir, tirés des
## dessins du villageois par tools/pixel-art/make_artisan.py.

const TEX_IDLE: Texture2D = preload("res://assets/shared/units/artisan.png")
const TEX_CARRY: Dictionary = {
	ResourceNode.Type.WOOD: preload("res://assets/shared/units/artisan_carry_wood.png"),
	ResourceNode.Type.GOLD: preload("res://assets/shared/units/artisan_carry_gold.png"),
	ResourceNode.Type.STONE: preload("res://assets/shared/units/artisan_carry_stone.png"),
	ResourceNode.Type.FOOD: preload("res://assets/shared/units/artisan_carry_meat.png"),
	ResourceNode.CARRY_BERRIES: preload("res://assets/shared/units/artisan_carry_berries.png"),
}
## Mêmes bandes d'images que le villageois (4 images de 64x92 par direction).
const ARTISAN_WALK: Array[Texture2D] = [
	preload("res://assets/shared/units/artisan_walk_e.png"),
	preload("res://assets/shared/units/artisan_walk_se.png"),
	preload("res://assets/shared/units/artisan_walk_s.png"),
	preload("res://assets/shared/units/artisan_walk_sw.png"),
	preload("res://assets/shared/units/artisan_walk_w.png"),
	preload("res://assets/shared/units/artisan_walk_nw.png"),
	preload("res://assets/shared/units/artisan_walk_n.png"),
	preload("res://assets/shared/units/artisan_walk_ne.png"),
]
## Le coup de marteau : le même geste que le coup de hache du villageois.
const ARTISAN_ATTACK: Array[Texture2D] = [
	preload("res://assets/shared/units/artisan_attack_e.png"),
	preload("res://assets/shared/units/artisan_attack_se.png"),
	preload("res://assets/shared/units/artisan_attack_s.png"),
	preload("res://assets/shared/units/artisan_attack_sw.png"),
	preload("res://assets/shared/units/artisan_attack_w.png"),
	preload("res://assets/shared/units/artisan_attack_nw.png"),
	preload("res://assets/shared/units/artisan_attack_n.png"),
	preload("res://assets/shared/units/artisan_attack_ne.png"),
]
const ARTISAN_DEATH: Texture2D = preload("res://assets/shared/units/artisan_death.png")
## Portrait du toast « Nouvel artisan » et du bouton de production.
const PORTRAIT: Texture2D = preload("res://assets/shared/ui/portrait_artisan.png")

## Un seul jeu d'animations, partagé par tous les artisans.
static var _artisan_anims: UnitAnimations = null

func _init() -> void:
	class_id = "artisan"
	carry_textures = TEX_CARRY.duplicate()

func _make_animations() -> UnitAnimations:
	if _artisan_anims == null:
		_artisan_anims = UnitAnimations.new()
		_artisan_anims.add_clip(UnitAnimations.IDLE, [TEX_IDLE])
		_artisan_anims.add_clip(UnitAnimations.WALK, ARTISAN_WALK, WALK_FRAMES, WALK_FPS)
		_artisan_anims.add_clip(UnitAnimations.ATTACK, ARTISAN_ATTACK, ATTACK_FRAMES, ATTACK_FPS, false)
		_artisan_anims.add_clip(UnitAnimations.DEATH, [ARTISAN_DEATH], DEATH_FRAMES, DEATH_FPS, false)
	return _artisan_anims
