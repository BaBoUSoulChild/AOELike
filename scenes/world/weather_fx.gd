extends CanvasLayer

class_name WeatherFX

## Ce que la météo montre à l'écran (#58), sous l'interface : gouttes de
## pluie, flocons, voile de brouillard, éclairs, air qui ondule pendant la
## canicule. Léger pour le navigateur : les gouttes sont des traits dessinés
## d'un seul coup, et rien n'est dessiné par beau temps.

const NOISE: Texture2D = preload("res://assets/shared/terrain/ground_noise.png")
const HEAT_SHADER: Shader = preload("res://scenes/world/heat.gdshader")
## Gouttes à l'écran : jusqu'à 220 sous l'orage ; flocons : 140.
const MAX_DROPS: int = 220
const MAX_FLAKES: int = 140
const RAIN_SPEED: float = 620.0
const SNOW_SPEED: float = 55.0
const FLASH_TIME: float = 0.35

## Les gouttes et les flocons, en coordonnées d'écran.
class Precip extends Node2D:
	var drops: PackedVector2Array = []
	var speeds: PackedFloat32Array = []
	var phases: PackedFloat32Array = []
	var rain: int = 0
	var snow: int = 0
	var slant: float = 0.15
	var tint: Color = Color.WHITE
	## La hauteur d'une goutte, en pixels, et ses images par pente.
	const STREAK: int = 10
	static var _streaks: Dictionary = {}
	var t: float = 0.0
	var _rng := RandomNumberGenerator.new()

	func _process(delta: float) -> void:
		t += delta
		var size: Vector2 = get_viewport_rect().size
		var want: int = rain + snow
		while drops.size() < want:
			drops.append(Vector2(_rng.randf() * size.x, _rng.randf() * size.y))
			speeds.append(_rng.randf_range(0.8, 1.2))
			phases.append(_rng.randf() * TAU)
		if drops.size() > want:
			drops.resize(want)
			speeds.resize(want)
			phases.resize(want)
		for i in drops.size():
			var p: Vector2 = drops[i]
			if i < rain:
				p += Vector2(slant, 1.0) * RAIN_SPEED * speeds[i] * delta
			else:
				p += Vector2(slant * 0.4 + sin(t * 1.5 + phases[i]) * 0.5, 1.0) * SNOW_SPEED * speeds[i] * delta
			if p.y > size.y:
				p = Vector2(_rng.randf() * size.x, -4.0)
			p.x = fposmod(p.x, size.x)
			drops[i] = p
		visible = want > 0
		if visible:
			queue_redraw()

	## Une goutte penchée de `lean` pixels, en escalier ; une image par pente.
	static func _streak_texture(lean: int) -> Texture2D:
		if not _streaks.has(lean):
			var im: Image = Image.create(absi(lean) + 1, STREAK, false, Image.FORMAT_RGBA8)
			for r: Rect2i in Pixels.steps(Vector2i(maxi(0, -lean), 0), Vector2i(maxi(0, lean), STREAK - 1), 1):
				im.fill_rect(r, Color.WHITE)
			_streaks[lean] = ImageTexture.create_from_image(im)
		return _streaks[lean]

	func _draw() -> void:
		if rain > 0:
			var streak: Texture2D = _streak_texture(roundi(slant * STREAK))
			var half: float = streak.get_width() * 0.5
			for i in mini(rain, drops.size()):
				draw_texture(streak, (drops[i] - Vector2(half, STREAK)).round(), Color(0.75, 0.82, 0.95, 0.55) * tint)
		for i in range(rain, drops.size()):
			draw_rect(Rect2(drops[i], Vector2(2.0, 2.0)), Color(1.0, 1.0, 1.0, 0.9) * tint)

var precip: Precip = null
const FOG_SHADER: String = "shader_type canvas_item;\nvoid fragment() {\n\tfloat v = texture(TEXTURE, UV).r;\n\tCOLOR = vec4(vec3(0.94, 0.95, 0.97), v * COLOR.a);\n}\n"
var fog: ColorRect = null
var fog_noise: TextureRect = null
var flash: ColorRect = null
var heat: ColorRect = null
var _flash_left: float = 0.0
var _fog_t: float = 0.0

func _ready() -> void:
	layer = 5
	fog = ColorRect.new()
	fog.color = Color(0.91, 0.87, 0.94, 0.0)  # brume lilas (nouveau style)
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fog.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fog)
	fog_noise = TextureRect.new()
	fog_noise.texture = NOISE
	fog_noise.stretch_mode = TextureRect.STRETCH_TILE
	fog_noise.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fog_noise.anchor_right = 1.0
	fog_noise.anchor_bottom = 1.0
	fog_noise.offset_left = -256.0
	fog_noise.offset_top = -256.0
	fog_noise.scale = Vector2(2.0, 1.0)
	fog_noise.modulate = Color(1, 1, 1, 0.0)
	# le bruit du sol est en couleurs : le voile n'en garde que l'intensité,
	# en blanc (sinon des taches roses et vertes, recette du sprint 12)
	var fog_mat := ShaderMaterial.new()
	fog_mat.shader = Shader.new()
	fog_mat.shader.code = FOG_SHADER
	fog_noise.material = fog_mat
	add_child(fog_noise)
	heat = ColorRect.new()
	heat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heat.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mat := ShaderMaterial.new()
	mat.shader = HEAT_SHADER
	heat.material = mat
	heat.visible = false
	add_child(heat)
	precip = Precip.new()
	add_child(precip)
	flash = ColorRect.new()
	flash.color = Color(1.0, 1.0, 0.95, 0.0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(flash)

## Ce que montre l'écran : pluie (0 à 1, l'orage compte double), neige,
## brouillard, canicule, vent (inclinaison des gouttes), lumière du moment.
func show_weather(rain: float, snow: float, fog_amount: float, heat_amount: float, wind: float, light: Color) -> void:
	precip.rain = roundi(clampf(rain, 0.0, 2.0) * MAX_DROPS * 0.5)
	precip.snow = roundi(clampf(snow, 0.0, 1.0) * MAX_FLAKES)
	precip.slant = 0.08 + 0.12 * wind
	precip.tint = Color(light.r, light.g, light.b, 1.0)
	fog.color.a = 0.42 * fog_amount
	fog.visible = fog_amount > 0.001
	fog_noise.modulate.a = 0.18 * fog_amount
	fog_noise.visible = fog.visible
	heat.visible = heat_amount > 0.05
	(heat.material as ShaderMaterial).set_shader_parameter("strength", heat_amount)

## Un éclair : l'écran blanchit un instant.
func lightning() -> void:
	_flash_left = FLASH_TIME

func is_flashing() -> bool:
	return _flash_left > 0.0

func _process(delta: float) -> void:
	_fog_t += delta
	if fog_noise.visible:
		fog_noise.position = Vector2(fposmod(_fog_t * 6.0, 256.0) - 256.0, -256.0 + sin(_fog_t * 0.2) * 10.0)
	_flash_left = maxf(0.0, _flash_left - delta)
	flash.visible = _flash_left > 0.0
	if flash.visible:
		# deux éclats rapprochés, puis s'éteint
		var k: float = _flash_left / FLASH_TIME
		flash.color.a = 0.55 * k * (0.6 + 0.4 * sin(k * 20.0))

func rain_drops() -> int:
	return precip.rain

func snow_flakes() -> int:
	return precip.snow
