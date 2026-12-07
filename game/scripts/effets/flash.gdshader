shader_type canvas_item;
// Le flash blanc d'un coup (fiche docs/fiches/impact.md) : flash = 0 → image normale, 1 → silhouette blanche.
uniform float flash : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	COLOR.rgb = mix(COLOR.rgb, vec3(1.0), flash);
}
