shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A room is won: light runs over the floor like a wave and leaves glitter behind.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

uniform vec4 color : source_color = vec4(1.0, 0.84, 0.5, 1.0);
uniform float strength = 1.0;
// How far the wave has run, in metres.
uniform float front = 0.0;
uniform float fade : hint_range(0.0, 1.0) = 0.0;

varying vec3 place;
varying vec3 origin;

void vertex() {
	VERTEX = lie_on_ground(VERTEX, MODEL_MATRIX, 0.05);
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	origin = MODEL_MATRIX[3].xyz;
}

void fragment() {
	float rag = (noise(place.xz * 0.5) - 0.5) * 1.2;
	float behind = front - distance(place.xz, origin.xz) + rag;
	float crest = smoothstep(0.0, 2.6, behind) * exp(-max(behind - 2.0, 0.0) * 0.8);
	float wake = smoothstep(0.0, 3.0, behind) * exp(-max(behind, 0.0) * 0.22);
	float glitter = pow(noise(place.xz * 7.0 + vec2(TIME * 0.8, -TIME * 0.5)), 7.0) * 4.0;
	vec2 outside = abs(place.xz) - room_size * 0.5;
	float inside = 1.0 - smoothstep(-0.3, 0.0, max(outside.x, outside.y));
	ALBEDO = color.rgb * (crest * 0.3 + wake * (0.05 + glitter * 0.4)) * strength * inside;
	ALPHA = 1.0 - fade;
}
