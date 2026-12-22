shader_type canvas_item;
render_mode unshaded;

// L'anneau de sélection, calculé pixel par pixel sur la grille des dessins :
// un pixel de l'anneau = un pixel du bateau ou du villageois. Pas de lissage :
// le crantage doit se voir, c'est du pixel art.

uniform vec2 radii = vec2(25.0);
uniform float heading = 0.0;
uniform float band = 3.0;
uniform vec4 light : source_color = vec4(1.0);
uniform vec4 mid : source_color = vec4(1.0);
uniform vec4 dark : source_color = vec4(1.0);
uniform vec4 edge : source_color = vec4(0.0, 0.0, 0.0, 1.0);

varying vec2 local;

void vertex() {
	local = VERTEX;
}

// Distance à l'écran, en pixels, entre ce point et l'ellipse posée au sol.
float dist(vec2 p) {
	float c = cos(heading);
	float s = sin(heading);
	vec2 g = vec2(p.x, p.y * 2.0);
	vec2 q = vec2(c * g.x + s * g.y, c * g.y - s * g.x);
	float f = max(length(q / radii), 0.001);
	vec2 k = q / (radii * radii) / f;
	vec2 slope = vec2(c * k.x - s * k.y, (s * k.x + c * k.y) * 2.0);
	return (f - 1.0) / max(length(slope), 0.0001);
}

bool gold(vec2 p) {
	return abs(dist(p)) < band * 0.5;
}

void fragment() {
	vec2 p = floor(local) + 0.5;
	vec4 c = vec4(0.0);
	if (gold(p)) {
		// la lumière vient d'en haut à gauche : trois tons francs
		float lit = -dot(normalize(p * vec2(1.0, 2.0)), vec2(0.8, 0.6));
		c = lit > 0.45 ? light : (lit > -0.45 ? mid : dark);
	} else if (gold(p + vec2(1.0, 0.0)) || gold(p - vec2(1.0, 0.0))
			|| gold(p + vec2(0.0, 1.0)) || gold(p - vec2(0.0, 1.0))) {
		c = edge;
	}
	COLOR = c * COLOR;
}
