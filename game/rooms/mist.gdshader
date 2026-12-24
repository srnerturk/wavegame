shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
// Thin mist that drifts over the floor. It gathers along the walls, so the fight stays clear.

uniform vec3 mist_color : source_color = vec3(0.42, 0.5, 0.78);
uniform float thickness = 0.2;
uniform float drift = 0.25;

float grain(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float cloud(vec2 at) {
	vec2 cell = floor(at);
	vec2 part = fract(at);
	part = part * part * (3.0 - 2.0 * part);
	float low = mix(grain(cell), grain(cell + vec2(1.0, 0.0)), part.x);
	float high = mix(grain(cell + vec2(0.0, 1.0)), grain(cell + vec2(1.0, 1.0)), part.x);
	return mix(low, high, part.y);
}

void fragment() {
	vec2 at = UV * vec2(20.0, 14.0);
	vec2 wind = vec2(TIME, TIME * 0.4) * drift;
	float mist = cloud(at * 0.45 + wind) * 0.65 + cloud(at * 1.1 - wind * 1.4) * 0.35;
	vec2 from_middle = abs(UV - 0.5) * 2.0;
	float edge = max(from_middle.x, from_middle.y);
	float place = mix(0.25, 1.0, smoothstep(0.45, 0.95, edge)) * (1.0 - smoothstep(0.96, 1.0, edge));
	ALBEDO = mist_color;
	ALPHA = smoothstep(0.35, 0.85, mist) * place * thickness;
}
