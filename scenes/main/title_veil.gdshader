shader_type canvas_item;

// Le voile de l'écran titre (TitleBackdrop) : la carte grisée, teintée de
// prune, plus sombre sur les bords ; « fade » la couvre entre deux plans.
uniform float grey : hint_range(0.0, 1.0) = 0.35;
uniform float veil : hint_range(0.0, 1.0) = 0.22;
uniform float vignette : hint_range(0.0, 2.0) = 0.55;
uniform float fade : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint : source_color = vec4(0.235, 0.184, 0.271, 1.0);

void fragment() {
	vec3 c = texture(TEXTURE, UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 g = mix(c, vec3(l), grey);
	g = mix(g, tint.rgb, veil);
	vec2 d = UV - 0.5;
	g *= 1.0 - vignette * dot(d, d) * 1.6;
	g = mix(g, tint.rgb, fade);
	COLOR = vec4(g, 1.0);
}
