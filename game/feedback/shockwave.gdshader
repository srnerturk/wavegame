shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A wave of light with a sharp front and flames trailing behind it. The front is the true reach.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

uniform vec3 color : source_color = vec3(0.55, 1.0, 0.75);
uniform float fade : hint_range(0.0, 1.0) = 0.0;
uniform float strength : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	VERTEX = follow_ground(VERTEX, MODEL_MATRIX);
}

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float far = length(at);
	vec2 way = at / max(far, 0.001);
	float flames = noise(way * 5.0 + vec2(far * 2.0 - fade * 5.0)) * 0.6 + noise(way * 13.0 - vec2(fade * 7.0)) * 0.4;
	float inside = 1.0 - smoothstep(0.98, 1.0, far);
	float front = smoothstep(0.88, 0.95, far) * inside;
	float trail = smoothstep(0.35 + flames * 0.45, 1.0, far) * inside;
	ALBEDO = color * (trail * (0.4 + flames) + front * 1.2) + vec3(1.0) * front * (1.0 - fade) * 0.5;
	ALPHA = (1.0 - fade * fade) * strength;
}
