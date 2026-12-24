shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Dark, glossy ice with pale cracks and a rim of frost.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 deep_color : source_color = vec3(0.10, 0.22, 0.36);
uniform vec3 pale_color : source_color = vec3(0.42, 0.62, 0.80);
uniform vec3 frost_color : source_color = vec3(0.80, 0.90, 1.0);

varying vec2 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

// Thin lines where the noise passes its middle.
float crack(vec2 at, float thin) {
	return 1.0 - smoothstep(0.0, thin, abs(noise(at) - 0.5));
}

void fragment() {
	float away = length((UV - 0.5) * 2.0) + (noise(place * 1.3) - 0.5) * 0.09;
	float inside = 1.0 - smoothstep(0.95, 0.99, away);
	float rim = smoothstep(0.78, 0.97, away);
	float clouds = noise(place * 0.55 + 3.1) * 0.65 + noise(place * 1.9) * 0.35;
	float cracks = max(crack(place * 0.75 + 11.0, 0.018), crack(place * 1.7 + 5.0, 0.022) * 0.6);
	vec3 ice = mix(deep_color, pale_color, smoothstep(0.35, 0.8, clouds) * 0.7);
	ice = mix(ice, frost_color, clamp(cracks * 0.7 + rim * (0.35 + 0.4 * noise(place * 6.0)), 0.0, 1.0));
	ALBEDO = ice;
	ROUGHNESS = mix(0.12, 0.7, max(rim, cracks));
	SPECULAR = 0.7;
	ALPHA = inside * mix(0.82, 0.92, rim);
}
