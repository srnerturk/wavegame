shader_type canvas_item;
render_mode blend_premul_alpha;
// Something is won for good: light gathers from all sides, strikes the medal, and gold tracery opens around it
// like the window of a cathedral. Then it falls apart into gold dust.

#include "res://game/feedback/noise.gdshaderinc"

uniform float seconds = 0.0;
// When the light strikes, and when nothing is left.
uniform float strike = 0.3;
uniform float over = 1.4;
// The rim of the medal, as a share of half this picture.
uniform float rim = 0.33;
uniform int leaves = 8;
uniform int sparks = 26;
// Four things fly in on thick tails of light. PistolForging.way() is the same path.
uniform bool carries_parts = false;
uniform float seed = 3.0;
uniform float flash = 1.0;

// Worked gold, its light and its shade. Linear, so that light adds up as it does in the world.
const vec3 GOLD = vec3(1.0, 0.657, 0.171);
const vec3 PALE = vec3(1.0, 0.933, 0.71);
const vec3 DEEP = vec3(0.342, 0.147, 0.022);
const float REACH = 0.94;
const int STREAMS = 12;
const int PARTS = 4;
const int TAIL = 5;

float chance(float index, float way) {
	return hash(vec2(index, way));
}

// x: how far away the line between two points is. y: how far along it.
vec2 from_line(vec2 at, vec2 from, vec2 to) {
	vec2 line = to - from;
	float along = clamp(dot(at - from, line) / max(dot(line, line), 0.000001), 0.0, 1.0);
	return vec2(length(at - from - line * along), along);
}

// One of the lights that come flying, as it is at this share of its way.
vec2 stream_place(float index, float share) {
	float pulled = share * share * (3.0 - 2.0 * share) * share;
	float far = mix(0.95 - 0.25 * chance(index, seed + 1.0), rim * 0.75, pulled);
	float turn = TAU * (index + chance(index, seed + 2.0) * 0.7) / float(STREAMS) + 1.5 * (1.0 - pulled);
	return vec2(cos(turn), sin(turn)) * far;
}

vec2 part_place(float index, float share) {
	float pulled = share * share * share;
	float turn = TAU * (index + 0.5) / float(PARTS) + 1.1 * pulled;
	return vec2(cos(turn), sin(turn)) * mix(0.78, 0.0, pulled);
}

vec3 tail_light(vec2 at, vec2 head, vec2 end, float left, float thick, bool is_first) {
	float away = from_line(at, head, end).x;
	vec3 light = GOLD * left * left * exp(-away / (0.006 * thick * left + 0.002));
	return is_first ? light + PALE * exp(-away / (0.006 * thick)) : light;
}

// The outline of a pointed leaf that lies along x. y: what it encloses.
vec2 leaf(vec2 at, float from, float to, float wide, float line) {
	float along = (at.x - from) / max(to - from, 0.001);
	float inside = step(0.0, along) * step(along, 1.0);
	float grown = clamp(along, 0.0, 1.0);
	float half_width = wide * sqrt(min(grown * 2.4, 1.0)) * pow(1.0 - grown, 0.75);
	float away = abs(abs(at.y) - half_width);
	return vec2(1.0 - smoothstep(line * 0.35, line, away), step(abs(at.y), half_width)) * inside;
}

void fragment() {
	vec2 at = UV * 2.0 - 1.0;
	float far = length(at);
	float angle = atan(at.y, at.x);
	float since = seconds - strike;
	vec3 light = vec3(0.0);
	float cover = 0.0;

	if (since < 0.12) {
		for (int i = 0; i < STREAMS; i++) {
			float index = float(i);
			float begin = chance(index, seed) * strike * 0.45;
			float age = (seconds - begin) / (strike - begin);
			if (age <= 0.0 || age > 1.0) {
				continue;
			}
			for (int j = 0; j < TAIL; j++) {
				vec2 head = stream_place(index, max(age - 0.05 * float(j), 0.0));
				vec2 end = stream_place(index, max(age - 0.05 * float(j + 1), 0.0));
				light += tail_light(at, head, end, 1.0 - float(j) / float(TAIL), 1.0, j == 0) * smoothstep(0.0, 0.2, age);
			}
		}
	}
	if (carries_parts && since < 0.0) {
		float age = seconds / strike;
		for (int i = 0; i < PARTS; i++) {
			for (int j = 0; j < TAIL; j++) {
				vec2 head = part_place(float(i), max(age - 0.045 * float(j), 0.0));
				vec2 end = part_place(float(i), max(age - 0.045 * float(j + 1), 0.0));
				light += tail_light(at, head, end, 1.0 - float(j) / float(TAIL), 3.5, false) * smoothstep(0.3, 0.7, age);
			}
		}
	}

	if (since > 0.0) {
		float life = clamp(since / (over - strike), 0.0, 1.0);
		float ending = 1.0 - smoothstep(0.75, 1.0, life);
		float grown = 1.0 - pow(1.0 - clamp(since / 0.38, 0.0, 1.0), 3.0);
		float old = clamp((life - 0.4) / 0.6, 0.0, 1.0);
		float beyond = (far - rim) / (1.0 - rim);

		vec2 way = at / max(far, 0.001);
		float turning = since * 0.35;
		float rays = noise(way * 5.0 + vec2(turning + seed, 0.0)) * 0.45 + noise(way * 14.0 + vec2(-turning, seed)) * 0.55;
		rays = smoothstep(0.42, 0.85, rays) * exp(-max(beyond, 0.0) * 2.6) * smoothstep(rim * 0.8, rim * 1.1, far);
		rays *= 1.0 - smoothstep(0.45, 1.0, beyond + noise(way * 9.0 + vec2(0.0, seed)) * 0.25);
		light += GOLD * rays * 1.3 * exp(-since * 3.4) * ending;

		// Long and short leaves take turns, and small ones stand between them.
		float cell = angle / TAU * float(leaves);
		float index = floor(cell + 0.5);
		float aside = (cell - index) * TAU / float(leaves);
		vec2 on_leaf = far * vec2(cos(aside), sin(aside));
		float share = mod(index, 2.0) < 0.5 ? 1.0 : 0.72;
		float tip = rim + (REACH - rim) * share * grown;
		float wide = rim * TAU / float(leaves) * 0.44;
		vec2 outer = leaf(on_leaf, rim * 0.92, tip, wide, 0.0105);
		vec2 inner = leaf(on_leaf, rim * 1.08, mix(rim, tip, 0.72), wide * 0.56, 0.0075);
		float vein = (1.0 - smoothstep(0.002, 0.007, abs(on_leaf.y)))
				* step(rim * 1.05, on_leaf.x) * step(on_leaf.x, mix(rim, tip, 0.93));
		float between = (fract(cell) - 0.5) * TAU / float(leaves);
		vec2 small = leaf(far * vec2(cos(between), sin(between)), rim * 0.95, rim + (REACH - rim) * 0.36 * grown, wide * 0.42, 0.0085);
		float pearl = 1.0 - smoothstep(0.009, 0.016, length(on_leaf - vec2(tip + 0.012, 0.0)));
		float metal = clamp(outer.x + inner.x * 0.8 + vein * 0.6 + small.x * (1.0 - outer.y) * 0.9 + pearl, 0.0, 1.0);

		float grain = noise(at * 13.0 + vec2(seed, 0.0)) * 0.6 + noise(at * 31.0 + vec2(0.0, seed)) * 0.4;
		float gone = old * 1.12 + smoothstep(0.0, 0.3, old) * (0.12 - 0.3 * clamp(beyond, 0.0, 1.0)) * (1.0 - old);
		float left = old > 0.0 ? smoothstep(gone - 0.12, gone, grain) : 1.0;
		float burning = old > 0.0 ? left * (1.0 - left) * 4.0 : 0.0;

		// Hot from the forge at first. Later a glint runs over it.
		float hot = exp(-since * 5.0);
		float shine = 0.55 + 0.45 * sin(angle * 2.0 + far * 9.0 - since * 7.0);
		float glint_at = dot(at, vec2(0.8, 0.6)) - mix(-1.2, 1.4, clamp(since / 0.75, 0.0, 1.0));
		float glint = exp(-glint_at * glint_at * 60.0);
		vec3 worked = mix(DEEP, GOLD, shine) * (1.0 + 0.5 * hot) + PALE * (glint * 1.2 + hot * 0.9 + burning * 1.2);
		cover = metal * left * ending;
		light = mix(light, worked, cover);
		light += GOLD * (outer.y * 0.10 + inner.y * 0.12) * left * exp(-since * 2.5) * exp(-(far - rim) * 3.0) * ending;

		float heart = exp(-far * far / (rim * rim) * 1.2);
		float cross_light = max(0.0, 1.0 - far / 0.9) * 0.0022 / (abs(at.x) * abs(at.y) + 0.0016);
		light += PALE * heart * 1.4 * exp(-since * 8.0) * flash;
		light += GOLD * min(cross_light, 1.6) * exp(-since * 6.0) * flash;

		for (int i = 0; i < sparks; i++) {
			float which = float(i);
			float age = since / (0.55 + 0.5 * chance(which, seed + 7.0));
			if (age >= 1.0) {
				continue;
			}
			float turn = TAU * (which + chance(which, seed + 5.0)) / float(sparks);
			float speed = 0.32 + 0.62 * chance(which, seed + 6.0);
			float before = max(since - 0.035, 0.0);
			vec2 out_way = vec2(cos(turn), sin(turn));
			vec2 head = out_way * (rim * 0.95 + speed * (1.0 - exp(-3.4 * since)) * 0.75) + vec2(0.0, 0.22 * since * since);
			vec2 end = out_way * (rim * 0.95 + speed * (1.0 - exp(-3.4 * before)) * 0.75) + vec2(0.0, 0.22 * before * before);
			vec2 away = from_line(at, head, end);
			float size = (1.0 - age * 0.7) * (0.8 + 0.9 * chance(which, seed + 8.0));
			float twinkle = 0.7 + 0.3 * sin(seconds * 30.0 + which * 2.4);
			light += (PALE * exp(-away.x / (0.0032 * size + 0.0015)) + GOLD * 0.6 * exp(-away.x / (0.015 * size + 0.002)))
					* (1.0 - age) * twinkle * (1.0 - 0.6 * away.y);
		}
	}
	// Whatever this light is, it never ends at the straight edge of its picture.
	float inside = 1.0 - smoothstep(0.97, 1.0, far);
	COLOR = vec4(pow(clamp(light, 0.0, 4.0), vec3(1.0 / 2.2)) * inside, cover * inside);
}
