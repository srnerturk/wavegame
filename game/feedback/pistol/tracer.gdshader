shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// The way of one bullet of light: a hair of white with threads wound around it. The way burns out
// behind the bullet and hangs in the air as torn wisps for a moment.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

uniform vec4 core_color : source_color = vec4(0.15, 0.9, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(0.6, 1.0, 1.0, 1.0);
// In metres. The bullet covers exactly this much.
uniform vec2 size = vec2(10.0, 0.4);
// From 0 to 1 with the combo.
uniform float richness = 0.0;
// The last shot of a drum, and a critical one.
uniform float weight = 0.0;
// Where the muzzle is, in metres.
uniform float muzzle = 0.8;
uniform float seconds = 0.0;
uniform float life = 0.22;

const float FLIGHT = 0.045;

void vertex() {
	VERTEX = follow_ground(VERTEX, MODEL_MATRIX);
}

void fragment() {
	float along = UV.x * size.x;
	float aside = (UV.y - 0.5) * size.y;
	float half_wide = size.y * 0.5;
	float age = clamp(seconds / life, 0.0, 1.0);
	float bullet = mix(muzzle, size.x, clamp(seconds / FLIGHT, 0.0, 1.0));
	float drawn = smoothstep(muzzle - 0.05, muzzle + 0.2, along) * (1.0 - smoothstep(bullet - 0.04, bullet, along));
	float to_end = size.x - along;
	drawn *= smoothstep(0.0, 0.12, to_end);
	float flow = noise(vec2(along * 2.4 - seconds * 20.0, UV.y * 5.0));
	// It goes out behind the bullet, in shreds.
	float burnt = smoothstep(age * 1.3 - 0.3, age * 1.3, 0.5 * UV.x + 0.5 * noise(vec2(along * 1.7, 4.0)));
	float thin = mix(0.022, 0.05, weight) * (1.0 - 0.6 * age);
	float hair = 1.0 - smoothstep(thin * 0.4, thin, abs(aside));
	float haze = exp(-abs(aside) / (thin * 2.6)) * (0.5 + 0.5 * flow);
	// Two threads that wind around it, wider and brighter as the combo grows.
	float wound = half_wide * mix(0.3, 0.8, max(richness, weight)) * smoothstep(muzzle, muzzle + 1.5, along) * (0.6 + 0.8 * age);
	float turn = along * mix(3.4, 2.4, weight) - seconds * 60.0;
	float slope = 1.0 + abs(cos(turn)) * 0.8;
	float first = 1.0 - smoothstep(0.006, 0.03, abs(aside - sin(turn) * wound) / slope);
	float second = 1.0 - smoothstep(0.006, 0.03, abs(aside + sin(turn) * wound) / slope);
	float threads = first * (0.55 + 0.45 * cos(turn)) + second * (0.55 - 0.45 * cos(turn));
	// A heavy one leaves knots of pressure in the air.
	float knot = abs(fract(along * 0.62 - seconds * 1.5) - 0.5) * 2.0;
	float shell = abs(aside) / max(half_wide * 0.95, 0.01);
	float knots = weight * (1.0 - smoothstep(0.0, 0.10, abs(knot - 0.12 - shell * shell * 0.22))) * (1.0 - smoothstep(0.7, 1.0, shell));
	float bright_end = exp(-max(bullet - along, 0.0) * 1.6) * (1.0 - age);
	float edge = 1.0 - smoothstep(0.85, 1.0, abs(aside) / half_wide);
	vec3 light = core_color.rgb * haze * 1.1 + vec3(1.0) * hair * (0.9 + weight * 0.5);
	light += rim_color.rgb * (threads * (0.25 + 0.85 * richness + 0.4 * weight) + knots * 0.7);
	light += rim_color.rgb * bright_end * haze * 1.5;
	ALBEDO = light;
	ALPHA = drawn * burnt * edge * (1.0 - age * age);
}
