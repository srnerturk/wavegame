shader_type canvas_item;
// Brings a drawn picture to life: depth, breathing light and drifting mist.
// All places are shares of the picture.

uniform vec2 look = vec2(0.0);
uniform vec2 sword_grip = vec2(0.803, 0.33);
uniform vec2 sword_tip = vec2(0.785, -0.02);
uniform vec2 sun = vec2(0.607, 0.185);
uniform float sun_radius = 0.052;
uniform vec3 sword_light : source_color = vec3(1.0, 0.86, 0.58);
uniform vec3 sun_light : source_color = vec3(1.0, 0.62, 0.24);
uniform vec3 mist_color : source_color = vec3(0.30, 0.38, 0.52);

#include "res://game/feedback/noise.gdshaderinc"

const float SHAPE = 16.0 / 9.0;
const float DEPTH = 0.011;
// Hides the edges while the picture moves.
const float CLOSER = 0.97;

// 0 in the sky, 1 where the knight stands. It changes slowly, or outlines would bend.
float nearness(vec2 at) {
	float right = smoothstep(0.42, 0.78, at.x);
	float low = smoothstep(0.35, 1.0, at.y);
	return clamp(right * 0.75 + low * 0.5, 0.0, 1.0);
}

float distance_to_sword(vec2 at) {
	vec2 stretch = vec2(SHAPE, 1.0);
	vec2 line = (sword_tip - sword_grip) * stretch;
	vec2 from = (at - sword_grip) * stretch;
	return length(from - line * clamp(dot(from, line) / dot(line, line), 0.0, 1.0));
}

void fragment() {
	vec2 at = (UV - 0.5) * CLOSER + 0.5;
	at += look * DEPTH * (nearness(at) - 0.35);
	vec3 seen = texture(TEXTURE, at).rgb;

	float breath = 0.5 + 0.5 * sin(TIME * 1.3) * (0.8 + 0.2 * sin(TIME * 3.1));
	float away = distance_to_sword(at);
	float blade = exp(-away * away * 900.0) * 0.35 + exp(-away * 7.0) * 0.22;
	seen += sword_light * blade * mix(0.25, 1.0, breath);

	vec2 from_sun = (at - sun) * vec2(SHAPE, 1.0);
	float rim = length(from_sun) - sun_radius * SHAPE;
	float turn = atan(from_sun.y, from_sun.x);
	float rays = noise(vec2(turn * 5.0 + 20.0, TIME * 0.22)) * 0.6 + noise(vec2(turn * 13.0 + 60.0, TIME * 0.35)) * 0.4;
	seen += sun_light * exp(-max(rim, 0.0) * 11.0) * smoothstep(-0.004, 0.012, rim) * rays * 0.32;

	float drift = noise(at * vec2(4.0, 7.0) + vec2(TIME * 0.05, 0.0)) * 0.6
			+ noise(at * vec2(9.0, 15.0) - vec2(TIME * 0.07, TIME * 0.01)) * 0.4;
	float valley = smoothstep(0.42, 0.85, at.y) * (1.0 - smoothstep(0.52, 0.68, at.x));
	seen = mix(seen, mist_color * 0.55, smoothstep(0.42, 0.8, drift) * valley * 0.38);
	COLOR = vec4(seen, 1.0);
}
