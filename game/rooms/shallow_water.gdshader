shader_type spatial;
render_mode blend_mix, depth_draw_never, shadows_disabled;
// Black water, a finger deep. It hides little of the floor, and every light glitters on it.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 deep : source_color = vec3(0.012, 0.05, 0.048);
uniform vec3 shine : source_color = vec3(0.3, 0.72, 0.62);
// 1 while the floor is covered, 0 when all of it has drained away.
uniform float level : hint_range(0.0, 1.0) = 1.0;

varying vec3 place;

float swell(vec2 at, float time) {
	return noise(at * 1.3 + vec2(time * 0.22, time * 0.13)) + 0.5 * noise(at * 3.1 - vec2(time * 0.3, time * 0.17));
}

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 at = place.xz;
	float here = swell(at, TIME);
	vec2 slope = vec2(swell(at + vec2(0.12, 0.0), TIME), swell(at + vec2(0.0, 0.12), TIME)) - here;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-slope.x, 0.55, -slope.y)), 0.0)).xyz);
	// Thin bright lines wander over it, as on the ground of a pool.
	float line = 1.0 - smoothstep(0.0, 0.035, abs(here - 0.75));
	line *= smoothstep(0.45, 0.8, noise(at * 0.35 + vec2(TIME * 0.05, 3.0)));
	// Puddles stay longest where the floor lies lowest.
	float stays = smoothstep(0.0, 0.12, level * 1.15 - noise(at * 0.7 + 11.0));
	ALBEDO = deep;
	EMISSION = shine * line * 0.1;
	ROUGHNESS = 0.2;
	SPECULAR = 0.0;
	ALPHA = (0.4 + 0.3 * line) * stays;
}

void light() {
	DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
	float glitter = pow(max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0), 90.0);
	SPECULAR_LIGHT += glitter * ATTENUATION * LIGHT_COLOR * 0.35;
}
