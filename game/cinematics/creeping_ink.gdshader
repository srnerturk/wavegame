shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Ink runs from the knight through the shallow water towards the sage, and there it opens into a pool.
// Measured in metres; it runs along the plane's own length.

uniform vec3 ink : source_color = vec3(0.004, 0.016, 0.02);
uniform vec3 sheen : source_color = vec3(0.16, 0.5, 0.44);
uniform vec2 size = vec2(8.0, 12.0);
uniform vec2 begin = vec2(0.0, 4.2);
uniform vec2 end = vec2(0.0, -3.0);
uniform float reach = 3.6;
// 0 to 1: first the way there, then the pool around the end.
uniform float progress = 0.0;
uniform float fade = 0.0;

#include "res://game/feedback/noise.gdshaderinc"

const float WAY_SHARE = 0.55;

float swirl(vec2 at) {
	return noise(at) * 0.6 + noise(at * 2.3 + 7.0) * 0.3 + noise(at * 5.1 + 3.0) * 0.1;
}

void fragment() {
	vec2 at = (UV - 0.5) * size;
	float gone = clamp(progress / WAY_SHARE, 0.0, 1.0);
	float opened = clamp((progress - WAY_SHARE) / (1.0 - WAY_SHARE), 0.0, 1.0);

	// The water carries it along in slow curls.
	vec2 curl = vec2(swirl(at * 0.8 + vec2(0.0, TIME * 0.25)), swirl(at * 0.8 + vec2(9.0, -TIME * 0.2))) - 0.5;
	vec2 middle = at + curl * 2.2;
	vec2 way = end - begin;
	float along = dot(middle - begin, way) / dot(way, way);
	float beside = length(middle - begin - way * clamp(along, 0.0, gone));
	float in_way = 0.75 * smoothstep(0.0, 0.12, gone) - beside;
	float in_pool = opened * reach - length(middle - end) - 0.01;
	float depth = max(in_way, opened > 0.0 ? in_pool : -9.0);

	float cover = smoothstep(-0.12, 0.35, depth);
	float edge = smoothstep(-0.1, 0.05, depth) * (1.0 - smoothstep(0.05, 0.4, depth));
	float threads = smoothstep(0.62, 0.8, swirl(middle * 2.4 + TIME * 0.15)) * 0.35;
	vec2 rim = smoothstep(vec2(0.0), vec2(0.8), size * 0.5 - abs(at));
	ALBEDO = mix(ink, sheen, clamp(edge * 0.7 + threads, 0.0, 1.0));
	ALPHA = cover * 0.92 * rim.x * rim.y * (1.0 - fade);
}
