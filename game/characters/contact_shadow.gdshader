shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
// Shade right under a body, so that it stands on the ground whatever the light does.

uniform float strength : hint_range(0.0, 1.0) = 0.0;

#include "res://game/feedback/ground.gdshaderinc"

const float CLEARANCE = 0.02;

void vertex() {
	VERTEX = lie_on_ground(VERTEX, MODEL_MATRIX, CLEARANCE);
}

void fragment() {
	float near = 1.0 - smoothstep(0.15, 1.0, length(UV - 0.5) * 2.0);
	ALBEDO = vec3(0.004, 0.005, 0.012);
	ALPHA = near * strength;
}
