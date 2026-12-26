shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// UV.x is 1 where the blade is now and 0 where its light dies. UV.y runs from the grip to the tip.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec4 edge_color : source_color = vec4(0.75, 0.97, 1.0, 1.0);
uniform vec4 body_color : source_color = vec4(0.15, 0.6, 1.0, 1.0);

void fragment() {
	float fresh = clamp(UV.x, 0.0, 1.0);
	float wisps = noise(vec2(fresh * 3.0 - TIME * 4.0, UV.y * 9.0));
	float edge = smoothstep(0.72, 0.97, UV.y);
	// The older the light, the closer it draws back to the tip.
	float left = smoothstep(1.0 - fresh - 0.25, 1.0 - fresh + 0.25, UV.y);
	ALBEDO = body_color.rgb * (0.35 + 0.65 * wisps) + edge_color.rgb * edge * 1.4;
	ALPHA = left * fresh * fresh * mix(0.35, 1.0, edge);
}
