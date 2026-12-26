shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Violet-white lightning that runs along UV.x. It jumps to another way many times a second, and
// throws thin branches aside.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

uniform vec3 color : source_color = vec3(0.66, 0.46, 1.0);
uniform vec3 hot : source_color = vec3(0.95, 0.92, 1.0);
// In metres.
uniform vec2 size = vec2(4.0, 1.0);
uniform float seconds = 0.0;
uniform float life = 0.3;
uniform float seed = 0.0;
uniform float thickness = 0.035;
uniform int bolts = 3;
// Leaves from the middle of one end and arrives in the middle of the other.
uniform bool is_bound = false;
// Faces the camera instead of lying over the ground.
uniform bool stands_up = false;
// How far it is turned then, in radians.
uniform float turned = 0.0;
// How long a bolt needs from one end to the other, as a share of its life.
uniform float rush = 0.25;

void vertex() {
	if (stands_up) {
		vec4 right = INV_VIEW_MATRIX[0] * cos(turned) + INV_VIEW_MATRIX[1] * sin(turned);
		vec4 up = INV_VIEW_MATRIX[1] * cos(turned) - INV_VIEW_MATRIX[0] * sin(turned);
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(right, up, INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	} else {
		VERTEX = follow_ground(VERTEX, MODEL_MATRIX);
	}
}

// From -1 to 1, with corners instead of curves.
float jag(float at, float way) {
	float cell = floor(at);
	return mix(hash(vec2(cell, way)), hash(vec2(cell + 1.0, way)), fract(at)) * 2.0 - 1.0;
}

float path(float along, float way) {
	return jag(along * 1.3, way) * 0.55 + jag(along * 3.7, way + 5.0) * 0.3 + jag(along * 9.0, way + 11.0) * 0.15;
}

void fragment() {
	vec2 at = UV * size;
	float age = clamp(seconds / life, 0.0, 1.0);
	float beat = floor(seconds * 16.0) + floor(seed * 91.0);
	float ends = smoothstep(0.0, 0.18, UV.x) * smoothstep(0.0, 0.18, 1.0 - UV.x);
	float bright = 0.0;
	float glow = 0.0;
	for (int i = 0; i < bolts; i++) {
		float index = float(i);
		float way = beat * 3.17 + index * 17.3;
		float middle = is_bound ? 0.5 : (index + 0.5 + (hash(vec2(way, 1.0)) - 0.5) * 0.7) / float(bolts);
		float swing = is_bound ? 0.36 * ends : 0.5 / float(bolts) + 0.16;
		float centre = (middle + path(at.x, way) * swing) * size.y;
		float next = (middle + path(at.x + 0.03, way) * swing) * size.y;
		float slope = (next - centre) / 0.03;
		float far = abs(at.y - centre) / sqrt(1.0 + slope * slope);
		// Some are weaker, and each breaks off somewhere.
		float power = is_bound ? 1.0 / (1.0 + index * 0.9) : 0.45 + 0.55 * hash(vec2(way, 2.0));
		float torn = is_bound ? 1.0 : smoothstep(0.24, 0.40, noise(vec2(at.x * 0.8, way)));
		float thin = thickness * (0.55 + 0.6 * power);
		bright += (1.0 - smoothstep(thin * 0.25, thin, far)) * power * torn;
		glow += exp(-far / (thickness * 3.2)) * power * torn;
		// Branches leave at its corners.
		float corner = floor(at.x * 1.3 + 0.5);
		float leaves = step(0.35, hash(vec2(corner, way + 3.0)));
		float aside = sign(hash(vec2(corner, way + 4.0)) - 0.5);
		float gone = at.x - corner / 1.3;
		float root = (middle + path(corner / 1.3, way) * swing) * size.y;
		float branch = root + aside * gone * 1.5 + path(at.x * 2.0, way + 20.0) * 0.12;
		float reach = smoothstep(0.0, 0.03, gone) * (1.0 - smoothstep(0.12, 0.42, gone));
		float off = abs(at.y - branch) * 0.55;
		bright += (1.0 - smoothstep(0.0, thin * 0.6, off)) * reach * leaves * power * torn * 0.8;
		glow += exp(-off / (thickness * 2.0)) * reach * leaves * power * torn * 0.4;
	}
	float edge = smoothstep(0.0, 0.12, UV.y) * smoothstep(0.0, 0.12, 1.0 - UV.y);
	float front = smoothstep(UV.x - 0.02, UV.x + 0.1, age / rush);
	float flicker = 0.75 + 0.25 * hash(vec2(beat, 8.0));
	float left = 1.0 - smoothstep(0.55, 1.0, age);
	float tips = is_bound ? 1.0 : smoothstep(0.0, 0.06, UV.x) * smoothstep(0.0, 0.06, 1.0 - UV.x);
	if (stands_up) {
		// It touches nothing at its ends, so it must not be cut off there.
		tips = smoothstep(0.0, 0.22, UV.x) * smoothstep(0.0, 0.22, 1.0 - UV.x);
	}
	ALBEDO = color * glow * 0.8 + hot * bright * 1.7;
	ALPHA = edge * front * flicker * left * tips;
}
