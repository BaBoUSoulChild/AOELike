// Les toits d'ardoise de Port-Héron (mode Histoire, #270) : le rose des
// tuiles, et lui seul, devient gris bleuté. Le dessin, ses états et ses
// ombres restent ceux du bâtiment.
shader_type canvas_item;

void fragment() {
	vec4 c = COLOR;
	float hi = max(c.r, max(c.g, c.b));
	float lo = min(c.r, min(c.g, c.b));
	// du rose : rouge dominant, le bleu au moins au niveau du vert (le bois
	// et la terre, eux, ont moins de bleu que de vert)
	float rose = step(0.10, hi - lo) * step(hi, c.r + 0.001) * step(c.g - 0.012, c.b);
	// et les tuiles au soleil, plus pêche, bien plus claires que le bois
	float peach = step(0.85, c.r) * step(0.10, c.r - c.g) * step(c.g - 0.09, c.b);
	float pink = max(rose, peach);
	float v = dot(c.rgb, vec3(0.45, 0.35, 0.20));
	COLOR.rgb = mix(c.rgb, vec3(0.80, 0.88, 1.02) * v * 0.92, pink);
}
