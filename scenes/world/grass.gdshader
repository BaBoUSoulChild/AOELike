shader_type canvas_item;

// L'herbe de toute la carte d'un seul bloc (#130). Avant, chaque tuile était
// une image (400 sur 20 × 20, près de 37 000 sur 192 × 192) : trop pour le
// navigateur. Ce shader retrouve, pour chaque pixel du sol, la tuile qui le
// contient et le pixel de l'atlas d'herbe qu'elle montrait : le pré reste
// exactement le même, sans couture, quelle que soit la taille de la carte.
// L'atlas est un seul pré peint puis découpé en period × period losanges de
// 128 × 64 (tools/terrain/generate_grass.py) ; la tuile (tx, ty) montre la
// case (tx % period, ty % period).

uniform sampler2D atlas : filter_nearest, repeat_disable;
uniform int period = 8;

varying vec2 world_pos;

void vertex() {
	world_pos = VERTEX;
}

void fragment() {
	// coordonnées de tuile (centre des tuiles sur les entiers)
	vec2 t = vec2(world_pos.x / 64.0 + world_pos.y / 32.0, world_pos.y / 32.0 - world_pos.x / 64.0) * 0.5;
	vec2 tile = floor(t + 0.5);
	vec2 centre = vec2((tile.x - tile.y) * 64.0, (tile.x + tile.y) * 32.0);
	vec2 local = world_pos - centre + vec2(64.0, 32.0);
	vec2 frame = mod(tile, float(period));
	vec2 px = frame * vec2(128.0, 64.0) + clamp(floor(local), vec2(0.0), vec2(127.0, 63.0)) + 0.5;
	vec4 c = texture(atlas, px / vec2(textureSize(atlas, 0)));
	COLOR = vec4(c.rgb, 1.0);
}
