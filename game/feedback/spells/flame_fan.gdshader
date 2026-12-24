shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A fan of light fire that rushes over the floor along +x. Pale gold: orange is for fire that
// hurts the player.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.86, 0.5);
uniform vec3 tip_color : source_color = vec3(1.0, 0.5, 0.62);
uniform float reach = 6.5;
uniform float half_angle = 0.785;
uniform float grown = 0.0;
uniform float fade = 0.0;

void vertex() {
	VERTEX = follow_ground(VERTEX, MODEL_MATRIX);
}

void fragment() {
	vec2 at = (UV - 0.5) * 2.0;
	float r = length(at);
	float angle = atan(at.y, at.x);
	float metres = r * reach;
	float flow = metres * 0.55 - TIME * 5.0;
	// Thin tongues, drawn long the way they fly.
	float sway = noise(vec2(angle * 4.0, flow)) * 0.35;
	float tongues = noise(vec2((angle + sway) * 16.0, flow)) * 0.55 + noise(vec2((angle + sway) * 37.0, flow * 1.6)) * 0.45;
	float side = 1.0 - smoothstep(half_angle - 0.16, half_angle, abs(angle) + (tongues - 0.5) * 0.12);
	float front = grown + (tongues - 0.5) * 0.22;
	float inside = (1.0 - smoothstep(front - 0.05, front, r)) * (1.0 - smoothstep(0.93, 1.0, r));
	inside *= smoothstep(0.03, 0.12, r) * side;
	// Burns out from the foot to the tip.
	float left = 1.0 - smoothstep(r * 0.6, r * 0.6 + 0.4, fade);
	float fire = smoothstep(0.3, 0.8, tongues);
	float crest = exp(-pow((r - grown * 0.9) * 13.0, 2.0)) * (1.0 - fade) * side;
	crest *= 1.0 - smoothstep(0.9, 1.0, r);
	vec3 light = mix(tip_color, color, fire) * (0.05 + fire * fire * 1.1);
	light += vec3(1.0, 0.97, 0.88) * pow(fire, 5.0) * 0.6;
	ALBEDO = (light * inside + mix(color, vec3(1.0), 0.5) * crest * 0.9) * left;
	ALPHA = 1.0;
}
