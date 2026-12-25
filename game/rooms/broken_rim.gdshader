shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
// Where the floor breaks off: moonlight catches the torn stone. Pale and ragged, so it is no line.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 light_color : source_color = vec3(0.8, 0.76, 1.0);
uniform float strength = 0.55;

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float along = place.x + place.z;
	float teeth = noise(vec2(along * 3.1, 0.5)) * 0.6 + noise(vec2(along * 9.0, 4.5)) * 0.4;
	float reach = mix(0.25, 1.0, teeth);
	float light = pow(clamp(1.0 - UV.y / reach, 0.0, 1.0), 1.6);
	float ends = smoothstep(0.0, 0.08, UV.x) * (1.0 - smoothstep(0.92, 1.0, UV.x));
	float breath = 0.8 + 0.2 * sin(TIME * 1.3 + along * 0.6);
	ALBEDO = light_color;
	ALPHA = light * ends * breath * strength;
}
