shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Moonlight falling through stained glass, with dust turning in it. Faint, so the fight stays clear.

#include "res://game/feedback/noise.gdshaderinc"

// UV.y runs from the window down to the floor.
uniform float windows = 3.0;
uniform float strength = 0.07;
uniform float awake : hint_range(0.0, 1.0) = 1.0;
uniform vec3 violet : source_color = vec3(0.62, 0.42, 1.0);
uniform vec3 blue : source_color = vec3(0.35, 0.55, 1.0);

void fragment() {
	float across = fract(UV.x * windows) * 2.0 - 1.0;
	float beam = 1.0 - smoothstep(0.35, 0.85, abs(across));
	float haze = 0.6 + 0.4 * noise(vec2(UV.x * 9.0 + TIME * 0.12, UV.y * 4.0 - TIME * 0.08));
	float ends = smoothstep(0.0, 0.1, UV.y) * (1.0 - smoothstep(0.55, 1.0, UV.y));
	vec2 grain = UV * vec2(windows * 9.0, 26.0) + vec2(sin(TIME * 0.3 + UV.y * 5.0) * 0.5, -TIME * 0.35);
	float mote = step(0.93, hash(floor(grain))) * (1.0 - smoothstep(0.05, 0.2, length(fract(grain) - 0.5)));
	ALBEDO = mix(violet, blue, UV.y) * (haze + mote * 5.0) * beam * ends * strength * mix(0.45, 1.0, awake);
}
