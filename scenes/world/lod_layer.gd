extends Node2D

class_name LodLayer

## Vue de loin (#128) : sous LOD_ZOOM, un personnage ne fait plus que
## quelques pixels. Chaque humain y montre sa tête (choix du PO du
## 19/12/2026) : son buste, sans outil, dans un médaillon bordé de la couleur
## de son camp (bleu pour les siens, plus clair pour les sélectionnés, rouge
## pour l'ennemi). Les animaux aussi : leur tête de profil, dans un médaillon
## brun pour le gibier, rouge pour les sangliers ; une pastille de couleur
## pour qui n'a pas de tête dessinée. Les petites ressources (or, pierre,
## baies) ont une icône. Tout garde la même taille à l'écran.

## Zoom sous lequel la vue de loin s'affiche. 0,3 depuis la recette du
## sprint 14 : à 0,45, un seul cran de molette depuis le zoom de départ (0,5)
## basculait déjà en pastilles, alors qu'un villageois y mesure encore 20 px.
const LOD_ZOOM: float = 0.3
## Rayon d'une pastille et taille d'une icône, en pixels d'écran.
const DOT_RADIUS: float = 5.0
const ICON_SIZE: float = 16.0
const COLOR_OWN: Color = Color(0.3, 0.6, 1.0)
const COLOR_SELECTED: Color = Color(0.85, 0.95, 1.0)
const COLOR_HERON: Color = Color(0.36, 0.42, 0.55)
const COLOR_MERCHANT: Color = Color("dd9a3e")
const COLOR_GAME: Color = Color(0.72, 0.55, 0.3)
const COLOR_HOSTILE: Color = Color(0.95, 0.25, 0.2)
## Le bord des pastilles des animaux : prune, jamais noir (nouveau style).
const COLOR_OUTLINE: Color = Color(0.35, 0.26, 0.31, 0.9)
## Le médaillon (tools/pixel-art/make_far_heads.py) : images de 28 × 38,
## montrées à l'échelle 1, le centre du cercle au pixel MEDAL_PIXEL.
const MEDAL_RADIUS: float = 11.0
const MEDAL_PIXEL: Vector2 = Vector2(14.0, 26.0)
## Le fond du médaillon, crème, et l'épaisseur de son bord.
const MEDAL_FILL: Color = Color(0.98, 0.95, 0.89)
const MEDAL_RIM: float = 2.0
const PUPPY_SIZE: float = 0.75
## La tête de chaque classe (class_id) ; le pillard a celle du soldat.
const HEADS: Dictionary = {
	"villageois": preload("res://assets/civilizations/bretons/units/villager/far_villager.png"),
	"artisan": preload("res://assets/civilizations/bretons/units/artisan/far_artisan.png"),
	"intellectuel": preload("res://assets/civilizations/bretons/units/scholar/far_scholar.png"),
	"soldat": preload("res://assets/civilizations/bretons/units/soldier/far_soldier.png"),
	"archer": preload("res://assets/civilizations/bretons/units/archer/far_archer.png"),
	"pillard": preload("res://assets/civilizations/bretons/units/soldier/far_soldier.png"),
	"chevalier": preload("res://assets/civilizations/bretons/units/knight/far_knight.png"),
	"sorciere": preload("res://assets/civilizations/bretons/units/witch/far_witch.png"),
	# les animaux (demande du PO du 19/12/2026) : la tête de profil
	"sanglier": preload("res://assets/shared/animals/boar/far_boar.png"),
	"cerf": preload("res://assets/shared/animals/deer/far_deer.png"),
	"lapin": preload("res://assets/shared/animals/rabbit/far_rabbit.png"),
}
## Ewen, le héros du mode Histoire.
const HERO_HEAD: Texture2D = preload("res://assets/story/ewen/far_ewen.png")
## Les petits : marcassin, faon, lapereau.
const YOUNG_HEADS: Dictionary = {
	"sanglier": preload("res://assets/shared/animals/boar/far_boarlet.png"),
	"cerf": preload("res://assets/shared/animals/deer/far_fawn.png"),
	"lapin": preload("res://assets/shared/animals/rabbit/far_kit.png"),
}

var game: Node = null

func _ready() -> void:
	z_index = 50
	visible = false

## Vrai si la vue de loin s'affiche à ce zoom.
static func is_far(zoom: float) -> bool:
	return zoom < LOD_ZOOM

func _process(_delta: float) -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	visible = cam != null and is_far(cam.zoom.x)
	if visible:
		queue_redraw()

## Couleur de la pastille d'un personnage.
static func dot_color(u: Unit) -> Color:
	if u.faction == Unit.Faction.PLAYER:
		return COLOR_SELECTED if u.is_selected else COLOR_OWN
	if u.faction == Unit.Faction.ENEMY or u is Boar:
		return COLOR_HOSTILE
	return COLOR_GAME

## La tête d'un personnage ou d'un animal vu de loin, ou null (il garde
## alors une pastille de couleur).
static func head_for(u: Unit) -> Texture2D:
	if u is Animal and (u as Animal).is_young() and YOUNG_HEADS.has(u.class_id):
		return YOUNG_HEADS[u.class_id]
	if u is Hero:
		return HERO_HEAD
	return HEADS.get(u.class_id, null)

## Le centre du médaillon : posé sur les pieds du personnage.
static func medal_center(u: Unit, zoom: float) -> Vector2:
	return u.position - Vector2(0.0, (MEDAL_RADIUS + MEDAL_RIM) / zoom)

## Icône d'une ressource vue de loin ; null pour un arbre (assez grand pour
## se voir) ou un champ.
static func icon_for(n: ResourceNode) -> Texture2D:
	if n.is_depleted() or n.farm != null:
		return null
	if n.debris and n.resource_type == ResourceNode.Type.WOOD:
		return preload("res://assets/shared/ui/icon_wood.png")  # un tas de rondins, petit (#74)
	match n.resource_type:
		ResourceNode.Type.GOLD:
			return preload("res://assets/shared/ui/icon_gold.png")
		ResourceNode.Type.METAL:
			return preload("res://assets/shared/ui/icon_metal.png")
		ResourceNode.Type.STONE:
			return preload("res://assets/shared/ui/icon_stone.png")
		ResourceNode.Type.FOOD:
			return preload("res://assets/shared/ui/icon_food.png") if n.berries or n.fish or n.debris else null
	return null

func _draw() -> void:
	var cam: Camera2D = get_viewport().get_camera_2d()
	if cam == null:
		return
	var k: float = 1.0 / cam.zoom.x
	# seulement ce qui est à l'écran (index spatial, #130)
	var view: Rect2 = Rect2(cam.get_screen_center_position() - get_viewport_rect().size * 0.5 * k,
		get_viewport_rect().size * k).grow(ICON_SIZE * 2.0 * k)
	var res: Array = ResourceNode.index.in_rect(view) if ResourceNode.index != null \
		else get_tree().get_nodes_in_group(ResourceNode.GROUP)
	for node: Variant in res:
		if not is_instance_valid(node) or not view.has_point((node as Node2D).position):
			continue
		var n := node as ResourceNode
		var icon: Texture2D = icon_for(n) if n != null else null
		if icon != null:
			var size: Vector2 = Vector2(ICON_SIZE, ICON_SIZE) * k
			draw_texture_rect(icon, Rect2(n.position - Vector2(size.x * 0.5, size.y * 1.2), size), false)
	# du haut de l'écran vers le bas : le médaillon du plus proche passe devant
	var units: Array[Unit] = []
	for node: Node in get_tree().get_nodes_in_group(Unit.UNIT_GROUP):
		var u := node as Unit
		if u != null and not u.is_dead() and u.visible and view.has_point(u.position):
			units.append(u)
	units.sort_custom(func(a: Unit, b: Unit) -> bool: return a.position.y < b.position.y)
	# Bao, le chiot d'Ewen : le même médaillon, un peu plus petit, derrière son maître
	for node: Node in get_tree().get_nodes_in_group(Puppy.GROUP):
		var at: Vector2 = (node as Node2D).position - Vector2(0.0, MEDAL_RADIUS * PUPPY_SIZE * k)
		Pixels.disc_far(self, at, MEDAL_RADIUS * PUPPY_SIZE + MEDAL_RIM, COLOR_OWN, k)
		Pixels.disc_far(self, at, MEDAL_RADIUS * PUPPY_SIZE, MEDAL_FILL, k)
		draw_texture_rect(Puppy.FAR_HEAD, Rect2(at - MEDAL_PIXEL * PUPPY_SIZE * k, Puppy.FAR_HEAD.get_size() * PUPPY_SIZE * k), false)
	# Kevin et les siens (mode Histoire) : un bord ardoise ; le marchand (#87) : safran
	for node: Node in get_tree().get_nodes_in_group(Extra.GROUP):
		var e := node as Extra
		if not e.visible or not view.has_point(e.position):
			continue
		var c: Vector2 = e.position - Vector2(0.0, (MEDAL_RADIUS + MEDAL_RIM) * k)
		Pixels.disc_far(self, c, MEDAL_RADIUS + MEDAL_RIM, COLOR_MERCHANT if e.who in [Caravan.MERCHANT, Caravan.DONKEY] else COLOR_HERON, k)
		Pixels.disc_far(self, c, MEDAL_RADIUS, MEDAL_FILL, k)
		var face: Texture2D = Extra.far_head(e.who)
		draw_texture_rect(face, Rect2(c - MEDAL_PIXEL * k, face.get_size() * k), false)
	for u: Unit in units:
		var head: Texture2D = head_for(u)
		if head != null:
			var c: Vector2 = medal_center(u, cam.zoom.x)
			Pixels.disc_far(self, c, MEDAL_RADIUS + MEDAL_RIM, dot_color(u), k)
			Pixels.disc_far(self, c, MEDAL_RADIUS, MEDAL_FILL, k)
			draw_texture_rect(head, Rect2(c - MEDAL_PIXEL * k, head.get_size() * k), false)
			continue
		var at: Vector2 = u.position + Vector2(0.0, -DOT_RADIUS * k)
		Pixels.disc_far(self, at, DOT_RADIUS + 1.5, COLOR_OUTLINE, k)
		Pixels.disc_far(self, at, DOT_RADIUS, dot_color(u), k)
