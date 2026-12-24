shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Frost creeps from the knight towards the statue, and there it closes in all around.
// Measured in metres; it runs along the plane's own length.

uniform vec3 deep : source_color = vec3(0.16, 0.46, 0.82);
uniform vec3 pale : source_color = vec3(0.86, 0.96, 1.0);
uniform vec2 size = vec2(8.0, 12.0);
uniform vec2 begin = vec2(0.0, 4.2);
uniform vec2 end = vec2(0.0, -3.0);
uniform float reach = 3.2;
// 0 to 1: first the way there, then the ring around the end.
uniform float progress = 0.0;
uniform float fade = 0.0;

#include "res://game/feedback/plates.gdshaderinc"

const float WAY_SHARE = 0.55;
const float LARGE = 1.6;
const float SMALL = 4.6;

// How deep a place lies inside the frost, in metres.
float depth_at(vec2 at, float gone, float opened) {
	vec2 way = end - begin;
	float along = dot(at - begin, way) / dot(way, way);
	float beside = length(at - begin - way * clamp(along, 0.0, gone));
	float in_way = 1.15 * smoothstep(0.0, 0.12, gone) - beside;
	float in_ring = opened * reach - length(at - end);
	return max(in_way, in_ring * step(0.001, opened) - step(opened, 0.001) * 9.0);
}

void fragment() {
	vec2 at = (UV - 0.5) * size;
	float gone = clamp(progress / WAY_SHARE, 0.0, 1.0);
	float opened = clamp((progress - WAY_SHARE) / (1.0 - WAY_SHARE), 0.0, 1.0);

	// It grows plate by plate, so that its edge is as jagged as ice.
	vec3 large = plate(at * LARGE);
	vec3 small = plate(at * SMALL);
	vec2 middle = at + small.xy / SMALL;
	middle.x += (noise(vec2(middle.y * 0.45, 3.0)) - 0.5) * 1.8;
	float chance = hash(floor(middle * 20.0));
	float grown = depth_at(middle, gone, opened) + (chance - 0.5) * 0.9;
	float cover = smoothstep(0.0, 0.25, grown);
	float fresh = cover * (1.0 - smoothstep(0.1, 0.6, grown)) * (1.0 - smoothstep(0.85, 1.0, progress));

	float seams = (1.0 - smoothstep(0.0, 0.05, large.z)) * 0.8;
	float facets = (1.0 - smoothstep(0.0, 0.09, small.z)) * 0.35 + chance * 0.22;
	// Needles that run from the middle of every large plate to its edges.
	float turn = atan(large.y, large.x);
	float needles = pow(abs(sin(turn * 9.0 + hash(floor(large.xy + at * LARGE)) * 6.0)), 14.0);
	needles *= smoothstep(0.35, 0.05, large.z) * 0.45;
	float glitter = smoothstep(0.86, 0.98, noise(at * 17.0)) * (0.6 + 0.4 * sin(TIME * 4.0 + chance * 20.0));

	float white = clamp(max(seams, facets) + needles + glitter * 0.6 + fresh * 0.6, 0.0, 1.0);
	vec2 rim = smoothstep(vec2(0.0), vec2(0.8), size * 0.5 - abs(at));
	ALBEDO = mix(deep, pale, white);
	ALPHA = cover * (0.22 + white * 0.62) * rim.x * rim.y * (1.0 - fade);
}
