shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// The sun, whole again: a disc with four seams that close, and rays that turn slowly. It always faces the camera.

uniform vec3 disc_color : source_color = vec3(1.0, 0.95, 0.76);
uniform vec3 ray_color : source_color = vec3(1.0, 0.76, 0.36);
// 0 while the four pieces have only just met, 1 when nothing tells them apart.
uniform float whole : hint_range(0.0, 1.0) = 1.0;
// How far its rays reach, from 0 to 1.
uniform float blaze : hint_range(0.0, 1.0) = 1.0;

#include "res://game/feedback/noise.gdshaderinc"

const float DISC = 0.2;

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * size, INV_VIEW_MATRIX[1] * size, INV_VIEW_MATRIX[2] * size, MODEL_MATRIX[3]
	);
}

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float away = length(at);
	vec2 way = at / max(away, 0.001);
	float slow = TIME * 0.12;
	vec2 turned = vec2(way.x * cos(slow) - way.y * sin(slow), way.x * sin(slow) + way.y * cos(slow));
	float rays = smoothstep(0.35, 0.8, noise(turned * 5.0 + 20.0)) * 0.6 + smoothstep(0.4, 0.8, noise(turned * 11.0 + 5.0)) * 0.4;

	float disc = 1.0 - smoothstep(DISC - 0.008, DISC, away);
	vec2 crooked = abs(at + (vec2(noise(at.yx * 22.0), noise(at.yx * 22.0 + 9.0)) - 0.5) * 0.05);
	float seam = (1.0 - smoothstep(0.004, 0.02, min(crooked.x, crooked.y))) * (1.0 - whole);
	float beyond = max(0.0, away - DISC);
	float corona = exp(-beyond * 9.0) * 0.8 + exp(-beyond * 3.2) * rays * 0.55;
	corona *= blaze * (1.0 - smoothstep(0.55, 1.0, away));

	ALBEDO = mix(ray_color, disc_color, max(disc, exp(-beyond * 14.0) * 0.7));
	ALPHA = clamp(max(disc * (1.0 - seam * 0.8), corona * (1.0 - disc)), 0.0, 1.0);
}
