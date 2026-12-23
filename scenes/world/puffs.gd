extends Node2D

class_name Puffs

## De petites particules dessinées par un seul nœud (#51) : poussière sous
## les pieds, copeaux de bois, éclats de roche, fumée, feuilles qui tombent,
## scintillement de l'or. Léger pour le navigateur : un tableau, un dessin
## par image, et rien du tout quand il n'y a plus de particule.

## Une particule : position, vitesse, durée de vie, taille, couleur ; une
## texture (feuille, étincelle) ou un disque.
class Puff:
	var pos: Vector2
	var vel: Vector2
	var gravity: float = 0.0
	var life: float = 1.0
	var age: float = 0.0
	var size: float = 2.0
	var grow: float = 0.0
	var color: Color = Color.WHITE
	var texture: Texture2D = null
	var region: Rect2 = Rect2()
	## Feuille : elle se balance en tombant, puis reste au sol un moment.
	var sway: float = 0.0
	var ground_y: float = INF
	var phase: float = 0.0

## Au-delà, les plus anciennes disparaissent : jamais d'avalanche.
const MAX_PUFFS: int = 220

var _puffs: Array[Puff] = []

func add(p: Puff) -> void:
	if _puffs.size() >= MAX_PUFFS:
		_puffs.pop_front()
	_puffs.append(p)

func count() -> int:
	return _puffs.size()

func clear() -> void:
	_puffs.clear()
	queue_redraw()

func _process(delta: float) -> void:
	if _puffs.is_empty():
		return
	var keep: Array[Puff] = []
	for p: Puff in _puffs:
		p.age += delta
		if p.age >= p.life:
			continue
		if p.pos.y < p.ground_y:
			p.vel.y += p.gravity * delta
			p.pos += p.vel * delta
			if p.sway != 0.0:
				p.pos.x += sin(p.age * 3.0 + p.phase) * p.sway * delta
			if p.pos.y >= p.ground_y:
				p.pos.y = p.ground_y
		p.size += p.grow * delta
		keep.append(p)
	_puffs = keep
	queue_redraw()

func _draw() -> void:
	for p: Puff in _puffs:
		var fade: float = 1.0 - clampf((p.age - p.life * 0.6) / (p.life * 0.4), 0.0, 1.0)
		var c: Color = Color(p.color.r, p.color.g, p.color.b, p.color.a * fade)
		if p.texture != null:
			var s: Vector2 = p.region.size * p.size
			draw_texture_rect_region(p.texture, Rect2(p.pos - s * 0.5, s), p.region, c)
		else:
			var r: float = absf(p.size)
			draw_texture_rect(Disc.white(), Rect2(p.pos - Vector2(r, r), Vector2(r, r) * 2.0), false, c)
