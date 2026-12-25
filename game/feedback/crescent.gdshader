shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A sickle of light that flies towards UV.x = 1, with streaks torn from its back.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

uniform vec4 core_color : source_color = vec4(0.2, 0.9, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0);
uniform float fade : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	VERTEX = follow_ground(VERTEX, MODEL_MATRIX);
}

void fragment() {
	// The sickle spans the whole width; its middle is ahead of its horns.
	vec2 at = vec2(UV.x * 2.0 - 1.0, UV.y * 2.0 - 1.0);
	float front = 0.86 - 0.85 * at.y * at.y;
	float thick = 0.34 * (1.0 - at.y * at.y) + 0.001;
	float behind = front - at.x;
	float inside = smoothstep(0.0, 0.03, behind) * (1.0 - smoothstep(thick * 0.6, thick, behind));
	float rim = smoothstep(0.0, 0.02, behind) * (1.0 - smoothstep(0.05, 0.12, behind));
	float flow = noise(vec2(at.x * 2.0 + TIME * 9.0, at.y * 9.0));
	float streaks = smoothstep(0.55, 0.85, flow) * step(0.0, behind)
			* (1.0 - smoothstep(0.1, 1.3 * (1.0 - at.y * at.y) + 0.1, behind));
	float slender = 1.0 - smoothstep(0.86, 1.0, abs(at.y));
	float burnt = smoothstep(fade - 0.2, fade, flow + 0.001) * (1.0 - fade);
	ALBEDO = core_color.rgb * (inside * (0.6 + 0.7 * flow) + streaks * 0.6) + rim_color.rgb * rim * 1.8;
	ALPHA = clamp(inside + rim + streaks * 0.6, 0.0, 1.0) * slender * burnt;
}
