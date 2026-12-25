shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, depth_draw_always, fog_disabled, skip_vertex_transform;
// Draws a body once more, upside down, as the water at its feet shows it. The camera has no perspective,
// so every corner may slide along the line of sight until it lies on the floor: it looks the same, and
// whatever stands in front still covers it.

global uniform vec2 room_size;

uniform vec3 water : source_color = vec3(0.24, 0.62, 0.55);
// 1 while there is water, 0 when it has drained away.
uniform float level : hint_range(0.0, 1.0) = 1.0;
// An image has none. The five before it belong to toon.gdshader, which draws the same bodies.
instance uniform float reflected : instance_index(5) = 1.0;

// Below the shade under a body and below the water itself.
const float SURFACE = 0.018;
// What lies deeper in the mirror lies a little lower on the floor, so that the right parts are in front.
const float LAYERS = 0.002;
const float HIGHEST = 2.6;

varying float height;
varying vec2 place;

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 to_eye = normalize(INV_VIEW_MATRIX[2].xyz);
	height = world.y;
	float lying = SURFACE - LAYERS * clamp(world.y / to_eye.y, 0.0, 8.0);
	vec3 seen = vec3(world.x, -world.y, world.z) + to_eye * (lying + world.y) / to_eye.y;
	float wave = min(height, 1.5) * 0.045;
	seen.x += sin(seen.z * 7.0 + TIME * 1.7) * wave;
	seen.z += sin(seen.x * 6.0 - TIME * 1.3) * wave;
	place = seen.xz;
	VERTEX = (VIEW_MATRIX * vec4(seen, 1.0)).xyz;
	NORMAL = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
}

void fragment() {
	vec2 beyond = abs(place) - room_size * 0.5;
	if (reflected < 0.5 || height < 0.02 || height > HIGHEST || max(beyond.x, beyond.y) > 0.0) {
		discard;
	}
	ALBEDO = mix(COLOR.rgb * 0.95, water, 0.3);
	ALPHA = level * 0.88 * (1.0 - smoothstep(0.9, HIGHEST, height));
}
