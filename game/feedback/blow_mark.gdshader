shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// The same embers as danger_mark, on the mesh of a beam: UV.x runs along the sweep or the lance,
// UV.y from the inside, or the middle of a lance, to the edge.

uniform vec3 ember : source_color = vec3(1.0, 0.075, 0.03);
uniform vec3 hot : source_color = vec3(1.0, 0.34, 0.13);
// Along and across, in metres.
instance uniform vec2 size = vec2(2.0);
instance uniform bool is_straight = false;
// A full circle has no ends.
instance uniform bool is_closed = false;
instance uniform float progress = 0.0;

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

// The same as DangerMark.HEIGHT.
const float CLEARANCE = 0.08;

void vertex() {
	VERTEX = lie_on_ground(VERTEX, MODEL_MATRIX, CLEARANCE);
}

void fragment() {
	vec2 at = UV * size;
	float to_ends = is_closed ? 1000.0 : min(at.x, size.x - at.x);
	float to_inner = is_straight ? 1000.0 : at.y;
	float inside = min(size.y - at.y, min(to_ends, to_inner));
	float arrival = is_straight ? UV.x : UV.y;

	float pixel = fwidth(at.x) + fwidth(at.y);
	float outline = 1.0 - smoothstep(0.03 - pixel, 0.03 + pixel, abs(inside - 0.05));
	float halo = exp(-max(0.0, inside) / 0.16);
	float crackle = noise(at * 4.0 + vec2(0.0, TIME * 0.6)) * 0.6 + noise(at * 11.0 - TIME * 0.8) * 0.4;
	float veins = pow(1.0 - abs(crackle * 2.0 - 1.0), 6.0);
	float front = progress * 1.08 + (crackle - 0.5) * 0.1;
	float reached = 1.0 - smoothstep(front - 0.08, front + 0.02, arrival);
	float crest = reached * smoothstep(front - 0.3, front, arrival) * step(progress, 0.995);
	float urgency = smoothstep(0.7, 1.0, progress);

	float glow = reached * (0.18 + 0.2 * arrival * arrival + veins * 0.35) + crest * 0.4 + halo * 0.5;
	ALBEDO = ember * (outline * 1.25 + glow * 0.95)
			+ hot * (outline * (0.45 + urgency) + crest * 0.25 + veins * reached * (0.12 + urgency * 0.4));
	ALPHA = clamp(max(0.3 + 0.25 * halo, outline * 0.9) + glow * 0.4, 0.0, 0.88);
}
