shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Stone that still glows in its cracks after a mighty blow, and cools down.
// It has no outline, so nobody takes it for a warning.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.86, 0.5);
uniform vec2 size = vec2(8.0); // in metres
uniform bool is_lane = false;
uniform float cooled : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	VERTEX = follow_ground(VERTEX, MODEL_MATRIX);
}

void fragment() {
	vec2 at = (UV - 0.5) * size;
	vec2 share = abs(UV * 2.0 - 1.0);
	float far = is_lane ? max(share.y, smoothstep(0.7, 1.0, share.x)) : length(UV * 2.0 - 1.0);
	// Bent out of the grid that the noise is made on.
	vec2 bent = at + (vec2(noise(at * 1.1), noise(at * 1.1 + 31.0)) - 0.5) * 1.6;
	float ground = noise(bent.yx * 1.0 + bent * 0.6) * 0.65 + noise(bent * 2.6 + 7.0) * 0.35;
	float ragged = 1.0 - smoothstep(0.45, 0.95, far + (ground - 0.5) * 0.5);
	float cracks = pow(1.0 - abs(ground * 2.0 - 1.0), 14.0);
	float heat = pow(1.0 - cooled, 2.0);
	float glow = cracks * ragged * heat;
	ALBEDO = color * glow * 1.6;
	ALPHA = clamp(ragged * 0.35 * (1.0 - cooled) + glow, 0.0, 0.9);
}
