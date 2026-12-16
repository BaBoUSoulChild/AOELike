extends Polygon2D

class_name GrassGround

## L'herbe de toute la carte (#130) : un seul polygone, dessiné par un shader
## (scenes/world/grass.gdshader) qui retrouve pour chaque pixel la tuile et
## le morceau de pré de l'atlas. Avant, une image par tuile : 37 000 sur une
## carte de 192 × 192, trop lourd pour le navigateur.

const SHADER: Shader = preload("res://scenes/world/grass.gdshader")
const ATLAS: Texture2D = preload("res://assets/shared/terrain/grass_atlas.png")
## L'atlas contient PERIOD × PERIOD tuiles qui se raccordent entre elles.
const PERIOD: int = 8

func setup(map_w: int, map_h: int) -> void:
	polygon = PackedVector2Array([
		IsoUtils.tile_to_screen(-0.5, -0.5), IsoUtils.tile_to_screen(map_w - 0.5, -0.5),
		IsoUtils.tile_to_screen(map_w - 0.5, map_h - 0.5), IsoUtils.tile_to_screen(-0.5, map_h - 0.5),
	])
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("atlas", ATLAS)
	mat.set_shader_parameter("period", PERIOD)
	material = mat
