shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// Tongues of the knight's own fire: pale gold with ember dust, never red. They leap up, tear loose
// from the ground and are gone. Each one turns towards the camera, and carries when it is lit,
// how long it burns and what makes it different.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec3 core : source_color = vec3(1.0, 0.98, 0.88);
uniform vec3 body : source_color = vec3(1.0, 0.87, 0.52);
uniform vec3 rim : source_color = vec3(0.86, 0.66, 0.34);
uniform float seconds = 0.0;
uniform float brightness = 1.25;

varying flat vec3 spark;

void vertex() {
	vec3 side = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z)) * length(MODEL_MATRIX[0].xyz);
	vec3 up = MODEL_MATRIX[1].xyz;
	vec3 ahead = normalize(cross(side, up));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(side, 0.0), vec4(up, 0.0), vec4(ahead, 0.0), MODEL_MATRIX[3]);
	spark = INSTANCE_CUSTOM.rgb;
}

void fragment() {
	float age = (seconds - spark.x) / spark.y;
	float seed = spark.z * 37.0;
	float high = 1.0 - UV.y;
	float lit = smoothstep(0.0, 0.16, age) * step(0.0, age) * step(age, 1.0);
	// The foot goes out first, and the tongue rises after its light.
	float foot = smoothstep(0.3, 1.0, age) * 0.75;
	float top = mix(0.35, 1.0, smoothstep(0.0, 0.35, age));
	float up = (high - foot) / max(top - foot, 0.05);
	float sway = (noise(vec2(high * 2.6 - age * 3.2, seed)) - 0.5) * 1.1 * high;
	float aside = UV.x * 2.0 - 1.0 + sway;
	// Two tips, one a little lower.
	float parted = (0.12 + 0.26 * hash(vec2(seed, 1.0))) * smoothstep(0.3, 0.9, up) * sign(hash(vec2(seed, 2.0)) - 0.5);
	float lower = abs(aside - parted) / 0.7;
	float fork = min(abs(aside + parted), lower + (0.05 + 0.3 * hash(vec2(seed, 3.0))) * up);
	float wide = 0.44 * smoothstep(-0.3, 0.24, up) * pow(clamp(1.0 - up, 0.0, 1.0), 0.8);
	float lick = noise(vec2(aside * 3.6 + seed, high * 4.2 - age * 5.5));
	float heat = 1.0 - fork / max(wide, 0.001) + (lick - 0.5) * 1.5 * smoothstep(0.1, 0.7, up);
	heat -= smoothstep(0.55, 1.0, age) * 1.1;
	float inside = step(0.0, up) * step(up, 1.0);
	float flame = smoothstep(0.0, 0.22, heat) * inside * smoothstep(0.0, 0.2, up + (lick - 0.5) * 0.12 - fork * fork * 0.5);
	// Ember dust that outlives the tongue.
	vec2 drift = vec2(UV.x * 7.0 + noise(vec2(high * 3.0, seed)) * 1.5, high * 9.0 - age * 6.0 + seed);
	vec2 cell = floor(drift);
	vec2 mote = fract(drift) - 0.5 - (vec2(hash(cell), hash(cell + 9.0)) - 0.5) * 0.6;
	float grain = 0.05 + 0.17 * pow(hash(cell + 5.1), 2.0);
	float dust = step(0.84, hash(cell + 3.7)) * (1.0 - smoothstep(grain * 0.2, grain, length(mote)));
	dust *= smoothstep(0.1, 0.4, age) * (1.0 - smoothstep(0.7, 1.0, age)) * (1.0 - smoothstep(0.55, 0.95, abs(UV.x * 2.0 - 1.0)));
	dust *= (1.0 - smoothstep(0.75, 1.0, high)) * smoothstep(0.02, 0.2, high);
	vec3 color = mix(rim, body, smoothstep(0.05, 0.4, heat));
	color = mix(color, core, smoothstep(0.4, 0.85, heat) * (1.0 - 0.6 * up));
	ALBEDO = mix(body, color, flame) * brightness;
	ALPHA = max(flame * (0.6 + 0.4 * smoothstep(0.1, 0.5, heat)), dust) * lit;
}
