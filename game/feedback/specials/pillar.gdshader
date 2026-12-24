shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;
// Pillars of light. Each instance carries its delay in seconds and its share of the full height.

uniform vec3 color : source_color = vec3(1.0, 0.72, 0.28);
uniform vec3 tip_color : source_color = vec3(1.0, 0.5, 0.62);
uniform float seconds = 0.0;
uniform float half_height = 2.5;

varying float age;
varying float up;

void vertex() {
	age = seconds - INSTANCE_CUSTOM.r;
	up = VERTEX.y / (half_height * 2.0) + 0.5;
	float risen = 1.0 - pow(1.0 - clamp(age / 0.18, 0.0, 1.0), 3.0);
	float thin = 1.0 - smoothstep(0.2, 0.62, age);
	VERTEX.y = (up * half_height * 2.0) * risen * INSTANCE_CUSTOM.g - half_height;
	VERTEX.xz *= mix(0.05, 1.0, thin);
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float body = pow(facing, 1.6);
	float height_fade = pow(1.0 - up, 1.3);
	float streaks = 0.8 + 0.2 * sin(up * 22.0 - seconds * 30.0);
	vec3 light = mix(color, tip_color, up) * body * height_fade * streaks;
	light += vec3(1.0, 0.95, 0.85) * pow(facing, 7.0) * height_fade * 0.5;
	ALBEDO = light * 1.2;
	ALPHA = step(0.0, age) * (1.0 - smoothstep(0.25, 0.64, age));
}
