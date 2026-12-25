shader_type canvas_item;
render_mode blend_add;
// A stroke of light that runs from left to right over something the player has just achieved.

uniform float progress = 0.0;
uniform vec3 core : source_color = vec3(1.0, 0.94, 0.78);
uniform vec3 trail : source_color = vec3(1.0, 0.62, 0.2);

float spark(vec2 cell) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	float ahead = UV.x - (0.5 - UV.y) * 0.12 - mix(-0.1, 1.45, progress);
	float edge = exp(-ahead * ahead * 1800.0);
	float behind = ahead < 0.0 ? exp(ahead * 7.0) : 0.0;
	// Embers stay hanging where the light has been.
	vec2 grid = vec2(90.0, 18.0);
	vec2 cell = floor(UV * grid);
	float is_ember = step(0.93, spark(cell));
	float ember = is_ember * behind * smoothstep(0.5, 0.0, length(fract(UV * grid) - 0.5));
	float rim = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.88, UV.y)
			* smoothstep(0.0, 0.04, UV.x) * smoothstep(1.0, 0.96, UV.x);
	COLOR = vec4(core * (edge * 0.75 + ember) + trail * behind * 0.38, rim);
}
