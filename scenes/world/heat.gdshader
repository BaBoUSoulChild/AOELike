shader_type canvas_item;

// Canicule (#58) : l'air ondule au-dessus du sol. Le dessin de l'écran est
// légèrement décalé par de petites vagues ; strength = 0 : rien ne bouge.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float strength = 0.0;

void fragment() {
	float wave = sin(SCREEN_UV.y * 90.0 + TIME * 3.0) * sin(SCREEN_UV.x * 23.0 + TIME * 1.3);
	vec2 uv = SCREEN_UV + vec2(wave * 0.0012 * strength, 0.0);
	COLOR = vec4(texture(screen_tex, uv).rgb, 1.0);
}
