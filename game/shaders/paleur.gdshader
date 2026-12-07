// Fait pâlir les couleurs de ce qui est déjà dessiné à l'écran (le monde), selon `force` (0 à 1).
// Utilisé par l'instinct (scripts/interface/instinct.gd).
shader_type canvas_item;

uniform sampler2D ecran : hint_screen_texture, filter_nearest;
uniform float force = 0.0;

void fragment() {
	vec4 couleur = texture(ecran, SCREEN_UV);
	float gris = dot(couleur.rgb, vec3(0.3, 0.59, 0.11));
	// Vers le gris, et un peu plus clair : le monde « pâlit ».
	COLOR = vec4(mix(couleur.rgb, vec3(gris) * 0.9 + 0.08, force), 1.0);
}
