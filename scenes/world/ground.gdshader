shader_type canvas_item;

// Le sol par-dessus l'herbe (#58) : la teinte de la saison (#72), herbe jaunie par la canicule, sol
// mouillé et flaques après la pluie, neige qui blanchit le pré peu à peu.
// Un seul polygone couvre toute la carte ; ses sommets sont en pixels du
// monde. Grain de 2 pixels, comme le pixel art du jeu.

uniform sampler2D noise_tex : repeat_enable, filter_nearest;
uniform float snow = 0.0;
uniform float wet = 0.0;
uniform float dry = 0.0;
// la saison (#72) : couleur, et opacité dans l'alpha
uniform vec4 season = vec4(1.0, 1.0, 1.0, 0.0);

varying vec2 world_pos;

void vertex() {
	world_pos = VERTEX;
}

// Ajoute une couche (couleur, opacité) par-dessus : prémultiplié.
vec4 over(vec4 base, vec3 col, float a) {
	return vec4(col * a + base.rgb * (1.0 - a), a + base.a * (1.0 - a));
}

void fragment() {
	vec2 p = floor(world_pos / 2.0) * 2.0;
	// vue isométrique : les taches suivent le sol (aplaties en hauteur)
	vec2 g = vec2(p.x, p.y * 2.0);
	vec3 n = texture(noise_tex, g / 1024.0).rgb;
	float fine = texture(noise_tex, g / 256.0 + vec2(0.31, 0.77)).g;
	vec4 c = vec4(0.0);
	// saison : l'herbe change de teinte, un peu inégale d'une plaque à l'autre
	if (season.a > 0.001) {
		c = over(c, season.rgb, season.a * (0.7 + 0.6 * n.g * fine));
	}
	// canicule : l'herbe jaunit par plaques
	if (dry > 0.001) {
		float m = smoothstep(1.0 - dry, 1.0 - dry + 0.2, n.r * 0.7 + fine * 0.3);
		c = over(c, vec3(0.78, 0.7, 0.32), 0.45 * m * dry);
	}
	// pluie : le sol s'assombrit, des flaques se forment dans les creux
	if (wet > 0.001) {
		c = over(c, vec3(0.08, 0.12, 0.1), 0.22 * wet);
		float puddle = step(1.0 - 0.14 * wet, n.b) * step(0.25, fine);
		c = over(c, mix(vec3(0.42, 0.52, 0.66), vec3(0.62, 0.7, 0.8), fine), 0.6 * puddle);
	}
	// neige : des plaques blanches qui s'étendent jusqu'à tout couvrir
	if (snow > 0.001) {
		float level = n.r * 0.75 + fine * 0.25;
		float cover = step(level, snow * 1.15 - 0.05);
		vec3 white = mix(vec3(0.86, 0.9, 0.97), vec3(0.97, 0.98, 1.0), fine);
		c = over(c, white, 0.94 * cover);
	}
	COLOR = c.a > 0.0 ? vec4(c.rgb / c.a, c.a) : vec4(0.0);
}
