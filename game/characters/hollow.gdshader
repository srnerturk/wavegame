shader_type spatial;
render_mode unshaded, depth_draw_always, shadows_disabled;
// An image in candle light: only its outline is left, and one looks right through it.

uniform vec3 color : source_color = vec3(0.45, 0.95, 0.8);

void fragment() {
	float outline = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = color * (0.35 + 0.5 * outline);
	ALPHA = (0.08 + 0.6 * outline) * (0.85 + 0.15 * sin(TIME * 9.0));
}
