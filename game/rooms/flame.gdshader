shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Tongues of a fire that only gives light: golden, never red. It always turns towards the camera.

uniform vec3 core : source_color = vec3(1.0, 0.95, 0.76);
uniform vec3 body : source_color = vec3(1.0, 0.8, 0.36);
uniform vec3 rim : source_color = vec3(0.95, 0.66, 0.2);
uniform float brightness = 1.7;

#include "res://game/feedback/noise.gdshaderinc"

varying flat float seed;

void vertex() {
	vec3 side = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	vec3 ahead = cross(side, vec3(0.0, 1.0, 0.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(side, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(ahead, 0.0), MODEL_MATRIX[3]);
	seed = MODEL_MATRIX[3].x * 3.7 + MODEL_MATRIX[3].z;
}

void fragment() {
	float high = 1.0 - UV.y;
	float sway = (noise(vec2(high * 2.2 - TIME * 2.1, seed)) - 0.5) * 0.7 * high;
	float aside = UV.x * 2.0 - 1.0 + sway;
	float tongues = noise(vec2(aside * 3.4 + seed, high * 2.6 - TIME * 2.9));
	float wide = 0.72 * smoothstep(-0.12, 0.16, high) * pow(1.0 - high, 0.75);
	float heat = 1.0 - abs(aside) / max(wide, 0.001) + (tongues - 0.5) * 1.3 * smoothstep(0.05, 0.6, high);
	vec3 color = mix(rim, body, smoothstep(0.1, 0.5, heat));
	ALBEDO = mix(color, core, smoothstep(0.5, 0.95, heat) * (1.0 - 0.5 * high)) * brightness;
	ALPHA = smoothstep(0.0, 0.3, heat) * smoothstep(0.0, 0.08, high) * (1.0 - smoothstep(0.85, 1.0, high));
}
