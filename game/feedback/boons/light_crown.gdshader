shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A crown that is only light. It is drawn on an open cylinder: a braided band, seven points that
// grow out of it, a jewel under each, and gold dust when it goes.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.86, 0.5);
uniform vec3 jewel : source_color = vec3(0.45, 0.85, 1.0);
uniform float grown : hint_range(0.0, 1.0) = 0.0;
uniform float fade : hint_range(0.0, 1.0) = 0.0;

const float POINTS = 7.0;

void fragment() {
	// The side of a cylinder has only the upper half of the picture.
	float high = 1.0 - UV.y * 2.0;
	float turn = UV.x * POINTS;
	float index = floor(turn);
	float aside = abs(fract(turn) - 0.5) * 2.0;
	// Every second point is a little lower, and all are hollow on their sides like lilies.
	float tall = (0.72 + 0.26 * step(0.5, fract(index * 0.5))) * smoothstep(0.15, 0.9, grown);
	float edge = 0.27 + (tall - 0.27) * pow(1.0 - aside, 2.1);
	float line = 1.0 - smoothstep(0.0, 0.055, abs(high - edge) * (0.45 + 0.55 * aside));
	float inside = 1.0 - smoothstep(edge - 0.02, edge, high);
	float braid = 0.0;
	braid = max(braid, 1.0 - smoothstep(0.02, 0.05, abs(high - 0.13 - 0.055 * sin(UV.x * 132.0))));
	braid = max(braid, 1.0 - smoothstep(0.02, 0.05, abs(high - 0.13 + 0.055 * sin(UV.x * 132.0))));
	float hems = 1.0 - smoothstep(0.012, 0.03, min(abs(high - 0.03), abs(high - 0.23)));
	float around = 1.0 - smoothstep(grown * 2.0 - 1.0, grown * 2.0, abs(UV.x - 0.5) * 2.0);
	// A lozenge under every point.
	float stone = aside * 0.30 + abs(high - 0.40) * 1.0;
	float gem = (1.0 - smoothstep(0.05, 0.075, stone)) * smoothstep(0.5, 0.9, grown);
	float pearl = 1.0 - smoothstep(0.02, 0.05, length(vec2(aside * 0.16, high - tall + 0.02)));
	float burnt = smoothstep(fade * 1.3 - 0.2, fade * 1.3, noise(vec2(UV.x * 40.0, high * 7.0 + fade * 3.0)) * 0.6 + (1.0 - high) * 0.4);
	vec3 light = color * (line * 1.3 + braid * 0.9 + hems * 1.1 + inside * (0.10 + 0.25 * high));
	light += vec3(1.0, 0.97, 0.88) * (pearl * 1.6 + line * 0.35) + jewel * gem * 1.8;
	// Its far side shines through.
	float side = FRONT_FACING ? 1.0 : 0.35;
	ALBEDO = light * side;
	ALPHA = around * burnt * (1.0 - fade * 0.5) * step(high, 0.995);
}
