shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// The pale colours that stained glass throws on the floor. Far weaker than any warning.

uniform float windows = 3.0;
uniform float strength = 0.13;
uniform vec3 violet : source_color = vec3(0.62, 0.42, 1.0);
uniform vec3 blue : source_color = vec3(0.35, 0.55, 1.0);

void fragment() {
	vec2 at = vec2(fract(UV.x * windows) * 2.0 - 1.0, UV.y);
	// The arch narrows to a point at the far end.
	float half_width = 0.72 * sqrt(clamp((1.0 - at.y) / 0.35, 0.0, 1.0));
	float inside = 1.0 - smoothstep(half_width - 0.12, half_width, abs(at.x));
	float lead = smoothstep(0.02, 0.1, abs(at.x)) * smoothstep(0.02, 0.12, abs(fract(at.y * 7.0) - 0.5));
	vec2 pane = vec2(step(0.0, at.x), floor(at.y * 7.0 + 0.5));
	vec3 color = mix(violet, blue, mod(pane.x + pane.y, 2.0));
	float fading = smoothstep(0.0, 0.12, at.y) * (1.0 - 0.6 * at.y);
	ALBEDO = color * inside * mix(0.35, 1.0, lead) * fading * strength;
}
