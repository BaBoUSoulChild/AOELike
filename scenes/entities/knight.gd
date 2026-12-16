extends Human

class_name Knight

## Le chevalier (#47) : l'unité à cheval, produite à l'écurie. Plus rapide
## et plus solide que le soldat (100 PV, attaque 9, défense 4, vitesse 170,
## dans resources/classes.cfg), il riposte toujours et occupe deux places de
## population. Comme tous les humains, il sait aussi récolter et bâtir.
## Ses dessins, plus grands (96 × 100), sont tirés d'un modèle en volumes
## par tools/pixel-art/make_knight.py : caparaçon et cotte d'armes semés
## d'hermine, heaume, écu aux bandes du Gwenn ha Du. 5 directions dessinées
## (e, se, s, ne, n) ; le jeu retourne les 3 autres.

const TEXTURE: Texture2D = preload("res://assets/shared/units/knight.png")
const DIRS_5: Array[String] = ["e", "se", "s", "ne", "n"]
const IDLE_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/knight_idle_e.png"),
	preload("res://assets/shared/units/knight_idle_se.png"),
	preload("res://assets/shared/units/knight_idle_s.png"),
	preload("res://assets/shared/units/knight_idle_ne.png"),
	preload("res://assets/shared/units/knight_idle_n.png"),
]
const WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/knight_walk_e.png"),
	preload("res://assets/shared/units/knight_walk_se.png"),
	preload("res://assets/shared/units/knight_walk_s.png"),
	preload("res://assets/shared/units/knight_walk_ne.png"),
	preload("res://assets/shared/units/knight_walk_n.png"),
]
## Coup d'épée depuis la selle : levée, taille, fin du geste, garde.
const ATTACK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/shared/units/knight_attack_e.png"),
	preload("res://assets/shared/units/knight_attack_se.png"),
	preload("res://assets/shared/units/knight_attack_s.png"),
	preload("res://assets/shared/units/knight_attack_ne.png"),
	preload("res://assets/shared/units/knight_attack_n.png"),
]
## Mort : le cheval bascule sur le flanc (vu de profil, retourné à gauche).
const DEATH_TEXTURE: Texture2D = preload("res://assets/shared/units/knight_death.png")
const FRAMES: int = 4
const WALK_FPS: float = 10.0
## Portrait : bouton de production et toast d'arrivée.
const PORTRAIT: Texture2D = preload("res://assets/shared/ui/portrait_knight.png")
## Cadrage : pieds du cheval à la ligne 93 de l'image de 100. À l'échelle
## (#127) : 2,5 m du sabot au casque du cavalier.
const SPRITE_SCALE: float = 0.97
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -43.0)
## Zone de clic sur le cheval et son cavalier (en plus du losange au sol).
const HIT_RECT: Rect2 = Rect2(-36.0, -75.0, 72.0, 80.0)
## L'anneau de sélection est plus large : un cheval tient plus de place.
const RING_SCALE: float = 2.0

static var _shared_anims: UnitAnimations = null

func _init() -> void:
	class_id = "chevalier"
	sprite_scale = SPRITE_SCALE
	sprite_offset = SPRITE_OFFSET
	hit_rect = HIT_RECT

func _ready() -> void:
	super._ready()
	_ring.scale = Vector2(RING_SCALE, RING_SCALE)

func _make_animations() -> UnitAnimations:
	if _shared_anims == null:
		_shared_anims = UnitAnimations.new()
		_shared_anims.add_clip(UnitAnimations.IDLE, IDLE_TEXTURES)
		_shared_anims.add_clip(UnitAnimations.WALK, WALK_TEXTURES, FRAMES, WALK_FPS)
		_shared_anims.add_clip(UnitAnimations.ATTACK, ATTACK_TEXTURES, FRAMES, Villager.ATTACK_FPS, false)
		_shared_anims.add_clip(UnitAnimations.DEATH, [DEATH_TEXTURE], FRAMES, Villager.DEATH_FPS, false)
	return _shared_anims
