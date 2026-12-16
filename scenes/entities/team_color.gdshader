shader_type canvas_item;

// Couleur de camp (#56) : les tissus clairs et peu colorés du dessin (tunique,
// cotte) prennent la couleur du camp. Le reste du dessin ne change pas, et
// l'on n'a pas à redessiner chaque personnage pour chaque camp.

uniform vec4 team_color : source_color = vec4(0.78, 0.2, 0.16, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.8;

void fragment() {
	vec4 c = COLOR;
	float hi = max(c.r, max(c.g, c.b));
	float lo = min(c.r, min(c.g, c.b));
	float sat = hi > 0.0 ? (hi - lo) / hi : 0.0;
	float pick = (1.0 - smoothstep(0.08, 0.16, sat)) * smoothstep(0.45, 0.7, hi);
	vec3 tinted = team_color.rgb * min(1.0, hi * 1.2);
	COLOR = vec4(mix(c.rgb, tinted, pick * strength), c.a);
}
