shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, specular_disabled;
// Snow that lies on the stones: deep along the walls, blown thin and torn where one fights.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 snow_color : source_color = vec3(0.60, 0.68, 0.80);
uniform vec2 size = vec2(30.0, 20.0);
uniform float depth = 0.0;
uniform float cover : hint_range(0.0, 1.0) = 0.62;

varying vec2 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float broad = noise(place * 0.32 + 7.3) * 0.62 + noise(place * 0.85) * 0.38;
	float fine = noise(place * 3.1) * 0.6 + noise(place * 7.7) * 0.4;
	vec2 to_edge = (0.5 - abs(UV - 0.5)) * size;
	float heaped = 1.0 - smoothstep(0.0, 1.8, min(to_edge.x, to_edge.y));
	float lies = broad + (fine - 0.5) * 0.34 + heaped * 0.32 + depth;
	float covered = smoothstep(cover - 0.05, cover + 0.12, lies);
	ALBEDO = snow_color * (0.82 + 0.18 * fine);
	ALPHA = covered * (0.55 + 0.35 * smoothstep(cover, cover + 0.3, lies));
}
