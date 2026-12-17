shader_type canvas_item;

// Couleurs plus vives (retour du test de la V1 : « les couleurs sont un
// peu ternes ») : une passe sur l'image du monde, sous l'interface.
// saturation 1 et contraste 1 : l'image d'origine.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float saturation = 1.25;
uniform float contrast = 1.08;

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, saturation);
	c = (c - 0.5) * contrast + 0.5;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
