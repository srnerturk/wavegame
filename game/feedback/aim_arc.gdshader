shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// A thin crescent before the knight's feet, with a small point in its middle. It is only a hint:
// warnings are drawn over it.

uniform vec3 light : source_color = vec3(0.86, 0.93, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 0.34;

#include "res://game/feedback/ground.gdshaderinc"

// The same as AimArc.REACH.
const float REACH = 1.5;
const float CLEARANCE = 0.04;
const float RADIUS = 1.02;
const float OPENING = 0.85;

void vertex() {
	VERTEX = lie_on_ground(VERTEX, MODEL_MATRIX, CLEARANCE);
}

void fragment() {
	vec2 at = (UV - 0.5) * 2.0 * REACH;
	float aside = abs(atan(at.y, at.x)) / OPENING;
	float ends = 1.0 - smoothstep(0.15, 1.0, aside);
	// The crescent is thickest ahead and bulges to a soft point there.
	float tip = 0.2 * exp(-aside * 9.0);
	float away = length(at) - RADIUS;
	float width = mix(0.012, 0.042, ends);
	float pixel = fwidth(away);
	float outer = 1.0 - smoothstep(width + tip - pixel, width + tip + pixel, away);
	float inner = smoothstep(-width - pixel, -width + pixel, away);
	float line = outer * inner * ends;
	float glow = exp(-away * away * 40.0) * ends * 0.3;
	ALBEDO = light;
	ALPHA = clamp(line + glow, 0.0, 1.0) * strength;
}
