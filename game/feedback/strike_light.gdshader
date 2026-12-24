shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Light torn loose by a blow: a fan of rays that flies on the way the blade was going.

#include "res://game/feedback/noise.gdshaderinc"

// UV.x runs from the wound to where the light dies.
uniform vec3 color : source_color = vec3(0.6, 1.0, 1.0);
uniform float fade : hint_range(0.0, 1.0) = 0.0;
uniform float seed = 0.0;

void fragment() {
	float width = mix(0.06, 1.0, UV.x);
	float across = (UV.y * 2.0 - 1.0) / width;
	float rays = noise(vec2(across * 4.0 + seed, seed)) * noise(vec2(across * 11.0 - seed, seed)) * 2.6 + 0.08;
	float fan = 1.0 - smoothstep(0.3, 1.0, abs(across));
	float front = fade * 1.3;
	float flying = smoothstep(front - 0.75, front, UV.x) * (1.0 - smoothstep(front + 0.05, front + 0.25, UV.x));
	ALBEDO = mix(vec3(1.0), color, clamp(UV.x * 2.5, 0.0, 1.0)) * rays * fan * 1.6;
	ALPHA = flying * (1.0 - UV.x) * (1.0 - fade);
}
