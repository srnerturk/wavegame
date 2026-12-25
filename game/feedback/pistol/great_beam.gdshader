shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// All the light of the pistol at once: a beam as long as the room that stands for a while. White in
// its heart, threads of gold wound around it, and pulses that run away from the muzzle.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.86, 0.5);
uniform vec3 cold : source_color = vec3(0.3, 0.85, 1.0);
// In metres. The beam covers exactly this much.
uniform vec2 size = vec2(24.0, 2.0);
uniform float muzzle = 0.9;
uniform float seconds = 0.0;
uniform float life = 1.6;
// Its shine on the floor is the same light, but without the heart.
uniform bool is_shine = false;

varying vec2 place;

void vertex() {
	VERTEX = follow_ground(VERTEX, MODEL_MATRIX);
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float along = UV.x * size.x - muzzle;
	float half_wide = size.y * 0.5;
	float opened = smoothstep(0.0, 0.1, seconds);
	float closing = smoothstep(life - 0.32, life, seconds);
	float head = seconds * 150.0;
	float drawn = step(0.0, along) * (1.0 - smoothstep(head - 1.0, head, along));
	// Bell-shaped at the muzzle, then as wide as the rules say. It breathes, and ends as a hair.
	float bell = 1.0 - exp(-max(along, 0.0) * 1.7);
	float pulse = 0.5 + 0.5 * sin(along * 1.5 - seconds * 34.0);
	float wide = max(half_wide * mix(0.12, 1.0, bell) * mix(0.3, 1.0, opened) * (1.0 - closing * 0.96), 0.01);
	float aside = (UV.y - 0.5) * size.y / wide;
	float off = abs(aside);
	float flow = noise(vec2(along * 0.7 - seconds * 22.0, aside * 2.5)) * 0.6 + noise(vec2(along * 1.9 - seconds * 40.0, aside * 6.0)) * 0.4;
	float ragged = 0.9 + 0.1 * flow;
	float body = 1.0 - smoothstep(ragged - 0.12, ragged, off);
	// Rounded like a column, not flat like a ribbon.
	float round_is = sqrt(max(0.0, 1.0 - off * off));
	float heart = 1.0 - smoothstep(0.10 + 0.05 * pulse, 0.30 + 0.10 * flow, off);
	float streaks = pow(1.0 - abs(flow * 2.0 - 1.0), 5.0);
	float rim = smoothstep(0.62, 0.86, off) * body;
	float threads = 0.0;
	for (int i = 0; i < 3; i++) {
		float turn = along * (0.75 + float(i) * 0.28) - seconds * (19.0 + float(i) * 6.0) + float(i) * 2.1 + noise(vec2(along * 0.5 - seconds * 9.0, float(i) * 7.0)) * 2.4;
		float near = abs(aside - sin(turn) * 0.8) / (1.0 + abs(cos(turn)) * 0.7);
		threads += (1.0 - smoothstep(0.02, 0.09, near)) * (0.35 + 0.65 * smoothstep(-0.4, 0.8, cos(turn)));
	}
	vec3 light = color * (0.16 + 0.30 * round_is + streaks * 0.55 * round_is) * body;
	light += mix(color, vec3(1.0), 0.35) * threads * 0.75 * body;
	light += cold * rim * (0.5 + 0.9 * flow);
	light += vec3(1.0, 0.98, 0.92) * heart * (1.1 + 0.3 * pulse);
	// After the first blaze one can see through it who stands there, and what is drawn on the floor.
	light *= mix(1.0, 0.6, smoothstep(0.15, 0.5, seconds));
	vec3 shine = mix(cold, color, 0.35) * exp(-off * off * 5.0) * (0.08 + 0.16 * flow);
	vec2 beyond = abs(place) - room_size * 0.5;
	float in_room = 1.0 - smoothstep(0.0, 0.45, max(beyond.x, beyond.y));
	ALBEDO = is_shine ? shine : light;
	ALPHA = drawn * in_room * (1.0 - smoothstep(0.85, 1.0, closing)) * smoothstep(0.0, 0.1, UV.x * size.x);
}
