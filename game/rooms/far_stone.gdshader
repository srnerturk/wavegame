shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
// The cathedral around the room. It is only shapes in the mist: darker than any stone in the fight,
// and lost in the haze towards its feet and with every step away.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 haze : source_color = vec3(0.125, 0.15, 0.225);
uniform float haze_floor = -4.0;
uniform float haze_top = 3.5;
// How bright what stands before the room may be.
uniform float near_shade = 0.38;
// See ReliefMap.
global uniform vec2 room_size;

varying vec3 place;
varying vec3 facing;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	vec2 room = room_size * 0.5 + 0.5;
	float away = max(max(abs(place.x) - room.x, abs(place.z) - room.y), 0.0);
	float moon = 0.35 + 0.65 * max(dot(facing, normalize(vec3(0.3, 0.8, 0.5))), 0.0);
	float lost = 1.0 - smoothstep(haze_floor, haze_top, place.y);
	// Wisps drift between the walls and the roofs.
	lost += (noise(place.xz * 0.3 + vec2(TIME * 0.12, TIME * 0.05)) - 0.35) * 0.55;
	lost = clamp(lost + smoothstep(3.0, 18.0, away) * 0.35, 0.0, 0.94);
	// What stands before the room is nearest to the eye, and must not catch it.
	float before = smoothstep(0.0, 2.0, max(place.x - room.x, place.z - room.y));
	float shade = mix(1.0, near_shade, before);
	ALBEDO = mix(COLOR.rgb * moon * shade * vec3(0.55, 0.62, 0.8), haze * 0.42 * mix(1.0, 0.6, before), lost);
}
