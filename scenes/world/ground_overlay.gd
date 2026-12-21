extends Polygon2D

class_name GroundOverlay

## Ce qui se dessine sur le sol par-dessus l'herbe (#58) : herbe jaunie,
## sol mouillé et flaques, neige ; la teinte de la saison (#72), l'usure
## des sentiers (#97) et le paysage de la grande carte, sous-bois et
## collines (#132). Un seul polygone couvre toute la carte et
## un shader dessine les plaques (scenes/world/ground.gdshader) : léger pour
## le navigateur. Les touffes, les ressources et les personnages passent
## dessus.

const SHADER: Shader = preload("res://scenes/world/ground.gdshader")
const NOISE: Texture2D = preload("res://assets/shared/terrain/ground_noise.png")

var _weather_on: bool = false
var _season_on: bool = false
var _wear_on: bool = false
var _terrain_on: bool = false
var _flood_on: bool = false

func setup(map_w: int, map_h: int) -> void:
	polygon = PackedVector2Array([
		IsoUtils.tile_to_screen(-0.5, -0.5), IsoUtils.tile_to_screen(map_w - 0.5, -0.5),
		IsoUtils.tile_to_screen(map_w - 0.5, map_h - 0.5), IsoUtils.tile_to_screen(-0.5, map_h - 0.5),
	])
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("noise_tex", NOISE)
	mat.set_shader_parameter("map_size", Vector2(map_w, map_h))
	material = mat
	set_weather(0.0, 0.0, 0.0)

## Neige au sol, sol mouillé, herbe jaunie : de 0 à 1.
func set_weather(snow: float, wet: float, dry: float) -> void:
	var mat := material as ShaderMaterial
	mat.set_shader_parameter("snow", snow)
	mat.set_shader_parameter("wet", wet)
	mat.set_shader_parameter("dry", dry)
	_weather_on = snow > 0.001 or wet > 0.001 or dry > 0.001
	_update_visible()

## La teinte de l'herbe selon la saison (#72) : sa couleur, et son
## opacité dans l'alpha (0 : l'herbe telle qu'elle est dessinée).
func set_season(tint: Color) -> void:
	(material as ShaderMaterial).set_shader_parameter("season", tint)
	_season_on = tint.a > 0.001
	_update_visible()

func get_season() -> Color:
	return (material as ShaderMaterial).get_shader_parameter("season")

## L'usure des sentiers (#97) : une image d'une tuile par pixel (Trails),
## et s'il y a au moins une tuile usée.
func set_wear(wear_map: Texture2D, any: bool) -> void:
	(material as ShaderMaterial).set_shader_parameter("wear_map", wear_map)
	_wear_on = any
	_update_visible()

## Le paysage de la grande carte (#132) : forêts et collines (MapGen).
func set_terrain(terrain: Texture2D) -> void:
	var mat := material as ShaderMaterial
	mat.set_shader_parameter("terrain_map", terrain)
	mat.set_shader_parameter("has_terrain", terrain != null)
	_terrain_on = terrain != null
	_update_visible()

## Le tsunami (#76) : une image d'une tuile par pixel (rouge l'eau, vert la
## mer retirée, bleu la boue), ou null quand il n'y a plus rien.
func set_flood(flood: Texture2D) -> void:
	var mat := material as ShaderMaterial
	mat.set_shader_parameter("flood_map", flood)
	mat.set_shader_parameter("has_flood", flood != null)
	_flood_on = flood != null
	_update_visible()

func has_terrain() -> bool:
	return _terrain_on

func _update_visible() -> void:
	visible = _weather_on or _season_on or _wear_on or _terrain_on or _flood_on

func get_param(name: StringName) -> float:
	return float((material as ShaderMaterial).get_shader_parameter(name))
