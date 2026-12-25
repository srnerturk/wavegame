shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// What an element leaves on the ground it has touched: embers in the cracks, or a skin of frost.
// The pattern belongs to the place in the world, so that the steps of a dash make one path.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

uniform vec3 color : source_color = vec3(0.3, 0.72, 1.0);
uniform vec3 pale : source_color = vec3(0.86, 0.97, 1.0);
uniform bool is_frost = true;
// In metres, along and across.
uniform vec2 size = vec2(4.0, 1.0);
// How far it fades out at both ends, and at the sides.
uniform vec2 softness = vec2(0.3, 0.35);
uniform float grown = 1.0;
uniform float fade = 0.0;

varying vec2 place;

void vertex() {
	VERTEX = follow_ground(VERTEX, MODEL_MATRIX);
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

vec2 heart_of(vec2 cell) {
	return vec2(hash(cell), hash(cell + 57.0)) * 0.8 + 0.1;
}

// x: how near the border between two plates is. y: which plate it is.
vec2 plates(vec2 at) {
	vec2 cell = floor(at);
	vec2 inside = fract(at);
	float nearest = 8.0;
	float second = 8.0;
	float which = 0.0;
	for (int i = 0; i < 9; i++) {
		vec2 step_to = vec2(mod(float(i), 3.0) - 1.0, floor(float(i) / 3.0) - 1.0);
		float far = length(step_to + heart_of(cell + step_to) - inside);
		float closer = step(far, nearest);
		second = mix(min(second, far), nearest, closer);
		which = mix(which, hash(cell + step_to + 13.0), closer);
		nearest = min(nearest, far);
	}
	return vec2(second - nearest, which);
}

void fragment() {
	vec2 to_end = min(UV, 1.0 - UV) * size;
	float grain = noise(place * 5.0);
	float ends = clamp(to_end.x / softness.x, 0.0, 1.0);
	float sides = smoothstep(0.0, softness.y, to_end.y - grain * softness.y * 0.8);
	float inside = ends * sides;
	vec3 light = vec3(0.0);
	if (is_frost) {
		// Every plate grows its needles in one of three directions.
		vec2 plate = plates(place * 2.3 + (vec2(noise(place * 3.0), noise(place * 3.0 + 40.0)) - 0.5) * 0.5);
		float turn = floor(plate.y * 3.0) * 1.0472 + 0.3;
		vec2 along = vec2(cos(turn), sin(turn));
		float needles = noise(vec2(dot(place, along) * 2.0, dot(place, vec2(-along.y, along.x)) * 26.0));
		float seams = 1.0 - smoothstep(0.0, 0.07, plate.x);
		vec2 crumb = floor(place * 11.0);
		float glitter = step(0.9, hash(crumb)) * (1.0 - smoothstep(0.05, 0.28, length(place * 11.0 - crumb - 0.5)));
		glitter *= 0.5 + 0.5 * sin(TIME * 9.0 + hash(crumb + 2.0) * 40.0);
		float comes = smoothstep(plate.y * 0.55, plate.y * 0.55 + 0.35, grown);
		float goes = 1.0 - smoothstep(plate.y * 0.5, plate.y * 0.5 + 0.5, fade);
		light = color * (0.10 + 0.35 * smoothstep(0.45, 0.9, needles) + 0.22 * plate.y);
		light += mix(color, pale, 0.5) * seams * 0.5 + pale * glitter * 1.2;
		light *= comes * goes;
	} else {
		vec2 bent = place + (vec2(noise(place * 1.7), noise(place * 1.7 + 31.0)) - 0.5) * 0.9;
		float cracks = 1.0 - smoothstep(0.0, 0.05 + 0.05 * grain, plates(bent * 2.6).x);
		float glowing = smoothstep(fade * 1.2 - 0.2, fade * 1.2, noise(place * 2.4 + 9.0));
		float smoulder = smoothstep(0.5, 0.9, noise(place * 3.0 - vec2(0.0, TIME * 1.5)));
		light = color * (cracks * (0.55 + 0.6 * smoulder) + 0.10 * (1.0 - fade));
		light += pale * cracks * smoulder * 0.45;
		light *= glowing * grown;
	}
	ALBEDO = light;
	ALPHA = inside * (1.0 - fade * fade);
}
