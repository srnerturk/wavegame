shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;
// Light that breaks out of a dying giant: rays that multiply and grow, always facing the camera.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.55, 0.2);
uniform float power : hint_range(0.0, 1.0) = 0.0;
uniform float fade : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2] * size, MODEL_MATRIX[3]
	);
}

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float far = length(at);
	float turn = atan(at.y, at.x) / TAU + 0.5;
	// Whole numbers of cells around the circle, so that the rays have no seam.
	float lit = 0.0;
	for (int i = 0; i < 2; i++) {
		float count = i == 0 ? 9.0 : 17.0;
		float place = fract(turn + TIME * (i == 0 ? 0.03 : -0.05)) * count;
		float seed = hash(vec2(mod(floor(place), count), float(i) + 2.0));
		// Each ray has its own moment to break out.
		float out_now = smoothstep(seed * 0.8, seed * 0.8 + 0.2, power);
		float slim = 1.0 - smoothstep(0.0, 0.25 + 0.2 * seed, abs(fract(place) - 0.5));
		lit += slim * out_now * (1.0 - smoothstep(0.0, 0.45 + 0.55 * seed, far));
	}
	float heart = pow(max(0.0, 1.0 - far * 1.6), 3.0) * power * 2.0;
	ALBEDO = color * lit * 1.4 + mix(color, vec3(1.0), 0.6) * heart;
	ALPHA = 1.0 - fade;
}
