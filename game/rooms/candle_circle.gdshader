shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// How far the light of a candle tells the truth: a faint golden pool with a living edge. It lies on
// the floor however high the fire is that it belongs to.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.78, 0.4);
// See DarkCandles.LIGHT_RADIUS.
uniform float radius = 4.0;

varying vec2 from_middle;
varying vec2 place;

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world.y = 0.05;
	place = world.xz;
	from_middle = world.xz - MODEL_MATRIX[3].xz;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {
	float away = length(from_middle);
	float shimmer = noise(place * 2.2 + vec2(TIME * 0.35, -TIME * 0.25));
	float edge = 1.0 - smoothstep(0.0, 0.05 + 0.09 * shimmer, abs(away - radius + 0.1));
	float pool = (1.0 - smoothstep(radius * 0.2, radius, away)) * 0.035;
	ALBEDO = color * (pool + edge * (0.04 + 0.08 * shimmer));
}
