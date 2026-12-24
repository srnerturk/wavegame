shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// The floor breaks open from the knight towards the place where the golem lies, and there all around.
// Measured in metres; the crack runs along the plane's own length.

uniform vec3 ember : source_color = vec3(1.0, 0.2, 0.03);
uniform vec3 hot : source_color = vec3(1.0, 0.72, 0.3);
uniform vec2 size = vec2(8.0, 12.0);
uniform vec2 begin = vec2(0.0, 4.2);
uniform vec2 end = vec2(0.0, -3.0);
uniform float reach = 2.9;
// 0 to 1: first the way there, then the ring around the end.
uniform float progress = 0.0;
uniform float fade = 0.0;

#include "res://game/feedback/plates.gdshaderinc"

const float WAY_SHARE = 0.55;

void fragment() {
	vec2 at = (UV - 0.5) * size;
	vec2 way = end - begin;
	float along = dot(at - begin, way) / dot(way, way);
	float wobble = (noise(vec2(along * 7.0, 3.0)) - 0.5) * 1.6 * smoothstep(1.0, 0.7, along);
	float gone = clamp(progress / WAY_SHARE, 0.0, 1.0);
	float opened = clamp((progress - WAY_SHARE) / (1.0 - WAY_SHARE), 0.0, 1.0);

	vec2 spine = begin + way * clamp(along, 0.0, gone) + vec2(wobble, 0.0);
	float near_way = 1.0 - smoothstep(0.1, 0.75, length(at - spine));
	float rough = (noise(at * 2.3) - 0.5) * 1.1;
	float from_end = length(at - end) + rough;
	float near_end = 1.0 - smoothstep(opened * reach * 0.55, opened * reach + 0.01, from_end);
	float broken = max(near_way * step(0.001, gone), near_end * step(0.001, opened));

	float edge = plate(at * 1.35 + vec2(noise(at * 3.0), noise(at * 3.0 + 9.0)) * 0.35).z;
	float width = 0.015 + 0.075 * broken;
	float crack = (1.0 - smoothstep(width * 0.4, width, edge)) * smoothstep(0.05, 0.4, broken);
	float halo = exp(-edge * 9.0) * broken;
	float pulse = 0.8 + 0.2 * sin(TIME * 5.0 + noise(at * 1.5) * 9.0);
	ALBEDO = (ember * (halo * 0.45 + crack * 0.9) + hot * crack * broken * 0.9) * pulse * (1.0 - fade);
}
