shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;
// The knight as wind: bright at the outline, almost nothing inside.

uniform vec3 color : source_color = vec3(0.62, 0.9, 1.0);
uniform float fade = 0.0;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.8);
	ALBEDO = color * (0.12 + rim * 0.95);
	ALPHA = (1.0 - fade) * (1.0 - fade);
}
