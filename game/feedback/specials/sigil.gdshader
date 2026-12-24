shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A sun drawn in lines of light. It is drawn from the middle outwards and turns slowly.

uniform vec3 color : source_color = vec3(1.0, 0.72, 0.28);
uniform float grown : hint_range(0.0, 1.0) = 1.0;
uniform float fade : hint_range(0.0, 1.0) = 0.0;

float line_at(float distance_to_line, float width) {
	return 1.0 - smoothstep(width * 0.4, width, abs(distance_to_line));
}

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float far = length(at);
	float turn = atan(at.y, at.x) + TIME * 0.4;
	float rings = line_at(far - 0.96, 0.02) + line_at(far - 0.9, 0.01) + line_at(far - 0.34, 0.014);
	// Twelve rays between the inner and the outer ring.
	float ray = abs(fract(turn / TAU * 12.0) - 0.5) * 2.0;
	float along = clamp((far - 0.36) / 0.5, 0.0, 1.0);
	float inside = step(0.36, far) * step(far, 0.86);
	float rays = line_at(ray - (1.0 - along) * 0.7, 0.07) * inside;
	float haze = smoothstep(1.0, 0.2, far) * 0.07;
	float drawn = 1.0 - smoothstep(grown - 0.05, grown + 0.001, far * 0.95);
	ALBEDO = color * (rings + rays * 0.7 + haze) * 1.3;
	ALPHA = clamp(drawn, 0.0, 1.0) * (1.0 - fade);
}
