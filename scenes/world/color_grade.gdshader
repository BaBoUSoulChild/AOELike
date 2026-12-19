shader_type canvas_item;

// Couleurs vives (retour du test de la V1 : « les couleurs sont un
// peu ternes ») : une passe sur l'image du monde, sous l'interface.
// Nouveau style : elle respecte les pastels. Au lieu de relever toutes les
// couleurs d'un coup (saturation × 1,25), elle avive surtout les couleurs
// passées (« vibrance ») et laisse les teintes déjà franches ; le contraste
// reste doux pour ne pas pousser les ombres prune vers le noir.
// vibrance 0, saturation 1 et contraste 1 : l'image d'origine.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float vibrance = 0.0;
uniform float saturation = 1.0;
uniform float contrast = 1.0;

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	float hi = max(c.r, max(c.g, c.b));
	float lo = min(c.r, min(c.g, c.b));
	float sat = hi > 0.0 ? (hi - lo) / hi : 0.0;
	c = mix(vec3(l), c, saturation + vibrance * (1.0 - sat));
	c = (c - 0.5) * contrast + 0.5;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
