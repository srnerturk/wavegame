shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
// The red of what is about to strike, once more over all the light of the fight: beams and flames are added
// to the picture and would wash it out. Strongest at the edge, where a shape is recognised.

uniform vec3 ember : source_color = vec3(1.0, 0.28, 0.13);
// How much of what lies below it hides, in the middle of the body and at its edge.
uniform float middle : hint_range(0.0, 1.0) = 0.72;
uniform float edge : hint_range(0.0, 1.0) = 0.96;
// So much of it is there from the first moment of a warning.
uniform float at_once : hint_range(0.0, 1.0) = 0.62;
// The same as in toon.gdshaderinc.
instance uniform float menace : instance_index(6) = 0.0;

void vertex() {
	// Whoever threatens nobody costs no pixel.
	if (menace <= 0.0) {
		VERTEX = vec3(0.0);
	}
}

void fragment() {
	float turned = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.5);
	float up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y;
	// Darker below, so that the body keeps its form under the red.
	float form = 0.5 + 0.45 * smoothstep(-0.5, 0.8, up);
	ALBEDO = ember * (form * mix(0.55, 1.0, menace) + turned);
	ALPHA = mix(at_once, 1.0, menace) * mix(middle, edge, smoothstep(0.0, 0.35, turned));
}
