shader_type spatial;
render_mode unshaded, shadows_disabled;
// Glass with moonlight behind it. It burns brighter as the room awakes, and light wanders over it.

#include "res://game/feedback/noise.gdshaderinc"

uniform float awake : hint_range(0.0, 1.0) = 1.0;
uniform float strength = 1.0;

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float wander = noise(vec2(place.x + place.z, place.y) * 1.3 + vec2(TIME * 0.15, -TIME * 0.1));
	float uneven = 0.8 + 0.4 * noise(vec2(place.x + place.z, place.y) * 14.0);
	ALBEDO = COLOR.rgb * uneven * (0.75 + 0.5 * wander) * mix(0.4, 1.15, awake) * strength;
}
