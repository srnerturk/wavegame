shader_type spatial;
render_mode unshaded, cull_back, blend_add, depth_draw_never, shadows_disabled;
// A shell of pale light around a body: bright where one looks along it, with veins that drift upwards.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 light_color : source_color = vec3(0.85, 0.8, 1.0);
uniform float strength : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.4);
	float vein = smoothstep(0.52, 0.75, noise(UV * vec2(9.0, 6.0) + vec2(0.0, TIME * 0.7)));
	ALBEDO = light_color;
	ALPHA = (rim * 0.75 + vein * 0.16) * mix(0.35, 1.0, strength);
}
