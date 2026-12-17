shader_type canvas_item;

// Silhouette (#168) : un personnage caché par un arbre ou un bâtiment se
// redessine par-dessus, d'une couleur unie (celle de son camp), en gardant
// la forme de son dessin.

uniform vec4 tint : source_color = vec4(0.3, 0.6, 1.0, 0.6);

void fragment() {
	float a = texture(TEXTURE, UV).a;
	COLOR = vec4(tint.rgb, a * tint.a);
}
