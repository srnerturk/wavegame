shader_type spatial;
render_mode unshaded, blend_mix, cull_back, depth_draw_always, shadows_disabled;
// The knight's shadow on its way back to him: dark as ink inside, violet where the light behind it
// comes past, and torn into smoke from the feet.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 color : source_color = vec3(0.62, 0.5, 1.0);
uniform vec3 dark : source_color = vec3(0.09, 0.06, 0.17);
uniform float torn : hint_range(0.0, 1.0) = 0.0;

varying vec3 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float smoke = noise(vec2(at.x * 5.0 + at.z * 3.0, at.y * 4.0 - TIME * 3.0)) * 0.6
			+ noise(vec2(at.z * 11.0 - at.x * 4.0, at.y * 8.0 - TIME * 6.0)) * 0.4;
	float left = smoothstep(torn * 1.2 - 0.12, torn * 1.2, smoke * 0.6 + clamp(at.y / 1.9, 0.0, 1.0) * 0.4);
	float burning = left * (1.0 - left) * 4.0;
	ALBEDO = dark + color * (rim * 1.1 + burning * 0.9);
	ALPHA = left * (0.72 + 0.28 * rim);
}
