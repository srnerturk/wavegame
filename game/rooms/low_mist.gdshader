shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, specular_disabled;
// One sheet of the mist that lies over the floor. Light sinks into it: fires warm it, the sword cools it.
// Several sheets above each other look deep, because each one drifts in its own way.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

// See PartingMist: place, radius, and how open it is.
const int MOST = 8;
uniform vec4 clearings[MOST];
// A room full of light has less of it.
uniform float awake : hint_range(0.0, 1.0) = 1.0;

uniform vec3 mist_color : source_color = vec3(0.62, 0.7, 0.9);
uniform float thickness = 0.3;
uniform float drift = 0.22;
uniform float seed = 0.0;
// It lies thicker along the walls, so the fight stays clear.
uniform float middle = 0.45;

varying vec3 place;
varying float parted;
varying float bend;
varying float heaped;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (relief_size.x > 0.0) {
		VERTEX.y += ground_height(place.xz);
	}
	bend = noise((place.xz + seed) * 0.35 - vec2(TIME, TIME * 0.45) * drift * 0.6) * 1.6;
	parted = 0.0;
	heaped = 0.0;
	for (int i = 0; i < MOST; i++) {
		float out_of = distance(place.xz, clearings[i].xy) / max(clearings[i].z, 0.01);
		parted = max(parted, clearings[i].w * (1.0 - smoothstep(0.45, 1.05, out_of)));
		heaped = max(heaped, clearings[i].w * smoothstep(0.8, 1.1, out_of) * (1.0 - smoothstep(1.1, 1.6, out_of)));
	}
}

void fragment() {
	vec2 at = place.xz + seed;
	vec2 wind = vec2(TIME, TIME * 0.45) * drift;
	float mist = noise(at * 0.42 + wind + bend) * 0.65 + noise(at * 1.2 - wind * 1.3 + bend) * 0.35;
	vec2 out_there = abs(place.xz) / (room_size * 0.5);
	float edge = max(out_there.x, out_there.y);
	ALBEDO = mist_color;
	vec3 up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	NORMAL = up;
	// Seen from the side, a sheet would be a line across every leg.
	float from_above = smoothstep(0.12, 0.45, dot(VIEW, up));
	ROUGHNESS = 1.0;
	ALPHA = smoothstep(0.4, 0.72, mist) * mix(middle, 1.0, smoothstep(0.4, 0.95, edge))
			* (1.0 - smoothstep(0.97, 1.0, edge)) * thickness * from_above
			* mix(1.0, 0.45, awake) * (1.0 - parted) * (1.0 + heaped * 0.7);
}

// Mist has no side that faces the light.
void light() {
	DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * 0.55;
}
