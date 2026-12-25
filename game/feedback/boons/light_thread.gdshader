shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, world_vertex_coords;
// A thread of light that is drawn out of a candle and runs into a blade. The mesh is a flat strip;
// here it is laid along a bow through three places, turned towards the camera.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.86, 0.5);
uniform vec3 start = vec3(0.0);
uniform vec3 middle = vec3(1.0, 2.0, 0.0);
uniform vec3 goal = vec3(2.0, 1.0, 0.0);
uniform float width = 0.22;
// Threads that are braided differ in their phase.
uniform float phase = 0.0;
uniform float sway = 0.2;
// How far its head has come, and how far its end has followed. Both from 0 to 1.
uniform float head = 0.0;
uniform float tail = 0.0;

vec3 bow(float share) {
	return mix(mix(start, middle, share), mix(middle, goal, share), share);
}

void vertex() {
	float share = UV.x;
	vec3 along = normalize(mix(middle - start, goal - middle, share));
	vec3 to_eye = normalize(INV_VIEW_MATRIX[2].xyz);
	vec3 side = normalize(cross(along, to_eye));
	vec3 across = cross(along, side);
	float turn = share * 11.0 + phase + TIME * 5.0;
	float loose = sway * sin(share * 3.1416);
	VERTEX = bow(share) + (side * sin(turn) + across * cos(turn)) * loose + side * (UV.y - 0.5) * width;
}

void fragment() {
	float aside = abs(UV.y - 0.5) * 2.0;
	float flow = noise(vec2(UV.x * 16.0 - TIME * 6.0 + phase, UV.y * 3.0));
	float behind = head - UV.x;
	float drawn = smoothstep(0.0, 0.015, behind) * smoothstep(tail - 0.12, tail + 0.12, UV.x);
	// Thickest at its head, like a drop that pulls a thread.
	float drop = exp(-behind * 16.0);
	float thin = mix(0.16, 0.5, drop) * (0.7 + 0.5 * flow);
	float hair = 1.0 - smoothstep(thin * 0.3, thin, aside);
	float glow = pow(max(0.0, 1.0 - aside), 2.5) * (0.35 + 0.5 * drop);
	ALBEDO = color * (hair * 0.9 + glow) + vec3(1.0, 0.97, 0.9) * hair * (0.35 + drop * 1.2);
	ALPHA = drawn;
}
