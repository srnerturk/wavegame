shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// The deep around the room: a slow sea of mist instead of a black nothing.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 crest : source_color = vec3(0.135, 0.16, 0.235);
uniform vec3 trough : source_color = vec3(0.02, 0.025, 0.045);
uniform float thickness : hint_range(0.0, 1.0) = 1.0;
uniform float seed = 0.0;
// A sky that grows light behind the room while the fight is won. See RoomAwakening.
uniform vec3 dawn : source_color = vec3(0.0);
uniform float dawn_share : hint_range(0.0, 1.0) = 0.0;
uniform float awake = 1.0;
// See ReliefMap.
global uniform vec2 room_size;

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 at = place.xz * 0.17 + seed;
	vec2 wind = vec2(TIME * 0.025, TIME * 0.014);
	float bend = noise(at * 0.7 - wind) * 1.8;
	float wave = noise(at + wind + bend) * 0.68 + noise(at * 2.6 - wind * 1.7 + bend) * 0.32;
	float away = max(max(abs(place.x) - room_size.x * 0.5 - 0.5, abs(place.z) - room_size.y * 0.5 - 0.5), 0.0);
	float far = 1.0 - smoothstep(12.0, 32.0, away);
	ALBEDO = mix(trough, crest, smoothstep(0.25, 0.85, wave) * far * 0.85);
	float behind = smoothstep(6.0, 30.0, dot(place.xz, vec2(-0.707)) + wave * 4.0);
	ALBEDO = mix(ALBEDO, dawn * (0.7 + 0.5 * wave), behind * dawn_share * clamp(awake, 0.0, 1.0) * far);
	ALPHA = mix(thickness * smoothstep(0.3, 0.8, wave) * far, 1.0, step(0.999, thickness));
}
