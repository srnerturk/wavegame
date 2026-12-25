shader_type spatial;
render_mode unshaded, blend_add, depth_test_disabled, depth_draw_never, shadows_disabled;
// Dust in the air around a fire that catches its light. Without the depth test no wall cuts it off.

uniform vec3 color : source_color = vec3(1.0, 0.74, 0.36);
uniform float strength = 0.16;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	float near = max(0.0, 1.0 - length(UV - 0.5) * 2.0);
	ALBEDO = color * near * near * (0.6 + 0.4 * near) * strength;
}
