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
// les sentiers (#97) : un pixel par tuile, 0 herbe, 1/3 foulée, 2/3
// sentier, 1 terre battue ; lu en filtrage linéaire pour des bords doux
uniform sampler2D wear_map : filter_linear, repeat_disable;
uniform vec2 map_size = vec2(20.0, 20.0);
// le paysage de la grande carte (#132) : un pixel par tuile, rouge = forêt
// (sous-bois), vert = colline, bleu = eau (#73 : 1 dans l'eau, 0,5 et 0,25
// sur les deux tuiles de la plage ; dans l'eau, le rouge dit la profondeur) ;
// lu en filtrage linéaire pour des bords doux
uniform sampler2D terrain_map : filter_linear, repeat_disable;
uniform bool has_terrain = false;
// le tsunami (#76) : un pixel par tuile, rouge = l'eau de la vague, vert = la
// mer retirée (sable découvert), bleu = la boue qu'elle laisse ; filtrage
// linéaire pour des bords doux (l'écume suit le bord de l'eau)
uniform sampler2D flood_map : filter_linear, repeat_disable;
uniform bool has_flood = false;

varying vec2 world_pos;

void vertex() {
	world_pos = VERTEX;
}

// L'eau (#73) : rampe Eau, plus profonde au large, des reflets qui ondulent
// là où deux bruits qui glissent se croisent ; le temps en petits pas,
// comme une animation en pixel art.
vec3 water_color(vec2 g, float depth, vec3 n, float fine) {
	float t = floor(TIME * 8.0) / 8.0;
	vec3 water = mix(vec3(0.475, 0.635, 0.80), vec3(0.30, 0.46, 0.70), smoothstep(0.0, 0.8, depth));
	water = mix(water, vec3(0.40, 0.57, 0.77), step(0.62, n.b) * 0.5);
	float a = texture(noise_tex, g / 340.0 + vec2(t * 0.012, t * 0.005)).r;
	float b = texture(noise_tex, g / 290.0 + vec2(0.5, 0.2) - vec2(t * 0.008, t * 0.011)).r;
	if (abs(a - b) < 0.018) {
		water = mix(water, vec3(0.64, 0.77, 0.87), 0.85);
	}
	if (abs(a - b) < 0.006 && fine > 0.5) {
		water = vec3(0.86, 0.92, 0.97);
	}
	return water;
}

vec3 foam_color(float fine) {
	return mix(vec3(0.64, 0.77, 0.87), vec3(0.91, 0.95, 0.98), step(0.5, fine));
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
	// l'eau (#73) couvre tout : sa couleur, opaque, à la fin
	vec4 water_out = vec4(0.0);
	vec2 tile = vec2(p.x / 64.0 + p.y / 32.0, p.y / 32.0 - p.x / 64.0) * 0.5;
	// paysage (#132) : collines plus claires, sous-bois vert d'eau
	if (has_terrain) {
		vec3 land = texture(terrain_map, (tile + 0.5) / map_size).rgb;
		float edge = (n.g - 0.5) * 0.35 + (fine - 0.5) * 0.15;
		// l'eau (#73) : le bord suit la limite des tuiles, à peine irrégulier
		float wv = land.b + (n.g - 0.5) * 0.06 + (fine - 0.5) * 0.03;
		if (wv > 0.75) {
			vec3 water = water_color(g, clamp(land.r, 0.0, 1.0), n, fine);
			// l'écume le long de la rive, qui va et vient
			float swash = 0.80 + 0.035 * sin(TIME * 1.6 + n.r * 9.0);
			if (wv < swash) {
				water = foam_color(fine);
			}
			water_out = vec4(water, 1.0);
		}
		// la plage : du sable le long de l'eau (rampe Sable)
		float beach = smoothstep(0.40, 0.48, wv);
		if (beach > 0.001) {
			vec3 sand = mix(vec3(0.925, 0.84, 0.65), vec3(0.965, 0.90, 0.72), step(0.55, n.g));
			// sable mouillé tout contre l'eau
			sand = mix(sand, vec3(0.80, 0.74, 0.62), smoothstep(0.62, 0.72, wv));
			c = over(c, sand, 0.9 * beach);
			if (fine > 0.92) {
				c = over(c, vec3(0.984, 0.925, 0.776), 0.8 * beach);
			}
		}
		float hill = smoothstep(0.25, 0.75, land.g + edge) * (1.0 - beach);
		if (hill > 0.001) {
			// collines : un vert tendre plus clair et plus doré (rampes Feuillage et Sable)
			vec3 hill_col = mix(vec3(0.80, 0.87, 0.64), vec3(0.88, 0.89, 0.68), n.r);
			c = over(c, hill_col, 0.55 * hill);
			// quelques pierres affleurent sur les pentes
			if (fine > 0.9 && n.b > 0.55) {
				c = over(c, vec3(0.93, 0.88, 0.80), 0.8 * hill);
			}
		}
		float forest = smoothstep(0.3, 0.8, land.r + edge) * (1.0 - beach);
		if (forest > 0.001) {
			// sous-bois : vert d'eau à l'ombre des arbres, jamais sombre (rampe Feuillage)
			vec3 floor_col = mix(vec3(0.50, 0.66, 0.56), vec3(0.56, 0.72, 0.58), n.g);
			c = over(c, floor_col, 0.5 * forest);
			// feuilles mortes et aiguilles
			if (fine > 0.8) {
				c = over(c, vec3(0.88, 0.67, 0.48), 0.45 * forest);
			}
		}
	}
	// le tsunami (#76)
	if (has_flood) {
		vec3 fl = texture(flood_map, (tile + 0.5) / map_size).rgb;
		// la mer s'est retirée : le sable mouillé à nu, quelques flaques
		if (water_out.a > 0.0 && fl.g + (n.g - 0.5) * 0.1 > 0.5) {
			vec3 bare = mix(vec3(0.80, 0.74, 0.62), vec3(0.72, 0.68, 0.60), step(0.6, n.r));
			if (fine > 0.85) {
				bare = vec3(0.64, 0.77, 0.87);
			}
			water_out = vec4(bare, 1.0);
		}
		// la boue : le sol détrempé, qui sèche
		if (fl.b > 0.01) {
			c = over(c, mix(vec3(0.47, 0.39, 0.33), vec3(0.41, 0.34, 0.30), step(0.5, n.g)), 0.72 * fl.b);
			if (fine > 0.88) {
				c = over(c, vec3(0.64, 0.77, 0.87), 0.6 * fl.b);
			}
		}
		// l'eau de la vague, l'écume blanche sur son bord qui avance
		float fv = fl.r + (n.g - 0.5) * 0.1 + (fine - 0.5) * 0.04;
		if (fv > 0.45) {
			vec3 wave = water_color(g, 0.1, n, fine);
			if (fv < 0.62 + 0.05 * sin(TIME * 3.0 + n.r * 8.0)) {
				wave = foam_color(fine);
			}
			water_out = vec4(wave, 1.0);
		}
	}
	// saison : l'herbe change de teinte, un peu inégale d'une plaque à l'autre
	if (season.a > 0.001) {
		c = over(c, season.rgb, season.a * (0.7 + 0.6 * n.g * fine));
	}
	// canicule : l'herbe jaunit par plaques
	if (dry > 0.001) {
		float m = smoothstep(1.0 - dry, 1.0 - dry + 0.2, n.r * 0.7 + fine * 0.3);
		c = over(c, vec3(0.94, 0.88, 0.68), 0.4 * m * dry);
	}
	// sentiers : l'usure, entre les centres des tuiles, bordée de taches
	float wear = texture(wear_map, (tile + 0.5) / map_size).r;
	if (wear > 0.01) {
		float v = wear * 1.15 + (n.g - 0.5) * 0.3 + (fine - 0.5) * 0.04;
		if (v > 0.2) {
			// herbe foulée : couchée, plus claire
			c = over(c, vec3(0.82, 0.87, 0.64), 0.6 * smoothstep(0.2, 0.3, v));
		}
		if (v > 0.5) {
			// sentier : la terre apparaît, quelques cailloux
			// la terre : rampe Sable, en aplat
			vec3 dirt = mix(vec3(0.925, 0.78, 0.584), vec3(0.965, 0.863, 0.667), step(0.6, n.g));
			c = over(c, dirt, 0.82);
			if (fine > 0.93) {
				c = over(c, vec3(0.984, 0.925, 0.776), 0.9);
			}
		}
		if (v > 0.82) {
			// terre battue : tassée, plus sombre et plus lisse
			c = over(c, vec3(0.851, 0.663, 0.51), 0.85);
		}
	}
	// pluie : le sol s'assombrit, des flaques se forment dans les creux
	if (wet > 0.001) {
		// mouillé : le sol prend un reflet bleu (rampe Eau), sans noircir
		c = over(c, vec3(0.35, 0.5, 0.7), 0.2 * wet);
		float puddle = step(1.0 - 0.14 * wet, n.b) * step(0.25, fine);
		c = over(c, mix(vec3(0.475, 0.635, 0.8), vec3(0.64, 0.77, 0.87), step(0.6, fine)), 0.75 * puddle);
	}
	// neige : des plaques blanches qui s'étendent jusqu'à tout couvrir
	if (snow > 0.001) {
		float level = n.r * 0.75 + fine * 0.25;
		float cover = step(level, snow * 1.15 - 0.05);
		// neige : blanc lilas (rampe Brume), en aplats
		vec3 white = mix(vec3(0.91, 0.87, 0.94), vec3(0.97, 0.95, 0.98), step(0.5, fine));
		c = over(c, white, 0.94 * cover);
	}
	COLOR = water_out.a > 0.0 ? water_out : (c.a > 0.0 ? vec4(c.rgb / c.a, c.a) : vec4(0.0));
}
