extends Human

class_name Knight

## Le chevalier (#47) : l'unité à cheval, produite à l'écurie. Plus rapide
## et plus solide que le soldat (100 PV, attaque 9, défense 4, vitesse 170,
## dans resources/classes.cfg), il riposte toujours et occupe deux places de
## population. Comme tous les humains, il sait aussi récolter et bâtir.
## Ses dessins, au nouveau style (docs/12-direction-artistique.md), sont
## tirés de tools/pixel-art/make_knight_v2.py : le soldat redessiné, assis
## sur un cheval bai sous un caparaçon clair qui prend la couleur du camp.
## Images de 96 × 100, 5 directions dessinées (e, se, s, ne, n) ; le jeu
## retourne les 3 autres.

const TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/knight/knight.png")
const DIRS_5: Array[String] = ["e", "se", "s", "ne", "n"]
const IDLE_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/knight/knight_idle_e.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_idle_se.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_idle_s.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_idle_ne.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_idle_n.png"),
]
const WALK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/knight/knight_walk_e.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_walk_se.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_walk_s.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_walk_ne.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_walk_n.png"),
]
## Coup d'épée depuis la selle : les 6 images du villageois, en 128 × 100.
const ATTACK_TEXTURES: Array[Texture2D] = [
	preload("res://assets/civilizations/bretons/units/knight/knight_attack_e.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_attack_se.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_attack_s.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_attack_ne.png"),
	preload("res://assets/civilizations/bretons/units/knight/knight_attack_n.png"),
]
## Mort : le cheval s'affaisse, jambes pliées (vu de profil, retourné à gauche).
const DEATH_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/knight/knight_death.png")
## Coucou de la main, de face, en selle (22/12).
const WAVE_TEXTURE: Texture2D = preload("res://assets/civilizations/bretons/units/knight/knight_wave.png")
const FRAMES: int = 4
const ATTACK_FRAMES: int = 6
## L'éclat de ses coups (e, se, s, ne, n) : au-delà de la tête du cheval, là
## où se tient l'adversaire.
const IMPACT_POINTS: Array[Vector2] = [Vector2(42, -26), Vector2(34, -14), Vector2(18, -10), Vector2(38, -50), Vector2(18, -66)]
const WALK_FPS: float = 10.0
## Le galop (#300), pour la course et la charge : images de 128 × 100.
const GALLOP_FPS: float = 15.0
## Portrait : bouton de production et toast d'arrivée.
const PORTRAIT: Texture2D = preload("res://assets/civilizations/bretons/units/knight/portrait_knight.png")
## Cadrage : affiché à l'échelle 1, comme les humains à pied ; l'ombre des
## sabots à la ligne 97 de l'image de 100, posée au même endroit que celle
## du villageois (ligne 89 de 92, décalage -41).
const SPRITE_SCALE: float = 1.0
const SPRITE_OFFSET: Vector2 = Vector2(0.0, -45.0)
## Zone de clic sur le cheval et son cavalier (en plus du losange au sol).
const HIT_RECT: Rect2 = Rect2(-32.0, -70.0, 64.0, 74.0)
## L'anneau de sélection est plus large : un cheval tient plus de place.
const RING_SCALE: float = 1.8

static var _shared_anims: UnitAnimations = null

func _init() -> void:
	class_id = "chevalier"
	sprite_scale = SPRITE_SCALE
	sprite_offset = SPRITE_OFFSET
	hit_rect = HIT_RECT
	tool = &"sword"
	impact_points = IMPACT_POINTS

func _ready() -> void:
	super._ready()
	_ring.radii *= RING_SCALE

func _make_animations() -> UnitAnimations:
	if _shared_anims == null:
		_shared_anims = UnitAnimations.new()
		_shared_anims.add_clip(UnitAnimations.IDLE, IDLE_TEXTURES)
		_shared_anims.add_clip(UnitAnimations.WALK, WALK_TEXTURES, FRAMES, WALK_FPS)
		_shared_anims.add_gaits("knight", GALLOP_FPS, GALLOP_FPS)
		_shared_anims.add_swing(UnitAnimations.ATTACK, ATTACK_TEXTURES, Villager.ATTACK_TIMES, Villager.ATTACK_LEAD, Villager.ATTACK_IMPACT)
		_shared_anims.add_clip(UnitAnimations.DEATH, [DEATH_TEXTURE], FRAMES, Villager.DEATH_FPS, false)
		_shared_anims.add_clip(UnitAnimations.WAVE, [WAVE_TEXTURE], FRAMES, Villager.WAVE_FPS)
	return _shared_anims
