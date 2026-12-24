shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Frost that runs over the floor, and stays for a moment as fern-like veins.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

uniform vec3 color : source_color = vec3(0.3, 0.72, 1.0);
uniform float reach = 5.0;
uniform float grown = 0.0;
uniform float fade = 0.0;

void vertex() {
	VERTEX = follow_ground(VERTEX, MODEL_MATRIX);
}

void fragment() {
	vec2 at = (UV - 0.5) * 2.0;
	float r = length(at);
	float angle = atan(at.y, at.x);
	float grain = noise(at * reach * 2.3);
	float front = grown + (grain - 0.5) * 0.12;
	float inside = (1.0 - smoothstep(front - 0.03, front, r)) * (1.0 - smoothstep(0.92, 1.0, r));
	// Veins that branch outwards.
	float bend = noise(at * reach * 1.1) * 1.6;
	float ferns = pow(1.0 - abs(noise(vec2(angle * 7.0 + bend, r * reach * 1.2)) * 2.0 - 1.0), 7.0);
	float dust = smoothstep(0.72, 0.95, noise(at * reach * 9.0));
	float wave = exp(-pow((r - grown * 0.9) * 16.0, 2.0)) * (1.0 - grown * grown * 0.7);
	wave *= 1.0 - smoothstep(0.9, 1.0, r);
	vec3 light = color * (0.10 + ferns * 0.55 + dust * 0.5) * inside;
	light += mix(color, vec3(1.0), 0.55) * wave * 1.3;
	ALBEDO = light;
	ALPHA = 1.0 - fade;
}
