shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A blade of light with energy streaming through it. It burns away like a flame, from where the
// sweep began to its tip, while the rim shows to the last how far the blow reached.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

// UV.x runs along the sweep, UV.y from the player to the rim.
uniform vec4 core_color : source_color = vec4(0.2, 0.9, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0);
uniform float strength = 1.0;
uniform float sweep : hint_range(0.0, 1.0) = 1.0;
uniform float fade : hint_range(0.0, 1.0) = 0.0;
// In metres, so that the flames are as big on a short blade as on a long one.
uniform vec2 size = vec2(6.0, 3.5);
// A blow all around has neither beginning nor tip.
uniform float has_tip : hint_range(0.0, 1.0) = 1.0;
// A thrust narrows to a point, a sweep to a crescent.
uniform float is_straight : hint_range(0.0, 1.0) = 0.0;

// In metres.
const float TAPER = 1.8;
const float DUST = 0.55;
const float EDGE = 0.94;

varying vec2 place;

void vertex() {
	VERTEX = follow_ground(VERTEX, MODEL_MATRIX);
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 at = UV * size;
	float flow = noise(vec2(at.x * 0.45 - TIME * 5.0, at.y * 4.5)) * 0.6
			+ noise(vec2(at.x * 1.0 - TIME * 9.0, at.y * 11.0)) * 0.4;
	float filaments = pow(1.0 - abs(flow * 2.0 - 1.0), 6.0);
	float tongues = (noise(vec2(at.y * 3.0, TIME * 6.0)) - 0.5) * 0.16;
	float front = mix(sweep + tongues, 1.1, step(0.999, sweep));
	float swept = 1.0 - smoothstep(front - 0.05, front + 0.001, UV.x);

	float to_end = mix(min(UV.x, 1.0 - UV.x), 1.0 - UV.x, is_straight) * size.x;
	float slender = mix(1.0, pow(clamp(to_end / TAPER, 0.004, 1.0), mix(0.75, 0.5, is_straight)), has_tip);
	float across = mix(EDGE + (UV.y - EDGE) / slender, UV.y / slender, is_straight);
	float shaped = step(0.0, across) * (1.0 - smoothstep(0.98, 1.0, across));
	// The very end does not stop, it scatters.
	float grain = noise(at * 22.0 + TIME * 3.0);
	shaped *= mix(1.0, smoothstep(grain * 0.8, grain * 0.8 + 0.2, to_end / DUST), has_tip);
	vec2 beyond = abs(place) - room_size * 0.5;
	shaped *= 1.0 - smoothstep(0.0, 0.45, max(beyond.x, beyond.y));
	across = clamp(across, 0.0, 1.0);

	float inner = pow(across, 2.2) * (0.12 + 0.3 * flow);
	float rim = smoothstep(0.66 + 0.22 * flow, 0.93, across) * (1.0 - smoothstep(0.97, 1.0, across));
	float hot = smoothstep(0.86, 0.92, across) * (1.0 - smoothstep(0.93, 0.98, across));

	float endurance = across * 0.35 + mix(0.35, UV.x * 0.35, has_tip) + flow * 0.3;
	float burnt = fade * 1.15;
	float left = smoothstep(burnt - 0.15, burnt, endurance);
	float burning_edge = left * (1.0 - left) * 4.0 * step(0.01, fade);

	vec3 light = core_color.rgb * (inner + filaments * across * 0.55);
	light += rim_color.rgb * (rim * 1.9 + filaments * rim + burning_edge * 0.5 * across);
	light += vec3(1.0) * hot * 0.6;
	ALBEDO = light * strength;
	ALPHA = clamp(swept * left * shaped * (1.0 - fade * 0.4), 0.0, 1.0);
}
