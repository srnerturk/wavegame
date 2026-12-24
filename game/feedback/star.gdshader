shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A four-pointed glint that always faces the camera.

uniform vec3 color : source_color = vec3(0.6, 1.0, 1.0);
uniform float fade : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2] * size, MODEL_MATRIX[3]
	);
}

void fragment() {
	vec2 at = abs(UV * 2.0 - 1.0);
	float reach = max(0.0, 1.0 - max(at.x, at.y));
	float cross_light = reach * 0.03 / (at.x * at.y + 0.02);
	float heart = pow(max(0.0, 1.0 - length(at)), 4.0);
	ALBEDO = color * cross_light + vec3(1.0) * heart * 0.8;
	ALPHA = 1.0 - fade;
}
