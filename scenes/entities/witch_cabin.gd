extends Node2D

class_name WitchCabin

## La cabane de la sorcière du mode Histoire (quête 8), dans la forêt de l'est :
## sa hutte, une fumée violette qui se voit de loin, et elle, quand on frappe.
## Un décor : elle ne jette pas de sort et on ne l'attaque pas.

const HUT: Vector2i = Vector2i(2, 2)
const CLEAR: int = 7
const KEY: Vector2 = Vector2(6.0, -19.0)
const PURPLE: Color = Color(0.5, 0.32, 0.62)

var game: Node2D = null
var witch: Extra = null
var smoke: SmokeColumn = null

func setup(g: Node2D, top: Vector2i) -> void:
	game = g
	position = game.footprint_center(top, HUT.x)
	# les arbres de devant tombent aussi : leur feuillage la cacherait
	game.clear_area(top - Vector2i.ONE * 2, HUT + Vector2i.ONE * CLEAR)
	var hut := Sprite2D.new()
	hut.texture = WitchHut.TEXTURES[0]
	hut.offset = WitchHut.CANVAS / 2.0 - WitchHut.ANCHOR
	add_child(hut)
	# une vieille clé pend près de la porte ; personne n'en parle
	var key := Sprite2D.new()
	key.texture = preload("res://assets/shared/resources/old_key.png")
	key.position = KEY
	add_child(key)
	smoke = SmokeColumn.new(PURPLE, 360.0)
	smoke.position = Vector2(10.0, -128.0)
	add_child(smoke)
	game._units_container.add_child(self)
	var tiles: Array[Vector2i] = []
	for dx in HUT.x:
		for dy in HUT.y:
			tiles.append(top + Vector2i(dx, dy))
	game._block(self, tiles)

## Elle vient sur le seuil.
func come_out() -> void:
	if witch == null:
		witch = Extra.new("witch")
		witch.position = position + Vector2(-22.0, 34.0)
		game._units_container.add_child(witch)
		witch.walk(PackedVector2Array([position + Vector2(-20.0, 78.0)]), 55.0)

func go_in() -> void:
	if witch != null:
		witch.arrive()
		witch.walk(PackedVector2Array([position + Vector2(-22.0, 34.0)]), 90.0)
		witch.vanish()
		witch = null
