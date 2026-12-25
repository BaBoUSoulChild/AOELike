extends CharacterBody2D

class_name Unit

## Socle commun à tous les personnages (#37) : déplacement, orientation,
## contournement des bâtiments, écartement doux, sélection, camp, et
## affichage selon un jeu d'animations. Les familles Human (récolte, dépôt)
## et Animal (errance) s'appuient dessus ; une classe concrète (Villager…)
## ne fournit que ses dessins et ses valeurs.

signal selected(unit: Unit)
## Mort (#38) : le jeu le retire de la sélection et de la population.
signal died(unit: Unit)
## Touché par un ennemi (#39) : le jeu prévient le joueur.
signal attacked(unit: Unit, attacker: Unit)
## Peureux entré dans un abri (#39) : le narrateur l'explique (#82).
signal sheltered(unit: Unit)
## Épuisé, il s'arrête pour se reposer (#65) ; puis il se relève.
signal exhausted(unit: Unit)
signal rested(unit: Unit)
## Il entre en souffrance (#68) : blessé, épuisé ou en mauvaise santé.
signal suffering_started(unit: Unit)
## Remis sur pied (#119) : gravement blessé, il a retrouvé tous ses PV.
signal healed(unit: Unit)

## États. GDScript ne permet pas d'étendre une énumération dans une classe
## fille : les états propres aux familles (récolte, dépôt) sont déclarés ici.
## SIEGING (#56) : il attaque un bâtiment.
enum State { FREE, GOING_TO_RES, COLLECTING, GOING_TO_DEPOT, ATTACKING, FLEEING, DEAD, GOING_TO_REPAIR, REPAIRING, GOING_TO_BUILD, BUILDING, RESTING, TRAINING, SIEGING }

## Camps (#39, #56, #93) : deux camps différents sont ennemis. Les règles ne
## sont jamais écrites pour un camp en particulier.
enum Faction { PLAYER, WILD, ENEMY }

## Vitesse au sol, en mètres par seconde (#124) : la même dans toutes les
## directions, quelle que soit la forme des tuiles à l'écran.
@export var move_speed: float = 4.0
@export var faction: Faction = Faction.PLAYER
## Classe du personnage dans resources/classes.cfg (#62) ; vide = pas de
## fiche (unité de test), il garde alors les valeurs du code.
@export var class_id: String = ""

## Taille d'un personnage au sol (losange de collision, demi-largeur et
## demi-hauteur).
const BODY_HALF: Vector2 = Vector2(22.0, 11.0)
## Espace personnel : arrêtés ou au travail, deux personnages plus proches
## que ce losange (un corps) s'écartent doucement l'un de l'autre.
const PERSONAL_SPACE: Vector2 = BODY_HALF * 2.0
const SEPARATION_SPEED: float = 40.0
## Groupe de tous les personnages (pour l'écartement doux).
const UNIT_GROUP: StringName = &"units"
## Contournement des bâtiments : le pied n'entre jamais dans l'emprise agrandie
## d'un demi-corps (il serait dessiné sur les murs ou le toit). Il passe par
## les coins de l'emprise agrandie d'un corps entier et d'une petite marge.
const AVOID_CORE_BODY: float = 0.5
const AVOID_MARGIN: Vector2 = Vector2(4.0, 2.0)
## Couches physiques : les personnages ne se bloquent pas entre eux, mais
## resteront arrêtés par les futurs obstacles placés sur la couche 1.
const LAYER_OBSTACLES: int = 1
const LAYER_UNITS: int = 2

## Rayon au sol de l'anneau de sélection, en pixels.
const RING_RADIUS: float = 25.0
const TEAM_SHADER: Shader = preload("res://scenes/entities/team_color.gdshader")
## Silhouette (#168) : caché par un arbre ou un bâtiment, le personnage se
## redessine par-dessus, en couleur unie de son camp, à 60 % d'opacité.
const SILHOUETTE_SHADER: Shader = preload("res://scenes/entities/silhouette.gdshader")
const SILHOUETTE_ALPHA: float = 0.6
## Au-dessus des arbres et des bâtiments (z 0), sous les barres de vie (10).
const SILHOUETTE_Z: int = 4

## Coup reçu (#38) : bref clignotement rouge, et le corps recule un peu,
## à l'opposé de l'attaquant (#40).
const FLASH_TIME: float = 0.15
const FLASH_COLOR: Color = Color(1.0, 0.35, 0.35)
const RECOIL: float = 3.0
## Mort (#38) : sans dessin de mort, il tombe sur le côté ; le corps reste au
## sol, puis s'efface.
const FALL_TIME: float = 0.4
const CORPSE_TIME: float = 10.0
const CORPSE_FADE: float = 1.0
const CORPSE_TINT: Color = Color(0.7, 0.66, 0.66)

## Combat (#39). Une tuile, en losange : portée et vue, écrites en mètres
## dans la fiche, deviennent des tuiles (Echelle, #124).
const TILE_DIAMOND: Vector2 = Vector2(128.0, 64.0)
## Corps à corps : les deux corps se touchent, à une petite marge près.
const MELEE_REACH: Vector2 = BODY_HALF * 2.0 + Vector2(8.0, 4.0)
## Un coup porté : élan du corps (sans dessin d'attaque) ou dessin d'attaque,
## rejoué à chaque coup ; entre deux coups, sa dernière image (la garde) reste
## affichée tant qu'il se bat sur place.
const SWING_TIME: float = 0.3
const LUNGE: float = 6.0
## Cible d'un ordre d'attaque : son anneau clignote en rouge.
const MARK_TIME: float = 0.6
const MARK_COLOR: Color = Color(1.0, 0.3, 0.25)
## Au doigt, il a reçu un ordre et n'est plus sélectionné (20/12) : son
## anneau s'efface en ce temps, pour confirmer l'ordre.
const ORDER_FADE_TIME: float = 0.7
## Peureux à l'abri : il ressort après ce temps sans danger.
const CALM_TIME: float = 2.0
## Fuite sans abri : distance parcourue à l'opposé de l'attaquant.
const FLEE_DISTANCE: float = 192.0

## Zone de clic sur le corps (en plus du losange au sol), calée sur le dessin.
var hit_rect: Rect2 = Rect2(-16.0, -50.0, 32.0, 54.0)
var sprite_scale: float = 0.7
var sprite_offset: Vector2 = Vector2(0.0, -40.0)
## Sans aucun dessin, le personnage est un rectangle de cette couleur, posé
## sur ses pieds (principe du PO : le jeu n'attend pas les dessins).
var placeholder_color: Color = Color(0.55, 0.55, 0.6)
var placeholder_size: Vector2 = Vector2(24.0, 40.0)
## Valeurs d'une unité sans fiche (unité de test).
var default_hp: float = 10.0
var default_attack: float = 1.0
var default_cadence: float = 1.5
## Mort sans dessin : un humain tombe sur le côté ; un animal s'affaisse
## (son rectangle s'aplatit au sol).
var falls_over: bool = true

## Allure : 1 = vitesse normale (un animal qui erre marche plus lentement).
var speed_factor: float = 1.0
## Le déplacement en cours a été ordonné par le joueur (#46).
var _move_ordered: bool = false
var is_selected: bool = false
## Sa fiche de caractéristiques, tirée une seule fois à sa création.
var stats: UnitStats = null
## Ses points de vie (#38).
var health: Health = null
## Sa vie (#64) : âge, espérance de vie, expérience.
var life: Life = null
## Mort de vieillesse (#64), pas sous les coups.
var died_of_age: bool = false
## Secondes depuis le dernier coup reçu (#119) : pas de guérison au combat.
var calm_time: float = 999.0
## Gravement blessé (sous la moitié de ses PV) depuis sa dernière guérison
## complète (#119) : sa remise sur pied se raconte.
var _badly_hurt: bool = false
## Centre de la Maison commune (#119) : près d'elle, on guérit plus vite.
## Réglé par la partie ; Vector2.INF sans Maison commune.
static var care_point: Vector2 = Vector2.INF
## Faux : il n'a pas de vie (#64) : ni âge, ni fatigue, ni faim. Ainsi des
## pillards d'une vague (#79), qui ne vivent pas au village.
var has_life: bool = true
var anims: UnitAnimations = null
var _state: State = State.FREE
var _target: Vector2 = Vector2.ZERO
var _moving: bool = false
## Petit décalage propre à chaque personnage : deux personnages envoyés au
## même endroit n'empruntent pas exactement le même chemin.
var _spread: Vector2 = Vector2.ZERO

var _sprite: Sprite2D
## La silhouette (#168), créée la première fois qu'il est caché.
var _ghost: Sprite2D = null
var _ring: SelectionRing
var _placeholder: Polygon2D = null
var _clip_name: StringName = &""
var _anim_time: float = 0.0
var _facing_left: bool = false
## Dernière direction de marche (secteur de 45°, 0 = est, sens horaire).
var _sector: int = 2
var _hp_bar: HealthBar
## Fatigue (#65) : une petite barre sous la barre de vie quand il est
## sélectionné, et des « z » au-dessus de lui quand il se repose, épuisé.
var _fatigue_bar: HealthBar
var _zzz: Label
## En souffrance (#68) : un petit « ! » orange au-dessus de lui.
var _suffer_mark: Label
var _was_suffering: bool = false
const SUFFER_COLOR: Color = Color(1.0, 0.55, 0.2)
## Au repos, épuisé : assis (humains) ou allongé (animaux), le corps tassé.
const REST_SQUASH: float = 0.78
const FATIGUE_COLOR: Color = Color(0.45, 0.65, 1.0)
var _flash: float = 0.0
var _recoil_dir: Vector2 = Vector2.ZERO
var _death_time: float = 0.0
## Combat (#39)
var _attack_target: Unit = null
## Ordre du joueur (il attend ensuite) ou riposte et charge (il reprend sa tâche).
var _attack_ordered: bool = false
var _chase_limit: float = 1.0
var _cooldown: float = 0.0
var _swing: float = 0.0
## Coucou de la main (demande du PO, 21/12) : le temps qu'il reste à le faire.
## Choisi seul d'un clic ou d'un tap, il fait coucou pendant le zoom : 8
## images du geste (6 par seconde), autant que les 8 syllabes du babil ; plus
## court depuis le 22/12, pour ne pas gêner le jeu.
const WAVE_TIME: float = 8.0 / 6.0
## Sans dessin du coucou : de petits sauts, de cette hauteur en pixels.
const WAVE_HOP: float = 4.0
var wave_left: float = 0.0
var _strike_dir: Vector2 = Vector2.RIGHT
## L'éclat des coups d'outil (21/12) : où tombe le coup, depuis son pied, par
## vue dessinée (e, se, s, ne, n) ; vide : pas d'éclat (animaux, sorcière).
var impact_points: Array[Vector2] = []
var tool: StringName = &""
var _spark: HitSpark = null
var _spark_in: float = 0.0
var _spark_tool: StringName = &""
## Le dessin du coup en cours : il garde son outil jusqu'au bout, même si le
## travail vient de finir.
var _swing_name: StringName = UnitAnimations.ATTACK
var _spark_at: Vector2 = Vector2.ZERO
## La fente : de combien le dessin avance vers la cible pendant le coup, pour
## que l'outil la touche (le bûcheron se tient à deux pas du tronc).
var _step: Vector2 = Vector2.ZERO
## Vrai pendant l'élan, juste avant le coup.
var _winding: bool = false
var _mark: float = 0.0
## L'anneau qui s'efface après un ordre au doigt (20/12).
var _order_fade: float = 0.0
var _threat: Unit = null
var _refuge: Vector2 = Vector2.ZERO
var _refuge_reach: Vector2 = Vector2.ZERO
var _refuge_is_building: bool = false
## Le bâtiment où il s'est réfugié en fuyant (la Maison commune).
var _refuge_node: Node2D = null
var _sheltered: bool = false
var _calm: float = 0.0
## Tâche interrompue par une riposte ou une fuite, reprise ensuite.
var _has_task_saved: bool = false
var _saved_state: State = State.FREE
var _saved_target: Vector2 = Vector2.ZERO
var _saved_moving: bool = false
var _saved_siege: Node2D = null
## Bâtiment qu'il attaque (#56).
var _siege_target: Node2D = null
## Vigilant (#56) : arrêté, il attaque de lui-même un ennemi qu'il voit
## (jamais la faune). Les soldats, les archers et les chevaliers (classes.cfg).
var vigilant: bool = false
var _watch_timer: float = 0.0
## Assaut (#56, #79) : il marche sur ce point et attaque en chemin les
## ennemis et les bâtiments ennemis qu'il voit ; arrivé, il s'en prend au
## bâtiment ennemi le plus proche.
var _raiding: bool = false
var _raid_goal: Vector2 = Vector2.ZERO
## Le chemin en cours (#131) : ses virages, le prochain à atteindre, la
## destination pour laquelle il a été calculé et l'état de la grille alors.
var _path := PackedVector2Array()
var _path_i: int = 0
var _path_goal: Vector2 = Vector2.INF
var _path_version: int = -1
## Une destination qui bouge de plus de tant de pixels (une cible qui fuit)
## fait recalculer le chemin ; un virage est atteint à tant de pixels.
const REPLAN_PX: float = 32.0
## Ce déplacement-ci va tout droit, sans chemin (un sanglier qui flâne entre
## les troncs de son bosquet) ; tout nouvel ordre l'efface.
var direct_walk: bool = false
const WAYPOINT_PX: float = 3.0

## Index spatial des personnages de la partie en cours (#130) : chacun s'y
## range en entrant dans la scène et change de case en marchant. L'écartement
## doux ne regarde plus que ses voisins, au lieu de tous les personnages de
## la carte.
static var crowd: SpatialGrid = null
## Ce que montre la caméra, avec une marge (#130) : hors de ce rectangle, un
## personnage « dort » : il vit, marche et travaille, mais son dessin n'est
## plus animé. Vide : tout le monde est animé (les tests, par défaut).
static var awake_rect: Rect2 = Rect2()

func _enter_tree() -> void:
	if crowd != null:
		crowd.add(self)

func _exit_tree() -> void:
	if crowd != null:
		crowd.remove(self)

## Vrai si son dessin est animé : à l'écran, ou quand rien ne dort.
func is_awake() -> bool:
	return awake_rect.size == Vector2.ZERO or awake_rect.has_point(position)

func _ready() -> void:
	collision_layer = LAYER_UNITS
	collision_mask = LAYER_OBSTACLES
	add_to_group(UNIT_GROUP)
	_spread = Vector2(randf_range(-12.0, 12.0), randf_range(-6.0, 6.0))
	if stats == null and class_id != "":
		stats = UnitStats.roll(class_id)
	if stats != null:
		_apply_stats()
		if life == null and has_life:
			life = Life.new(stats)
	if life != null and not life.lifespan_reached.is_connected(die_of_old_age):
		life.lifespan_reached.connect(die_of_old_age)
	if health == null:
		health = Health.new()
		health.name = "Health"
		health.setup(stats.get_stat("pv") if stats != null else default_hp)
		add_child(health)
		health.hurt.connect(_on_hurt)
		health.died.connect(_on_died)
	if anims == null:
		anims = _make_animations()
	_build_visuals()

## Les systèmes lisent la fiche au lieu de chiffres écrits dans le code.
func _apply_stats() -> void:
	move_speed = stats.get_stat("vitesse")
	vigilant = stats.vigilant

## Nom affiché (panneau de sélection) : le prénom pour un humain (#83).
func get_display_name() -> String:
	return get_class_label()

## Nom de sa classe (« Villageois », « Sanglier »).
func get_class_label() -> String:
	return stats.display_name if stats != null else "Unité"

## Pour accorder les textes (#83) : vrai pour une fille.
func is_female() -> bool:
	return false

## Valeurs des textes qui parlent de lui (#83) : {nom}, {e}, {il}, {Il}.
func name_vars() -> Dictionary:
	var f: bool = is_female()
	return {"nom": get_display_name(), "e": "e" if f else "", "il": "elle" if f else "il", "Il": "Elle" if f else "Il"}

## À redéfinir : le jeu d'animations de la classe (null = rectangle).
func _make_animations() -> UnitAnimations:
	return null

func _build_visuals() -> void:
	_ring = SelectionRing.new()
	_ring.radii = Vector2(RING_RADIUS, RING_RADIUS)
	add_child(_ring)

	_sprite = Sprite2D.new()
	_sprite.scale = Vector2(sprite_scale, sprite_scale)
	_sprite.offset = sprite_offset
	add_child(_sprite)
	apply_team_color()

	if anims == null or not anims.has_clip(UnitAnimations.IDLE):
		var h: Vector2 = Vector2(placeholder_size.x / 2.0, placeholder_size.y)
		_placeholder = Polygon2D.new()
		_placeholder.color = placeholder_color
		_placeholder.polygon = PackedVector2Array([Vector2(-h.x, -h.y), Vector2(h.x, -h.y),
			Vector2(h.x, 0.0), Vector2(-h.x, 0.0)])
		add_child(_placeholder)
		_sprite.visible = false
		hit_rect = Rect2(-h.x, -h.y, placeholder_size.x, h.y + 4.0)

	var coll := CollisionPolygon2D.new()
	coll.polygon = _make_diamond(BODY_HALF.x, BODY_HALF.y)
	add_child(coll)

	_hp_bar = HealthBar.new(32.0)
	_hp_bar.position = Vector2(0.0, hit_rect.position.y - 8.0)
	_hp_bar.visible = false
	add_child(_hp_bar)
	_fatigue_bar = HealthBar.new(32.0)
	_fatigue_bar.fixed_color = FATIGUE_COLOR
	_fatigue_bar.position = _hp_bar.position + Vector2(0.0, HealthBar.HEIGHT + 2.0)
	_fatigue_bar.visible = false
	add_child(_fatigue_bar)
	_zzz = Label.new()
	_zzz.text = "z z z"
	_zzz.add_theme_font_size_override("font_size", 13)
	_zzz.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	_zzz.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.2))
	_zzz.add_theme_constant_override("outline_size", 3)
	_zzz.position = Vector2(-4.0, hit_rect.position.y - 26.0)
	_zzz.z_index = 10
	_zzz.visible = false
	add_child(_zzz)
	_suffer_mark = Label.new()
	_suffer_mark.text = "!"
	_suffer_mark.add_theme_font_size_override("font_size", 16)
	_suffer_mark.add_theme_color_override("font_color", SUFFER_COLOR)
	_suffer_mark.add_theme_color_override("font_outline_color", Color(0.15, 0.05, 0.0))
	_suffer_mark.add_theme_constant_override("outline_size", 4)
	_suffer_mark.position = Vector2(-22.0, hit_rect.position.y - 24.0)
	_suffer_mark.z_index = 10
	_suffer_mark.visible = false
	add_child(_suffer_mark)

## Couleur de camp (#56) : les tissus clairs du dessin prennent la couleur
## du camp, s'il en a une (factions.cfg). Seuls les combattants la portent
## (couleur_de_camp dans classes.cfg) : les villageois gardent leurs habits.
func apply_team_color() -> void:
	if _sprite == null:
		return
	var wears: bool = class_id != "" and bool(UnitStats.class_sheet(class_id).get("couleur_de_camp", false))
	if not wears or not Factions.has_color(faction):
		_sprite.material = null
		return
	var mat := ShaderMaterial.new()
	mat.shader = TEAM_SHADER
	mat.set_shader_parameter("team_color", Factions.color_of(faction))
	_sprite.material = mat
	if _placeholder != null:
		_placeholder.color = Factions.color_of(faction)

## La couleur de camp de son dessin (blanc sans couleur), pour les tests.
func team_color() -> Color:
	if _sprite == null or _sprite.material == null:
		return Color.WHITE
	return (_sprite.material as ShaderMaterial).get_shader_parameter("team_color")

func _make_diamond(half_w: float, half_h: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(0.0, -half_h), Vector2(half_w, 0.0),
		Vector2(0.0, half_h), Vector2(-half_w, 0.0),
	])

func _process(delta: float) -> void:
	if _state == State.DEAD:
		_update_death(delta)
		return
	if life != null:
		# à bout de forces (#65) : il s'arrête avant de faire un pas de plus
		if Life.gauges and life.is_exhausted() and can_collapse_from_fatigue():
			start_rest()
		life.hp_ratio = health.ratio()
		life.tick(delta, current_activity(), rest_factor())
		if _state == State.DEAD:
			return
		_update_suffering(delta)
	_flash = maxf(0.0, _flash - delta)
	_swing = maxf(0.0, _swing - delta)
	wave_left = maxf(0.0, wave_left - delta)
	_mark = maxf(0.0, _mark - delta)
	_order_fade = maxf(0.0, _order_fade - delta)
	# le séisme (#74) : il a perdu l'équilibre, il ne bouge plus un moment ;
	# la tornade (#75) : il vole, puis il retombe
	if stun_left > 0.0:
		stun_left = maxf(0.0, stun_left - delta)
		_update_fling(delta)
	else:
		_update_state(delta)
	_update_ruin_view(delta)
	if crowd != null:
		crowd.update(self)
	_separate(delta)
	# hors de l'écran, le dessin n'est plus animé (#130)
	if is_awake():
		_update_sprite(delta)
		_update_overlays()

## Ce qu'il fait en ce moment, pour l'expérience (#64) et la fatigue (#65) :
## combat, fuite, marche ou repos. Les humains y ajoutent leurs métiers.
func current_activity() -> String:
	match _state:
		State.RESTING:
			return Life.REST
		State.ATTACKING, State.SIEGING:
			return Life.FIGHT
		State.FLEEING:
			return Life.FLEE
	return Life.WALK if _moving else Life.REST

# -------------------------------------------------------------------------------
# Fatigue et repos (#65)
# -------------------------------------------------------------------------------
## Efficacité du repos là où il est : ×1,5 la nuit. Les humains y ajoutent
## le lieu (maison, Maison commune, ailleurs).
func rest_factor() -> float:
	return LifeRules.num("fatigue", "repos_nuit", 1.5) if Conditions.darkness >= 0.5 else 1.0

## Peut-il s'effondrer de fatigue maintenant ? Pas en pleine fuite ni au
## combat (les humains), ni s'il se repose déjà.
func can_collapse_from_fatigue() -> bool:
	return _state != State.RESTING and _state != State.DEAD and _state != State.ATTACKING \
		and _state != State.FLEEING

## Épuisé (#65) : il garde sa tâche et s'arrête pour se reposer, jusqu'à
## redescendre à 50 ; puis il la reprend. Un ordre du joueur l'interrompt.
func start_rest() -> void:
	if is_dead():
		return
	if not _has_task_saved:
		_save_task()
	_attack_target = null
	_threat = null
	_state = State.RESTING
	_moving = false
	velocity = Vector2.ZERO
	exhausted.emit(self)

## La souffrance et la guérison (#68, #119) : en assez bonne santé, ses
## blessures guérissent seules, s'il ne se bat pas ; plus vite au repos ou
## près de la Maison commune, bien plus vite à l'hôpital.
func _update_suffering(delta: float) -> void:
	calm_time += delta
	if not Life.gauges:
		return
	if health.ratio() < LifeRules.num("souffrance", "blesse", 0.5):
		_badly_hurt = true
	if health.is_wounded():
		health.heal(healing_rate() * delta)
		if not health.is_wounded() and _badly_hurt:
			_badly_hurt = false
			healed.emit(self)
	elif _badly_hurt:
		_badly_hurt = false
	var suffering: bool = life.is_suffering()
	if suffering and not _was_suffering:
		suffering_started.emit(self)
	_was_suffering = suffering

func is_suffering() -> bool:
	return life != null and life.is_suffering()

## PV regagnés par seconde en ce moment (#119) : rien au combat (il frappe,
## ou un coup depuis moins de « guerison_calme » secondes).
func healing_rate() -> float:
	if life == null or not Life.gauges or health.dead:
		return 0.0
	if _state == State.ATTACKING or calm_time < LifeRules.num("sante", "guerison_calme", 10.0):
		return 0.0
	return life.healing_per_second(healing_boost(), is_cared())

## Blessé et en train de guérir (#119) : pour la fiche.
func is_healing() -> bool:
	return health != null and health.is_wounded() and healing_rate() > 0.0

## Le repos fait guérir plus vite (#119) : inactif, au repos, ou près de la
## Maison commune. Les humains ajoutent l'hôpital.
func healing_boost() -> float:
	var calm: bool = is_idle() or _state == State.RESTING
	if not calm and care_point != Vector2.INF:
		calm = Echelle.ground_distance(position, care_point) <= Distances.metres("village", "guerison", 18.0)
	return LifeRules.num("sante", "guerison_repos", 2.0) if calm else 1.0

## Soigné à l'hôpital (#119) : il guérit même en mauvaise santé.
func is_cared() -> bool:
	return false

func is_resting() -> bool:
	return _state == State.RESTING

## Assez reposé : il se relève et reprend sa tâche (ou attend).
func end_rest() -> void:
	if _state != State.RESTING:
		return
	_leave_shelter()
	_state = State.FREE
	if _has_task_saved:
		_resume_task()
	else:
		stop()
	rested.emit(self)

func _update_rest(_delta: float) -> void:
	if life == null or life.is_rested():
		end_rest()

## L'entraînement (#66) : hauteur du saut du moment (humains).
func training_bounce() -> float:
	return 0.0

## Mort de vieillesse (#64) : il s'allonge paisiblement, sans coup ni cri.
func die_of_old_age() -> void:
	if is_dead() or health == null:
		return
	died_of_age = true
	health.kill()

## Arrêté : libre, sans ordre en cours. Les familles ajoutent leurs états
## « au travail » (récolte).
func is_settled() -> bool:
	return _state == State.FREE and not _moving

## Inactif (#147) : libre et arrêté, sans aucune tâche (ni récolte, ni
## chantier, ni déplacement, ni repos, ni combat).
func is_idle() -> bool:
	return _state == State.FREE and not _moving

## Vrai si l'autre personnage est d'un camp ennemi.
func is_hostile_to(other: Unit) -> bool:
	return other != null and other.faction != faction

# -------------------------------------------------------------------------------
# Points de vie et mort (#38)
# -------------------------------------------------------------------------------
## Un coup : renvoie les PV vraiment retirés (0 s'il est déjà mort).
func take_damage(amount: float, source: Node = null) -> float:
	return health.take_damage(amount, source)

func is_dead() -> bool:
	return _state == State.DEAD

func _on_hurt(_amount: float, source: Node) -> void:
	_flash = FLASH_TIME
	calm_time = 0.0
	# un coup réveille celui qui se repose (#65), encore épuisé
	if _state == State.RESTING:
		_leave_shelter()
		_state = State.FREE
	var from := source as Node2D
	_recoil_dir = Vector2.ZERO
	if from != null and from.position != position:
		_recoil_dir = (position - from.position).normalized()
	var attacker := source as Unit
	if not health.dead and attacker != null and _is_valid_target(attacker):
		attacked.emit(self, attacker)
		_react_to_attack(attacker)

## Il s'arrête, quitte la foule et la sélection ; le corps reste au sol.
func _on_died(_source: Node) -> void:
	stop()
	_state = State.DEAD
	_attack_target = null
	_siege_target = null
	_raiding = false
	_threat = null
	_death_time = 0.0
	_flash = 0.0
	remove_from_group(UNIT_GROUP)
	collision_layer = 0
	set_selected(false)
	_hp_bar.visible = false
	_clip_name = &""
	_zzz.visible = false
	_fatigue_bar.visible = false
	_suffer_mark.visible = false
	died.emit(self)

## Barre de vie (quand il est sélectionné ou blessé) et anneau : doré
## s'il est sélectionné, rouge un instant s'il est la cible d'un ordre.
func _update_overlays() -> void:
	_hp_bar.visible = is_selected or health.is_wounded()
	if _hp_bar.visible:
		_hp_bar.set_ratio(health.ratio())
	_fatigue_bar.visible = is_selected and Life.gauges and life != null and life.fatigue >= 1.0
	if _fatigue_bar.visible:
		_fatigue_bar.set_ratio(life.fatigue / 100.0)
	_suffer_mark.visible = _was_suffering
	_zzz.visible = _state == State.RESTING
	if _zzz.visible:
		_zzz.modulate.a = 0.55 + 0.45 * sin(Time.get_ticks_msec() / 400.0)
	_ring.visible = is_selected or _mark > 0.0 or _order_fade > 0.0
	_ring.modulate = MARK_COLOR if _mark > 0.0 and not is_selected else Color.WHITE
	if not is_selected and _mark <= 0.0 and _order_fade > 0.0:
		_ring.modulate.a = _order_fade / ORDER_FADE_TIME
	# la nuit (#57), l'anneau garde sa couleur du jour : bien visible
	if _ring.visible:
		_ring.self_modulate = Conditions.compensation()

## Chute (ou dessin de mort), corps au sol, puis effacement.
func _update_death(delta: float) -> void:
	_death_time += delta
	velocity = Vector2.ZERO
	var body: Node2D = _placeholder if _placeholder != null else _sprite
	body.position = Vector2.ZERO  # ni élan ni recul une fois à terre
	if _placeholder == null and anims.has_clip(UnitAnimations.DEATH):
		var clip: UnitAnimations.Clip = anims.get_clip(UnitAnimations.DEATH)
		var picked: Array = UnitAnimations.pick(clip, _sector, _facing_left)
		_show(picked[0], clip.frames, UnitAnimations.frame_at(clip, _death_time), picked[1])
	else:
		var fall: float = ease(clampf(_death_time / FALL_TIME, 0.0, 1.0), 0.5)
		if falls_over:
			body.rotation = (-1.0 if _facing_left else 1.0) * PI / 2.0 * fall
		else:
			body.scale.y = 1.0 - 0.65 * fall
	body.modulate = CORPSE_TINT
	if _death_time > CORPSE_TIME:
		modulate.a = clampf(1.0 - (_death_time - CORPSE_TIME) / CORPSE_FADE, 0.0, 1.0)
		if modulate.a <= 0.0:
			queue_free()

# -------------------------------------------------------------------------------
# Machine d'états commune
# -------------------------------------------------------------------------------
func _update_state(delta: float) -> void:
	match _state:
		State.FREE:
			if _moving and _move_towards(_target, delta, Vector2.ZERO):
				_moving = false
			_watch(delta)
		State.ATTACKING:
			_update_attack(delta)
		State.SIEGING:
			_update_siege(delta)
		State.FLEEING:
			_update_flee(delta)
		State.RESTING:
			_update_rest(delta)

## Ordre de déplacement : toute tâche en cours s'arrête.
func move_to(world_pos: Vector2) -> void:
	if is_dead():
		return
	_leave_shelter()
	_attack_target = null
	_siege_target = null
	_has_task_saved = false
	_state = State.FREE
	_target = _outside_buildings(world_pos)
	# pas dans l'eau (#73) : il s'arrête sur la rive
	if PathGrid.current != null:
		_target = PathGrid.current.dry_point(_target, position)
		# ni sur une digue : à son pied, de son côté
		if PathGrid.current.is_wall_at(_target):
			var foot: Vector2i = PathGrid.current.nearest_free(PathGrid.cell_of(_target), PathGrid.SNAP_RADIUS,
				PathGrid.cell_space(position))
			_target = PathGrid.cell_center(foot) if foot.x >= 0 else position
	_moving = true
	_move_ordered = false
	_forget_path()

## Ordre de déplacement donné par le joueur (#46, décision du PO, comme dans
## Age of Empires II) : il passe avant la riposte. Un courageux attaqué en
## chemin continue sans se retourner ; arrivé, s'il est encore attaqué, il
## riposte.
func order_move(world_pos: Vector2) -> void:
	move_to(world_pos)
	_raiding = false
	_move_ordered = not is_dead()

## Vrai pendant un déplacement ordonné par le joueur, jusqu'à l'arrivée.
func is_move_ordered() -> bool:
	return _move_ordered and _moving and _state == State.FREE

## Arrête tout mouvement et toute tâche.
func stop() -> void:
	if is_dead():
		return
	_leave_shelter()
	_attack_target = null
	_siege_target = null
	_threat = null
	_state = State.FREE
	_moving = false
	velocity = Vector2.ZERO
	_forget_path()

# -------------------------------------------------------------------------------
# Combat (#39) : attaque, poursuite, riposte, fuite
# -------------------------------------------------------------------------------
func get_attack() -> float:
	return (stats.get_stat("attaque") if stats != null else default_attack) * efficiency()

## Blessé (moins de la moitié de ses PV), il marche 20 % moins vite (#68).
func wound_slowdown() -> float:
	if life != null and Life.gauges and life.is_wounded():
		return 1.0 - LifeRules.num("souffrance", "vitesse_blesse", 0.2)
	return 1.0

## Ce qui freine ou aide ses forces en ce moment : la fatigue (#65), la
## santé (#68).
func efficiency() -> float:
	return life.efficiency() if life != null and Life.gauges else 1.0

func get_defense() -> float:
	return stats.get_stat("defense") if stats != null else 0.0

## Secondes entre deux coups (0 = n'attaque pas).
func get_cadence() -> float:
	return stats.get_stat("cadence") if stats != null else default_cadence

## Portée d'attaque, en losange autour de lui.
func get_reach() -> Vector2:
	return MELEE_REACH + TILE_DIAMOND * Echelle.tiles(stats.get_stat("portee") if stats != null else 0.0)

## Ce qu'il voit, en losange autour de lui (12 m sans fiche, au moins une tuile).
func get_sight() -> Vector2:
	# le brouillard réduit la vue (#58)
	var metres: float = (stats.get_stat("vision") if stats != null else 12.0) * Conditions.sight
	return TILE_DIAMOND * maxf(1.0, Echelle.tiles(metres))

func can_attack() -> bool:
	return get_attack() > 0.0 and get_cadence() > 0.0

## Courageux : il riposte. Peureux : il fuit. Tiré une fois (fiche, #62).
func is_brave() -> bool:
	return stats == null or stats.brave

## Peut-on le viser ? Ni mort, ni à l'abri dans un bâtiment.
func is_targetable() -> bool:
	return not is_dead() and not _sheltered

func is_sheltered() -> bool:
	return _sheltered

func get_attack_target() -> Unit:
	return _attack_target if _state == State.ATTACKING else null

## Ordre reçu au doigt, puis désélectionné (20/12) : son anneau s'efface
## doucement.
func fade_order_ring() -> void:
	_order_fade = ORDER_FADE_TIME

func is_order_ring_fading() -> bool:
	return _order_fade > 0.0

## Cible d'un ordre du joueur : son anneau clignote en rouge.
func mark_as_target() -> void:
	_mark = MARK_TIME

## Sans type : une cible libérée entre-temps doit pouvoir être refusée ici.
## Vrai pour le petit gibier (#51) : un chasseur envoyé sur lui le suit
## jusqu'au bout, puisqu'il s'arrête pour brouter après chaque fuite.
func is_game() -> bool:
	return false

func _is_valid_target(t: Variant) -> bool:
	if not is_instance_valid(t) or not (t is Unit) or t == self:
		return false
	var u := t as Unit
	return u.is_targetable() and is_hostile_to(u) and u.can_be_reached_by(self) and not is_cut_off(u.position)

## Cet attaquant peut-il l'atteindre ? Un bateau au large, seulement d'un
## autre bateau (#223).
func can_be_reached_by(_attacker: Unit) -> bool:
	return true

## La place qu'il prend, ajoutée à la portée de qui l'attaque : une coque est
## plus longue qu'un corps (#223).
func body_reach() -> Vector2:
	return Vector2.ZERO

## Attaque une cible hostile : il la poursuit, s'arrête à portée et frappe.
## ordered : ordre du joueur, obéi même par un peureux ; ensuite il attend.
## Sinon (riposte, charge), il reprend sa tâche une fois la cible morte ou
## partie. Renvoie faux si l'attaque est impossible.
func attack(target: Unit, ordered: bool = true) -> bool:
	if is_dead() or not can_attack() or not _is_valid_target(target):
		return false
	_leave_shelter()
	if ordered:
		_has_task_saved = false
	elif not _has_task_saved and _state != State.ATTACKING and _state != State.FLEEING:
		_save_task()
	_attack_target = target
	_attack_ordered = ordered
	_state = State.ATTACKING
	_moving = false
	_threat = null
	_forget_path()
	speed_factor = 1.0
	# la poursuite s'arrête si la cible s'éloigne au-delà de sa vue (ou de
	# la distance de départ, si on l'a envoyé plus loin)
	_chase_limit = maxf(1.0, _diamond_norm(target.position - position, get_sight()) + 0.25)
	return true

func _update_attack(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if not _is_valid_target(_attack_target):
		_end_attack()
		return
	var to: Vector2 = _attack_target.position - position
	if _diamond_norm(to, get_sight()) > _chase_limit and not (_attack_ordered and _attack_target.is_game()):
		_end_attack()  # trop loin : il abandonne (sauf un gibier qu'on lui a dit de chasser)
		return
	if not _move_towards(_attack_target.position, delta, get_reach() + _attack_target.body_reach(), _spread * 0.5):
		return  # il poursuit
	_face(to)
	if _cooldown <= 0.0:
		_strike(_attack_target)
		_cooldown = get_cadence()

## Un coup : attaque moins défense, au moins 1.
func _strike(target: Unit) -> void:
	_start_swing(target.position - position)
	target.take_damage(UnitStats.damage(get_attack(), target.get_defense()), self)

## Le geste d'un coup vers `to` : le dessin repart du coup lancé (l'élan
## vient d'être montré), et l'éclat est prévu pour l'image de l'impact.
## `step` : la fente, en pixels.
func _start_swing(to: Vector2, step: float = 0.0) -> void:
	_strike_dir = to.normalized() if to.length_squared() > 0.01 else Vector2.RIGHT
	_swing = SWING_TIME
	_clip_name = &""
	_winding = false
	_step = Vector2.ZERO
	_swing_name = _work_clip()
	var clip: UnitAnimations.Clip = anims.get_clip(_swing_name) if anims != null else null
	if clip == null or clip.lead == 0:
		return
	_swing = clip.strike_time()
	_step = _strike_dir * step
	if clip.impact >= 0 and not impact_points.is_empty() and _swing_tool() != &"":
		var view: Array = UnitAnimations.MIRROR_5[_sector]
		var at: Vector2 = _impact_points()[view[0]]
		_spark_tool = _swing_tool()
		_spark_at = position + _step + (Vector2(-at.x, at.y) if view[1] else at)
		# le dessin ne commence à avancer qu'à l'image suivante
		_spark_in = clip.start_of(clip.impact) - clip.lead_time() + get_process_delta_time()

## Le dessin du coup : celui du coup en cours, sinon celui du prochain.
func _swing_clip() -> StringName:
	return _swing_name if _swing > 0.0 else _work_clip()

## Le dessin de coup de ce qu'il fait : l'attaque ; la pioche pour les
## mineurs, le marteau pour les bâtisseurs (Human).
func _work_clip() -> StringName:
	return UnitAnimations.ATTACK

## Où tombe le coup en cours, par vue.
func _impact_points() -> Array[Vector2]:
	return impact_points

## L'outil en main, pour la couleur de l'éclat.
func _swing_tool() -> StringName:
	return tool

## Au contact, il frappe à son rythme : en garde entre deux coups.
func _is_striking() -> bool:
	return (_state == State.ATTACKING or _state == State.SIEGING) and velocity.length_squared() <= 1.0

## Secondes avant le prochain coup, tant qu'il frappe.
func _next_blow_in() -> float:
	return _cooldown

## La fente au cours du coup : il s'avance, tient le temps de l'impact, puis
## revient.
func _step_ratio() -> float:
	var clip: UnitAnimations.Clip = anims.get_clip(_swing_clip())
	if clip == null or clip.impact < 0:
		return 0.0
	var t: float = clip.lead_time() + clip.strike_time() - _swing
	var hit: float = clip.start_of(clip.impact)
	var back: float = clip.start_of(clip.impact + 1)
	if t < hit:
		return (t - clip.lead_time()) / (hit - clip.lead_time())
	return 1.0 - clampf((t - back) / (clip.start_of(clip.frames - 1) - back), 0.0, 1.0)

func _update_spark(delta: float) -> void:
	if _spark_in <= 0.0:
		return
	_spark_in -= delta
	if _spark_in > 0.0:
		return
	if _spark == null:
		_spark = HitSpark.new()
		add_child(_spark)
	_spark.play(_spark_tool, (get_parent() as Node2D).to_global(_spark_at))

func _end_attack() -> void:
	_attack_target = null
	if not _attack_ordered and _has_task_saved:
		_resume_task()
	else:
		stop()
	_attack_ordered = false

## Réaction à un coup : un courageux riposte, un peureux fuit. Celui qui se
## bat déjà continue (un ordre d'attaque du joueur est obéi, même par un
## peureux). Les familles peuvent la redéfinir (animaux).
func _react_to_attack(attacker: Unit) -> void:
	if _state == State.ATTACKING:
		return
	# à l'assaut d'un bâtiment, seul un courageux se retourne (#56)
	# l'ordre de déplacement d'abord : il ripostera une fois arrivé
	if is_move_ordered() and is_brave():
		return
	if _state == State.FLEEING:
		_threat = attacker
		return
	if is_brave() and can_attack():
		attack(attacker, false)
	else:
		_flee(attacker)

## Fuite : vers le bâtiment le plus proche pour s'y abriter, sinon à
## l'opposé de l'attaquant.
func _flee(attacker: Unit) -> void:
	if not _has_task_saved:
		_save_task()
	_threat = attacker
	_state = State.FLEEING
	_moving = false
	_calm = 0.0
	speed_factor = 1.0
	var refuge: Node2D = _find_refuge()
	_refuge_is_building = refuge != null
	_refuge_node = refuge
	if refuge != null:
		_refuge = refuge.position
		_refuge_reach = refuge.get_footprint_half() + BODY_HALF
	else:
		var away: Vector2 = position - attacker.position
		if away.length_squared() < 0.01:
			away = Vector2.RIGHT
		_refuge = position + away.normalized() * FLEE_DISTANCE
		_refuge_reach = Vector2.ZERO

## Refuge debout le plus proche (la Maison commune, pas une ruine), ou null.
func _find_refuge() -> Node2D:
	var best: Node2D = null
	for node: Node in get_tree().get_nodes_in_group(Building.GROUP):
		var building := node as Node2D
		if not building.has_method("is_refuge") or not building.is_refuge():
			continue
		# on ne s'abrite que chez les siens (#56)
		if int(building.get("faction")) != int(faction):
			continue
		if best == null or position.distance_squared_to(building.position) < position.distance_squared_to(best.position):
			best = building
	return best

## Le danger est passé quand l'attaquant est mort, ou ne l'attaque plus
## depuis CALM_TIME secondes.
func _update_flee(delta: float) -> void:
	var chasing: bool = is_instance_valid(_threat) and not _threat.is_dead() \
		and _threat.get_attack_target() == self
	_calm = 0.0 if chasing else _calm + delta
	if _calm >= CALM_TIME:
		_resume_task()
		return
	if _sheltered:
		return
	if _move_towards(_refuge, delta, _refuge_reach, _spread):
		if _refuge_is_building:
			_enter_shelter()

## Le séisme (#74) : secondes pendant lesquelles il a perdu l'équilibre.
var stun_left: float = 0.0
const STUN_SWAY: float = 0.22

## Il perd l'équilibre ce nombre de secondes ; pas à l'abri. Vrai s'il est
## touché.
func stun(seconds: float) -> bool:
	if is_dead() or _sheltered or seconds <= 0.0:
		return false
	stun_left = maxf(stun_left, seconds)
	return true

func is_stunned() -> bool:
	return stun_left > 0.0

## La tornade (#75) : projeté en l'air, il vole de son point jusqu'à « to »
## en « seconds », en tournoyant, puis reste un moment sonné au sol.
var fling_left: float = 0.0
var _fling_time: float = 0.0
var _fling_from: Vector2 = Vector2.ZERO
var _fling_to: Vector2 = Vector2.ZERO
## La hauteur du vol, en mètres, au plus haut.
const FLING_HEIGHT: float = 2.5
## Sonné après l'atterrissage, en secondes.
const FLING_DAZE: float = 1.0

## Vrai s'il est projeté (pas à l'abri ni mort).
func fling(to: Vector2, seconds: float) -> bool:
	if _sheltered or seconds <= 0.0:
		return false
	_fling_from = position
	_fling_to = to
	_fling_time = seconds
	fling_left = seconds
	stun_left = maxf(stun_left, seconds + FLING_DAZE)
	_forget_path()
	if is_dead():
		# un corps retombe tout de suite à sa place
		position = to
		fling_left = 0.0
	return true

func is_flying() -> bool:
	return fling_left > 0.0

## Le vol : la position glisse vers le point de chute ; le dessin monte et
## redescend (voir _update_sprite).
func _update_fling(delta: float) -> void:
	if fling_left <= 0.0:
		return
	fling_left = maxf(0.0, fling_left - delta)
	position = _fling_from.lerp(_fling_to, 1.0 - fling_left / _fling_time)

## La hauteur du vol en ce moment, en pixels.
func fling_lift() -> float:
	if fling_left <= 0.0 or _fling_time <= 0.0:
		return 0.0
	return sin(PI * (1.0 - fling_left / _fling_time)) * Echelle.height_px(FLING_HEIGHT)

## À l'abri dans le bâtiment : invisible, on ne peut plus le viser.
func _enter_shelter() -> void:
	_sheltered = true
	visible = false
	velocity = Vector2.ZERO
	remove_from_group(UNIT_GROUP)
	sheltered.emit(self)

func _leave_shelter() -> void:
	if not _sheltered:
		return
	_stop_ruin_view()
	_sheltered = false
	visible = true
	add_to_group(UNIT_GROUP)

# -------------------------------------------------------------------------------
# À l'abri dans une ruine (demande du PO, 21/12)
# -------------------------------------------------------------------------------
## Un bâtiment qui tombe en ruine n'a plus de toit et presque plus de murs :
## ceux qui étaient à l'abri dedans (repos dans une maison, refuge, alarme)
## se voient. Ils restent à l'abri (hors d'atteinte, leur repos continue),
## mais on les voit errer au hasard sur le sol de la ruine. On peut les
## sélectionner : un ordre les fait sortir, par où ils étaient entrés.
## Part de l'emprise où ils errent (loin des murs) et vitesse de flânerie.
const RUIN_AREA: float = 0.6
const RUIN_SPEED: float = 0.35
var _in_ruin: bool = false
## Là où il se tenait en entrant : il en ressort par là.
var _ruin_home: Vector2 = Vector2.ZERO
var _ruin_goal: Vector2 = Vector2.ZERO
var _ruin_pause: float = 0.0

## Le bâtiment qui l'abrite en ce moment, ou null. Les humains y ajoutent
## la maison où ils se reposent, l'abri de l'alarme, l'hôpital.
func shelter_building() -> Building:
	if _sheltered and _refuge_is_building and is_instance_valid(_refuge_node):
		return _refuge_node as Building
	return null

## Vrai s'il est à l'abri dans une ruine, visible, à errer.
func is_in_ruin() -> bool:
	return _in_ruin

## Sa place au sol hors du bâtiment : là où il est entré, s'il erre dans
## une ruine (pour l'enregistrement).
func outside_position() -> Vector2:
	return _ruin_home if _in_ruin else position

func _update_ruin_view(delta: float) -> void:
	if not _sheltered or is_dead():
		_stop_ruin_view()
		return
	var b: Building = shelter_building()
	if b == null or not b.is_ruined():
		if _in_ruin:
			_stop_ruin_view()
			visible = false
		return
	if not _in_ruin:
		_in_ruin = true
		_ruin_home = position
		position = ruin_point(b)
		_ruin_goal = position
		_ruin_pause = randf_range(0.3, 1.5)
		visible = true
	# derrière le centre de la ruine, il passerait sous son sol : on le dessine devant
	z_index = 1 if position.y < b.position.y else 0
	velocity = Vector2.ZERO
	if _ruin_pause > 0.0:
		_ruin_pause -= delta
		return
	var to: Vector2 = _ruin_goal - position
	var speed: float = move_speed * RUIN_SPEED * Echelle.pixels_per_ground_metre(to)
	if to.length() <= maxf(1.0, speed * delta):
		position = _ruin_goal
		_ruin_pause = randf_range(0.8, 3.0)
		_ruin_goal = ruin_point(b)
		return
	velocity = to.normalized() * speed
	_face(to)
	position += velocity * delta

## Un point au hasard sur le sol de la ruine, loin des murs.
func ruin_point(b: Building) -> Vector2:
	var half: Vector2 = b.get_footprint_half() * RUIN_AREA
	var a: float = randf_range(-0.5, 0.5)
	var c: float = randf_range(-0.5, 0.5)
	return b.position + Vector2((a + c) * half.x, (a - c) * half.y)

## Il cesse d'errer : il revient à sa place d'entrée, au bord du bâtiment.
func _stop_ruin_view() -> void:
	if not _in_ruin:
		return
	_in_ruin = false
	position = _ruin_home
	velocity = Vector2.ZERO
	z_index = 0

## Garde la tâche en cours, pour la reprendre après une riposte ou une fuite.
func _save_task() -> void:
	_has_task_saved = true
	# se reposer et s'entraîner ne se reprennent pas : une attaque arrête l'entraînement (#66)
	_saved_state = _state if not _state in [State.ATTACKING, State.FLEEING, State.RESTING, State.TRAINING] else State.FREE
	_saved_target = _target
	_saved_moving = _moving
	_saved_siege = _siege_target if _state == State.SIEGING else null

## Reprend la tâche gardée (ici : son déplacement ; les familles ajoutent
## les leurs, comme la récolte).
func _resume_task() -> void:
	_has_task_saved = false
	var siege: Node2D = _saved_siege
	_saved_siege = null
	if _saved_state == State.SIEGING and can_siege(siege):
		_state = State.FREE
		attack_building(siege, false)
	elif _saved_moving and _saved_state == State.FREE:
		move_to(_saved_target)
	else:
		stop()

# -------------------------------------------------------------------------------
# Bâtiments ennemis, vigilance et assaut (#56)
# -------------------------------------------------------------------------------
## Peut-il attaquer ce bâtiment ? Celui d'un autre camp, debout (un chantier
## compte). La faune n'attaque jamais les bâtiments (décision du PO, #45).
func can_siege(b: Variant) -> bool:
	if not is_instance_valid(b) or not (b is Building) or faction == Faction.WILD:
		return false
	var building := b as Building
	return int(building.faction) != int(faction) and not building.is_ruined() \
		and building.health != null and not building.health.dead and not is_cut_off(building.position)

## Attaque un bâtiment : il marche jusqu'au mur et frappe à chaque coup.
## ordered : ordre du joueur, gardé jusqu'au bout ; sinon (assaut), il
## reprend sa marche une fois le bâtiment tombé. Faux si c'est impossible.
func attack_building(b: Node2D, ordered: bool = true) -> bool:
	if is_dead() or not can_attack() or not can_siege(b):
		return false
	_leave_shelter()
	if ordered:
		_has_task_saved = false
	elif not _has_task_saved and not _state in [State.ATTACKING, State.FLEEING, State.SIEGING]:
		_save_task()
	_siege_target = b
	_attack_target = null
	_attack_ordered = ordered
	_state = State.SIEGING
	_moving = false
	_threat = null
	_forget_path()
	speed_factor = 1.0
	return true

## Le bâtiment qu'il attaque, ou null.
func get_siege_target() -> Node2D:
	return _siege_target if _state == State.SIEGING else null

## Arrivé au bâtiment : son pied touche l'emprise, à une petite marge près.
func siege_reach(b: Node2D) -> Vector2:
	return (b as Building).get_footprint_half() + BODY_HALF + Vector2(8.0, 4.0)

func _update_siege(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if not can_siege(_siege_target):
		_end_siege()
		return
	if not _move_towards(_siege_target.position, delta, siege_reach(_siege_target), _spread):
		return
	_face(_siege_target.position - position)
	if _cooldown <= 0.0:
		_strike_building(_siege_target)
		_cooldown = get_cadence()

## Un coup sur un mur : une part seulement de son attaque (factions.cfg).
func _strike_building(b: Node2D) -> void:
	_start_swing(b.position - position)
	(b as Building).take_damage(building_damage(), self)

## Dégâts d'un de ses coups sur un bâtiment.
func building_damage() -> float:
	return UnitStats.damage(get_attack(), 0.0) * Factions.building_damage()

func _end_siege() -> void:
	_siege_target = null
	if not _attack_ordered and _has_task_saved:
		_resume_task()
	else:
		stop()
	_attack_ordered = false

## Sa vue, en tuiles (au moins une ; le brouillard la réduit, #58).
func sight_tiles() -> float:
	var metres: float = (stats.get_stat("vision") if stats != null else 12.0) * Conditions.sight
	return maxf(1.0, Echelle.tiles(metres))

## L'ennemi visible le plus proche, hors de la faune, ou null.
func enemy_in_sight() -> Unit:
	if crowd == null:
		return null
	return crowd.nearest(position, sight_tiles(), func(o: Object) -> bool:
		var u := o as Unit
		return u != null and u.visible and u.faction != Faction.WILD and _is_valid_target(u)) as Unit

## Distance au sol, en tuiles, de son pied au bord de ce bâtiment.
func tiles_to_building(b: Building) -> float:
	var d: float = IsoUtils.screen_to_tile(b.position - position).length()
	return maxf(0.0, d - float(b.get_footprint_tiles()) * 0.5)

## Le bâtiment ennemi le plus proche à moins de `max_tiles`, ou null. Un mur
## (#193) n'est pas un but : on passe par la brèche, et l'on ne s'en prend à
## lui que s'il ferme le passage (_blocked_by_wall).
func nearest_enemy_building(max_tiles: float = INF) -> Building:
	var best: Building = null
	var best_d: float = max_tiles
	for node: Node in get_tree().get_nodes_in_group(Building.GROUP):
		if node is Wall or not can_siege(node):
			continue
		var d: float = tiles_to_building(node as Building)
		if d <= best_d:
			best_d = d
			best = node as Building
	return best

## Assaut : il marche sur ce point en attaquant ce qu'il croise.
func raid(goal: Vector2) -> void:
	if is_dead():
		return
	move_to(goal)
	_raiding = true
	_raid_goal = goal
	_watch_timer = 0.0

func is_raiding() -> bool:
	return _raiding and not is_dead()

## Coup d'œil, tous les `vigilance` secondes : un vigilant arrêté, ou un
## assaillant, cherche un ennemi à attaquer ; l'assaillant s'en prend
## ensuite aux bâtiments ennemis qu'il voit, puis, arrivé, au plus proche.
func _watch(delta: float) -> void:
	if not (_raiding or (vigilant and not _moving)) or not can_attack():
		return
	_watch_timer -= delta
	if _watch_timer > 0.0:
		return
	_watch_timer = Factions.vigilance_period()
	var foe: Unit = enemy_in_sight()
	if foe != null:
		attack(foe, false)
		return
	if not _raiding:
		return
	var b: Building = nearest_enemy_building(sight_tiles())
	if b == null and not _moving:
		b = nearest_enemy_building()
	if b != null:
		attack_building(b, false)

# -------------------------------------------------------------------------------
# Écartement doux
# -------------------------------------------------------------------------------
## Un personnage arrêté s'éloigne des autres personnages arrêtés trop
## proches. En marche, on se croise librement (jamais de blocage).
## L'écartement doux ne joue qu'entre animaux, ou entre humains : un
## sanglier ne pousse pas un villageois au travail (#42).
func crowds_with(other: Unit) -> bool:
	if other is Boat:
		return false  # un bateau ne pousse personne sur la plage (#223)
	return (faction == Faction.WILD) == (other.faction == Faction.WILD)

func _separate(delta: float) -> void:
	if not is_settled():
		return
	var push: Vector2 = Vector2.ZERO
	# seulement les voisins (index spatial, #130)
	var near: Array = crowd.near(position, 1.0) if crowd != null else get_tree().get_nodes_in_group(UNIT_GROUP)
	for node: Variant in near:
		if not is_instance_valid(node):
			continue
		# la distance d'abord : presque tous les voisins sont trop loin (22/12)
		var d: Vector2 = position - (node as Node2D).position
		if absf(d.x) >= PERSONAL_SPACE.x or absf(d.y) >= PERSONAL_SPACE.y:
			continue
		var other := node as Unit
		if other == null or other == self or not other.is_settled() or not crowds_with(other):
			continue
		var norm: float = _diamond_norm(d, PERSONAL_SPACE)
		if norm >= 1.0:
			continue
		if d.length_squared() < 0.01:
			# exactement au même endroit : directions opposées, propres au couple
			var pair_angle: float = fmod(float(mini(get_instance_id(), other.get_instance_id())) * 0.618, TAU)
			d = Vector2.RIGHT.rotated(pair_angle) * (1.0 if get_instance_id() < other.get_instance_id() else -1.0)
		push += d.normalized() * (1.0 - norm)
	if push.length_squared() < 0.0001:
		return
	var step: Vector2 = push.normalized() * SEPARATION_SPEED * delta
	if _is_in_building(position + step):
		return
	position += step

# -------------------------------------------------------------------------------
# Déplacement et contournement des bâtiments
# -------------------------------------------------------------------------------
## Avance vers dest. Avec reach nul, on vise le point exact ; sinon on
## s'arrête en entrant dans le losange de demi-taille reach autour de dest
## (en visant dest + aim_offset).
func _move_towards(dest: Vector2, delta: float, reach: Vector2, aim_offset: Vector2 = Vector2.ZERO) -> bool:
	# la pluie et la neige ralentissent tout le monde (#58)
	# et l'on marche plus vite sur un sentier (#97)
	# la fatigue freine (#65)
	var speed_mps: float = move_speed * speed_factor * Conditions.move * Trails.speed_at(position) * efficiency() \
		* wound_slowdown()
	var to: Vector2 = dest - position
	# pixels d'écran par seconde dans la direction du but : même vitesse au
	# sol vers le bas de l'écran que vers la droite (#124)
	var speed: float = speed_mps * Echelle.pixels_per_ground_metre(to)
	var arrived: bool
	if reach == Vector2.ZERO:
		arrived = to.length() <= maxf(1.0, speed * delta)
		if arrived:
			position = dest
	else:
		arrived = absf(to.x) / reach.x + absf(to.y) / reach.y <= 1.0
	if arrived:
		velocity = Vector2.ZERO
		return true
	var goal: Vector2 = dest + aim_offset
	var aim: Vector2 = _steer(goal)
	if aim != goal and position.distance_to(aim) <= speed_mps * Echelle.pixels_per_ground_metre(aim - position) * delta:
		position = aim  # coin du contournement atteint, sans le dépasser
		return false
	velocity = Echelle.screen_velocity(aim - position, speed_mps)
	_face(velocity)
	# Un grand pas (appareil lent, peu d'images par seconde) ne traverse pas
	# la zone d'arrivée : il s'arrête à son bord, comme avec des petits pas.
	# Sinon, au dépôt, il entrerait dans la Maison commune.
	if reach != Vector2.ZERO:
		var step: Vector2 = velocity * delta
		if _diamond_norm(position + step - dest, reach) <= 1.0:
			position += step * _entry_fraction(position - dest, step, reach)
			velocity = Vector2.ZERO
			return true
	if _meets_wall(dest, velocity * delta):
		return false
	move_and_slide()
	return false

## Vrai si la mer le sépare de ce point (#228) : il lui faut un bateau.
func is_cut_off(from: Vector2) -> bool:
	return PathGrid.current != null and PathGrid.current.sundered(position, from)

## Les portes de digue ne s'ouvrent qu'aux gens du village.
func gates_shut() -> bool:
	return faction != Faction.PLAYER

## Là où il a cherché un autre chemin devant une digue (INF : pas encore).
var _wall_spot: Vector2 = Vector2.INF
const WALL_RETRY_PX: float = 24.0

## Vrai si ce pas le ferait entrer dans une digue : il ne le fait pas. Il
## cherche d'abord un chemin d'ici ; s'il n'y en a pas, il renonce.
func _meets_wall(dest: Vector2, step: Vector2) -> bool:
	var grid: PathGrid = PathGrid.current
	if grid == null:
		return false
	if is_cut_off(dest):
		velocity = Vector2.ZERO
		_blocked_by_wall(null)
		return true
	var here: Vector2 = PathGrid.cell_space(position)
	var wall: Object = grid.wall_between(here, PathGrid.cell_space(position + step), PathGrid._tile_of(here), gates_shut())
	if wall == null:
		return false
	velocity = Vector2.ZERO
	if _wall_spot == Vector2.INF or _wall_spot.distance_to(position) > WALL_RETRY_PX:
		_wall_spot = position
		direct_walk = false
		_path_goal = Vector2.INF  # _steer refait le chemin au pas suivant
		return true
	_blocked_by_wall(wall as Building)
	return true

## Aucun chemin : une digue ferme le passage (ou la mer : pas de digue, null). Un ennemi s'en prend à elle ;
## les autres s'arrêtent à son pied.
func _blocked_by_wall(wall: Building) -> void:
	_wall_spot = Vector2.INF
	if faction == Faction.ENEMY and _state != State.FLEEING and attack_building(wall, false):
		return
	match _state:
		State.ATTACKING:
			_end_attack()
		State.FLEEING:
			pass  # acculé : il attend que le danger passe
		State.FREE:
			_moving = false
		_:
			stop()

## Part du pas `step`, parti de `from` hors du losange de demi-taille `half`,
## faite au moment d'entrer dans ce losange (son bord, sans le dépasser).
static func _entry_fraction(from: Vector2, step: Vector2, half: Vector2) -> float:
	var lo: float = 0.0
	var hi: float = 1.0
	for i in 12:
		var mid: float = (lo + hi) * 0.5
		if _diamond_norm(from + step * mid, half) <= 1.0:
			hi = mid
		else:
			lo = mid
	return hi

## Oriente le personnage vers une direction (secteur et gauche/droite).
func _face(dir: Vector2) -> void:
	if dir.length_squared() < 0.0001:
		return
	_sector = posmod(int(round(dir.angle() / (PI / 4.0))), 8)
	if absf(dir.normalized().x) > 0.01:
		_facing_left = dir.x < 0.0

## La grille où il cherche son chemin : la terre ; l'eau pour un bateau (#223).
func _grid() -> PathGrid:
	return PathGrid.current

## Prochain point à viser pour aller à dest (#131) : le prochain virage du
## chemin donné par la grille (PathGrid), ou dest elle-même quand la ligne
## droite est libre. Le chemin est recalculé quand la destination bouge de
## plus de REPLAN_PX pixels, ou quand un obstacle apparaît sur la carte.
func _steer(dest: Vector2) -> Vector2:
	var grid: PathGrid = _grid()
	if direct_walk:
		return dest
	if grid == null:
		return _steer_buildings(dest)
	if _path_goal == Vector2.INF or _path_goal.distance_squared_to(dest) > REPLAN_PX * REPLAN_PX \
			or _path_version != grid.blocked_version:
		_path = grid.find_path(position, dest, gates_shut())
		_path_i = 0
		_path_goal = dest
		_path_version = grid.blocked_version
	while _path_i < _path.size() - 1 and position.distance_squared_to(_path[_path_i]) < WAYPOINT_PX * WAYPOINT_PX:
		_path_i += 1
	if _path_i < _path.size() - 1:
		return _path[_path_i]
	return dest

## Suit un chemin déjà calculé (ordre de groupe, #131) jusqu'à dest : on part
## du virage le plus lointain que l'on voit d'ici.
func follow_path(path: PackedVector2Array, dest: Vector2) -> void:
	var grid: PathGrid = _grid()
	if grid == null or path.size() < 2:
		return
	_path = path.duplicate()
	_path[_path.size() - 1] = dest
	_path_i = 0
	var here: Vector2 = PathGrid.cell_space(position)
	while _path_i < _path.size() - 2 and grid.line_clear(here, PathGrid.cell_space(_path[_path_i + 1])):
		_path_i += 1
	_path_goal = dest
	_path_version = grid.blocked_version

## Le chemin suivi en ce moment (virages et arrivée), vide en ligne droite.
func current_path() -> PackedVector2Array:
	return _path.slice(_path_i) if _path_goal != Vector2.INF else PackedVector2Array()

func _forget_path() -> void:
	_wall_spot = Vector2.INF
	direct_walk = false
	_path = PackedVector2Array()
	_path_i = 0
	_path_goal = Vector2.INF

## Sans grille (avant #131) : un point à viser pour aller à dest sans marcher sur un bâtiment :
## dest elle-même si la ligne droite est libre, sinon un coin du bâtiment.
## Un bâtiment qui contient dest (dépôt) ou le personnage (il en sort) est
## ignoré. Un personnage qui longe le mur, un rien dans la marge d'un
## demi-corps (arrondis du calcul), contourne quand même en serrant le mur :
## sinon il traverserait tout le bâtiment.
func _steer_buildings(dest: Vector2) -> Vector2:
	for node: Node in get_tree().get_nodes_in_group(Building.GROUP):
		var building := node as Node2D
		if (building as Building).is_walkable():
			continue  # on marche à travers champs (#71)
		var half: Vector2 = building.get_footprint_half()
		var core: Vector2 = half + BODY_HALF * AVOID_CORE_BODY
		var c: Vector2 = building.position
		if _diamond_norm(position - c, half) < 1.0 or _diamond_norm(dest - c, core) < 1.0:
			continue
		var inside: float = _diamond_norm(position - c, core)
		if inside < 1.0:
			core *= inside * 0.999
		if _crosses_diamond(position, dest, c, core):
			return _detour(dest, c, core, half + BODY_HALF + AVOID_MARGIN)
	return dest

## Plus court chemin par un ou deux coins voisins du losange `outer` ;
## renvoie le premier point de ce chemin.
func _detour(dest: Vector2, c: Vector2, core: Vector2, outer: Vector2) -> Vector2:
	var corners: Array[Vector2] = [c + Vector2(-outer.x, 0.0), c + Vector2(0.0, -outer.y),
		c + Vector2(outer.x, 0.0), c + Vector2(0.0, outer.y)]
	var best: Vector2 = dest
	var best_len: float = INF
	for i in 4:
		var k: Vector2 = corners[i]
		if _crosses_diamond(position, k, c, core):
			continue
		var to_k: float = position.distance_to(k)
		if not _crosses_diamond(k, dest, c, core) and to_k + k.distance_to(dest) < best_len:
			best_len = to_k + k.distance_to(dest)
			best = k if to_k > 0.5 else dest
		for j: int in [(i + 1) % 4, (i + 3) % 4]:
			var k2: Vector2 = corners[j]
			var length: float = to_k + k.distance_to(k2) + k2.distance_to(dest)
			if not _crosses_diamond(k2, dest, c, core) and length < best_len:
				best_len = length
				best = k if to_k > 0.5 else k2
	return best

## Distance « losange » : 1 sur le bord du losange de demi-taille half.
static func _diamond_norm(d: Vector2, half: Vector2) -> float:
	return absf(d.x) / half.x + absf(d.y) / half.y

## Vrai si le segment a-b passe à l'intérieur du losange (centre c). Dans le
## repère s = u + v, t = u - v, le losange devient un carré : on découpe le
## segment par ses deux bandes (méthode de Liang-Barsky).
static func _crosses_diamond(a: Vector2, b: Vector2, c: Vector2, half: Vector2) -> bool:
	var ua: Vector2 = (a - c) / half
	var ub: Vector2 = (b - c) / half
	var pa: Vector2 = Vector2(ua.x + ua.y, ua.x - ua.y)
	var d: Vector2 = Vector2(ub.x + ub.y, ub.x - ub.y) - pa
	var lim: float = 0.999
	var t0: float = 0.0
	var t1: float = 1.0
	for axis in 2:
		if absf(d[axis]) < 1e-9:
			if absf(pa[axis]) >= lim:
				return false
			continue
		var ta: float = (-lim - pa[axis]) / d[axis]
		var tb: float = (lim - pa[axis]) / d[axis]
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
		if t0 >= t1:
			return false
	return true

## Vrai si le point est sur l'emprise d'un bâtiment (agrandie d'un demi-corps).
func _is_in_building(p: Vector2) -> bool:
	for node: Node in get_tree().get_nodes_in_group(Building.GROUP):
		var building := node as Node2D
		if (building as Building).is_walkable():
			continue  # on marche à travers champs (#71)
		var core: Vector2 = building.get_footprint_half() + BODY_HALF * AVOID_CORE_BODY
		if _diamond_norm(p - building.position, core) < 1.0:
			return true
	return false

## Debout sur l'emprise d'un bâtiment (un chantier posé sous ses pieds, #53) ?
func is_inside(building: Node2D) -> bool:
	var core: Vector2 = building.get_footprint_half() + BODY_HALF * AVOID_CORE_BODY
	return _diamond_norm(position - building.position, core) < 1.0

## Le point le plus proche hors de l'emprise du bâtiment, de son côté.
func exit_point(building: Node2D) -> Vector2:
	var c: Vector2 = building.position
	var d: Vector2 = position - c
	if d.length_squared() < 0.01:
		d = Vector2(0.0, 1.0)
	var out: Vector2 = c + d / _diamond_norm(d, building.get_footprint_half() + BODY_HALF + AVOID_MARGIN)
	# au milieu d'une ligne de digues : par le côté, pas par la digue voisine
	var grid: PathGrid = PathGrid.current
	if grid != null and grid.is_wall_at(out):
		var k: Vector2i = grid.nearest_free(PathGrid.cell_of(position), PathGrid.SNAP_RADIUS, PathGrid.cell_space(position))
		if k.x >= 0:
			return PathGrid.cell_center(k)
	return out

## Une destination sur un bâtiment est ramenée à son bord, du côté du
## personnage.
func _outside_buildings(dest: Vector2) -> Vector2:
	for node: Node in get_tree().get_nodes_in_group(Building.GROUP):
		var building := node as Node2D
		if (building as Building).is_walkable():
			continue  # on marche à travers champs (#71)
		var half: Vector2 = building.get_footprint_half()
		var core: Vector2 = half + BODY_HALF * AVOID_CORE_BODY
		var c: Vector2 = building.position
		if _diamond_norm(dest - c, core) >= 1.0 or _diamond_norm(position - c, core) < 1.0:
			continue
		var from_c: Vector2 = position - c
		return c + from_c / _diamond_norm(from_c, half + BODY_HALF)
	return dest

# -------------------------------------------------------------------------------
# Affichage
# -------------------------------------------------------------------------------
## Activité à montrer. Un coup porté ou reçu montre son dessin s'il existe ;
## sinon il garde son activité (et le coup porté fait un élan du corps).
## Arrêté au contact de sa cible, il reste en garde entre deux coups.
func _current_clip() -> StringName:
	if wave_left > 0.0 and anims.has_clip(UnitAnimations.WAVE):
		return UnitAnimations.WAVE
	if (_swing > 0.0 or _is_striking()) and anims.has_clip(_swing_clip()):
		return _swing_clip()
	if _flash > 0.0 and anims.has_clip(UnitAnimations.HURT):
		return UnitAnimations.HURT
	return _gait() if velocity.length_squared() > 1.0 else UnitAnimations.IDLE

## Sa démarche (#300) : il charge vers l'ennemi ou le bâtiment qu'il attaque,
## court quand il fuit ou qu'un ordre l'envoie loin, et marche sinon. Seul le
## dessin change : sa vitesse reste la même. Gravement blessé, il ne court pas.
const RUN_FROM_METRES: float = 15.0
const RUN_UNTIL_METRES: float = 4.0
var _running: bool = false

func _gait() -> StringName:
	var wanted: StringName = UnitAnimations.WALK
	if _state == State.ATTACKING or _state == State.SIEGING:
		wanted = UnitAnimations.CHARGE
	elif _state == State.FLEEING or _runs_to_order():
		wanted = UnitAnimations.RUN
	return wanted if anims.has_clip(wanted) else UnitAnimations.WALK

## Un ordre du joueur, loin : il part en courant et finit en marchant.
func _runs_to_order() -> bool:
	if not is_move_ordered() or wound_slowdown() < 1.0:
		_running = false
	else:
		_running = Echelle.ground_distance(position, _target) > (RUN_UNTIL_METRES if _running else RUN_FROM_METRES)
	return _running

## Il fait coucou de la main, face à la caméra, pendant `seconds` secondes.
func wave(seconds: float = WAVE_TIME) -> void:
	wave_left = seconds

func is_waving() -> bool:
	return wave_left > 0.0

## Image fixe qui remplace l'animation (par exemple la charge portée), ou null.
func _static_override() -> Texture2D:
	return null

func _update_sprite(delta: float) -> void:
	_update_spark(delta)
	var tint: Color = Color.WHITE.lerp(FLASH_COLOR, _flash / FLASH_TIME)
	# élan du corps vers la cible, sans dessin d'attaque
	var lunge: Vector2 = Vector2.ZERO
	if _swing > 0.0 and (_placeholder != null or not anims.has_clip(UnitAnimations.ATTACK)):
		lunge = _strike_dir * LUNGE * sin(PI * (1.0 - _swing / SWING_TIME))
	elif _swing > 0.0 and _step != Vector2.ZERO:
		lunge = _step * _step_ratio()
	# recul quand il est touché, sans dessin de coup reçu
	if _flash > 0.0 and (_placeholder != null or not anims.has_clip(UnitAnimations.HURT)):
		lunge += _recoil_dir * RECOIL * (_flash / FLASH_TIME)
	var squash: float = REST_SQUASH if _state == State.RESTING else 1.0
	if _placeholder != null:
		_placeholder.scale = Vector2(-1.0 if _facing_left else 1.0, squash)
		_placeholder.modulate = tint
		_placeholder.position = lunge
		return
	_sprite.modulate = tint
	_sprite.position = lunge
	# il vacille, le temps de retrouver l'équilibre (#74)
	_sprite.rotation = sin(stun_left * 14.0) * STUN_SWAY * minf(1.0, stun_left) if stun_left > 0.0 else 0.0
	# projeté par la tornade (#75) : il monte, tournoie et retombe
	if fling_left > 0.0:
		_sprite.position.y -= fling_lift()
		_sprite.rotation = fling_left * 9.0
	_sprite.scale = Vector2(sprite_scale, sprite_scale * squash)
	if _state == State.TRAINING:
		_sprite.position.y -= training_bounce()
	if wave_left > 0.0 and not anims.has_clip(UnitAnimations.WAVE):
		_sprite.position.y -= absf(sin(wave_left * TAU * 1.5)) * WAVE_HOP
	var override: Texture2D = null if wave_left > 0.0 and anims.has_clip(UnitAnimations.WAVE) else _static_override()
	if override != null:
		_clip_name = &""
		_show(override, 1, 0, _facing_left)
		return
	var wanted: StringName = _current_clip()
	var clip_name: StringName = _available_clip(wanted)
	if clip_name != _clip_name:
		_clip_name = clip_name
		_anim_time = 0.0
		_winding = false
		if clip_name == _swing_clip():
			# le coup part ; ou en garde sans avoir encore frappé : directement
			# la dernière image
			var c: UnitAnimations.Clip = anims.get_clip(clip_name)
			_anim_time = c.lead_time() if _swing > 0.0 else c.duration()
	else:
		_anim_time += delta
	var clip: UnitAnimations.Clip = anims.get_clip(clip_name)
	if clip.lead > 0:
		_update_windup(clip)
	var picked: Array = UnitAnimations.pick(clip, _sector, _facing_left)
	_show(picked[0], clip.frames, UnitAnimations.frame_at(clip, _anim_time), picked[1])

## L'élan : les premières images du coup, juste avant qu'il parte. Coup
## annulé (cible partie) : il revient en garde.
func _update_windup(clip: UnitAnimations.Clip) -> void:
	var winding: bool = _swing <= 0.0 and _is_striking() and _next_blow_in() <= clip.lead_time()
	if winding and not _winding:
		_anim_time = 0.0
	elif _winding and not winding and _swing <= 0.0:
		_anim_time = clip.duration()
	_winding = winding
	if winding:
		_anim_time = minf(_anim_time, clip.lead_time() - 0.001)

## Repli : une activité sans dessin prend l'image de repos.
func _available_clip(wanted: StringName) -> StringName:
	return wanted if anims.has_clip(wanted) else UnitAnimations.IDLE

func _show(tex: Texture2D, frames: int, frame: int, flip: bool) -> void:
	_sprite.texture = tex
	_sprite.hframes = frames
	_sprite.frame = frame
	_sprite.flip_h = flip
	_sync_ghost()

## Montre ou cache sa silhouette (#168), de cette couleur.
func set_silhouette(on: bool, color: Color = Color.WHITE) -> void:
	if not on:
		if _ghost != null:
			_ghost.visible = false
		return
	if _sprite == null or not _sprite.visible:
		return
	if _ghost == null:
		_ghost = Sprite2D.new()
		_ghost.name = "Silhouette"
		_ghost.z_index = SILHOUETTE_Z
		var mat := ShaderMaterial.new()
		mat.shader = SILHOUETTE_SHADER
		_ghost.material = mat
		add_child(_ghost)
	(_ghost.material as ShaderMaterial).set_shader_parameter("tint", Color(color, SILHOUETTE_ALPHA))
	_ghost.visible = true
	_sync_ghost()

func has_silhouette() -> bool:
	return _ghost != null and _ghost.visible

func _sync_ghost() -> void:
	if _ghost == null or not _ghost.visible:
		return
	_ghost.texture = _sprite.texture
	_ghost.hframes = _sprite.hframes
	_ghost.frame = _sprite.frame
	_ghost.flip_h = _sprite.flip_h
	_ghost.offset = _sprite.offset
	_ghost.position = _sprite.position
	_ghost.scale = _sprite.scale

# -------------------------------------------------------------------------------
# Sélection
# -------------------------------------------------------------------------------
func set_selected(value: bool) -> void:
	is_selected = value
	# Seul l'anneau au sol signale la sélection : le dessin garde ses couleurs.
	_ring.visible = value
	if value:
		emit_signal("selected", self)

## Vrai si le point (coordonnées monde) touche le personnage : son losange
## au sol ou son corps. Un corps au sol ne se sélectionne pas.
## Au doigt (#127) : la zone de toucher fait au moins `size` pixels du monde
## de côté (TOUCH_MIN_PX d'écran), centrée sur le dessin, même pour un
## lapin de 30 cm.
func touch_test(world_pos: Vector2, size: float) -> bool:
	if hit_test(world_pos):
		return true
	if not can_be_picked():
		return false
	var d: Vector2 = (world_pos - position - hit_rect.get_center()).abs()
	return d.x <= size * 0.5 and d.y <= size * 0.5

## Vrai si on peut le sélectionner : vivant et visible. À l'abri (repos
## dans une maison, Maison commune, grotte), il est invisible : ni clic, ni
## tap, ni rectangle, ni « tous à l'écran » ne le prennent (#142). Dans une
## ruine, on le voit : on peut le prendre (21/12).
func can_be_picked() -> bool:
	return not is_dead() and (not _sheltered or _in_ruin) and visible

func hit_test(world_pos: Vector2) -> bool:
	if not can_be_picked():
		return false
	var local: Vector2 = world_pos - position
	if absf(local.x) / BODY_HALF.x + absf(local.y) / BODY_HALF.y <= 1.0:
		return true
	return hit_rect.has_point(local)
