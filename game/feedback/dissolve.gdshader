shader_type spatial;
render_mode unshaded, shadows_disabled;
// A body turning into light: it burns away from random grains, brightest at the edge.

uniform float gone : hint_range(0.0, 1.0) = 0.0;
uniform vec3 light_color : source_color = vec3(0.3, 0.9, 1.0);

varying vec3 place;

float grain(vec3 cell) {
	return fract(sin(dot(cell, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
}

void vertex() {
	place = VERTEX;
}

void fragment() {
	float left = grain(floor(place * 16.0)) - gone * 1.1;
	if (left < 0.0) {
		discard;
	}
	float edge = 1.0 - smoothstep(0.0, 0.35, left);
	ALBEDO = mix(COLOR.rgb, light_color, 0.35 + 0.65 * max(edge, gone));
	EMISSION = light_color * (0.4 + 2.2 * edge);
}
