shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
// What stained glass throws on the floor: uneven shards of gold and violet between dark lead lines.
// There is no red in it, because red on the floor means danger.

#include "res://game/feedback/noise.gdshaderinc"

uniform float windows = 3.0;
uniform float strength = 0.2;
uniform float awake : hint_range(0.0, 1.0) = 1.0;
uniform vec3 gold : source_color = vec3(1.0, 0.76, 0.42);
uniform vec3 rose : source_color = vec3(0.9, 0.42, 0.72);
uniform vec3 violet : source_color = vec3(0.56, 0.34, 1.0);

// The colour chance of the nearest shard, how far its edge is, and how far along it lies.
vec3 shard(vec2 at) {
	vec2 home = floor(at);
	float nearest = 9.0;
	float second = 9.0;
	float chosen = 0.0;
	float along = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 cell = home + vec2(float(x), float(y));
			vec2 seed = cell + 0.15 + 0.7 * vec2(hash(cell), hash(cell + 17.0));
			float away = distance(seed, at);
			if (away < nearest) {
				second = nearest;
				nearest = away;
				chosen = hash(cell + 5.0);
				along = seed.y;
			} else if (away < second) {
				second = away;
			}
		}
	}
	return vec3(chosen, second - nearest, along);
}

void fragment() {
	vec2 at = vec2(fract(UV.x * windows) * 2.0 - 1.0, UV.y);
	// The arch narrows to a point at the far end.
	float half_width = 0.72 * sqrt(clamp((1.0 - at.y) / 0.35, 0.0, 1.0));
	float inside = 1.0 - smoothstep(half_width - 0.14, half_width, abs(at.x));
	vec3 piece = shard(vec2(UV.x * windows * 2.6, UV.y * 8.0));
	float golden = step(0.5, piece.z / 8.0 + (piece.x - 0.5) * 0.7);
	vec3 color = mix(mix(violet, rose, step(0.72, piece.x)), gold, golden);
	float lead = smoothstep(0.02, 0.16, piece.y);
	float fading = smoothstep(0.0, 0.12, at.y) * (1.0 - 0.55 * at.y);
	ALBEDO = color * inside * mix(0.25, 1.0, lead) * fading * strength * mix(0.3, 1.0, awake);
}
