shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;
// A small sun. When it bursts, only its thin shell is left.

uniform vec3 color : source_color = vec3(1.0, 0.72, 0.28);
uniform float fade : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float boiling = 0.8 + 0.2 * sin(UV.x * 40.0 + TIME * 9.0) * sin(UV.y * 26.0 - TIME * 7.0);
	float core = pow(facing, 1.5) * boiling * (1.0 - smoothstep(0.0, 0.35, fade));
	float shell = pow(1.0 - facing, 3.0) * smoothstep(0.0, 0.2, fade) * 0.7;
	ALBEDO = color * (core * 2.0 + shell) + vec3(1.0, 0.95, 0.8) * pow(facing, 4.0) * core;
	ALPHA = 1.0 - fade;
}
