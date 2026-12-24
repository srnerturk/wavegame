// A floor broken into plates with straight edges.

#include "res://game/feedback/noise.gdshaderinc"

vec2 corner(vec2 cell) {
	return vec2(hash(cell), hash(cell + vec2(17.0, 43.0))) * 0.8 + 0.1;
}

// xy: the way to the middle of the plate here. z: how far it is to the nearest edge.
vec3 plate(vec2 at) {
	vec2 cell = floor(at);
	vec2 inner = fract(at);
	vec2 nearest = vec2(0.0);
	float shortest = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 offset = vec2(float(x), float(y));
			vec2 away = offset + corner(cell + offset) - inner;
			if (dot(away, away) < shortest) {
				shortest = dot(away, away);
				nearest = away;
			}
		}
	}
	float edge = 8.0;
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 offset = vec2(float(x), float(y));
			vec2 away = offset + corner(cell + offset) - inner;
			vec2 between = away - nearest;
			if (dot(between, between) > 0.0001) {
				edge = min(edge, dot(0.5 * (nearest + away), normalize(between)));
			}
		}
	}
	return vec3(nearest, edge);
}
