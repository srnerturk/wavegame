shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// A seal burnt into the floor: a veil of embers over stone that still shows, one fine line at its
// edge and thin runes. Everything is measured in metres, so runes keep their size on small and large
// marks, and lines are as sharp as the pixels allow.

uniform vec3 ember : source_color = vec3(1.0, 0.075, 0.03);
uniform vec3 hot : source_color = vec3(1.0, 0.34, 0.13);
instance uniform vec2 size = vec2(2.0);
instance uniform int shape = 0; // 0 circle, 1 square, 2 lane
instance uniform float progress = 0.0;

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

// The same as DangerMark.HEIGHT.
const float CLEARANCE = 0.08;

float stroke(vec2 at, vec2 from, vec2 to, float width) {
	vec2 line = to - from;
	float along = clamp(dot(at - from, line) / dot(line, line), 0.0, 1.0);
	float away = length(at - from - line * along);
	float pixel = fwidth(away);
	return 1.0 - smoothstep(width * 0.6 - pixel, width * 0.6 + pixel, away);
}

// One stem and two slanted strokes, picked by chance, read as a rune. The cell is 1 by 1.
float rune(vec2 at, float seed) {
	float side = fract(seed * 13.0) < 0.5 ? -1.0 : 1.0;
	float stem = 0.5 - side * 0.14;
	float high = 0.62 + 0.3 * fract(seed * 29.0);
	float lit = stroke(at, vec2(stem, 0.06), vec2(stem, 0.94), 0.075);
	lit = max(lit, stroke(at, vec2(stem, high), vec2(stem + side * 0.3, high - 0.28), 0.075));
	return max(lit, step(0.35, fract(seed * 53.0)) * stroke(at, vec2(stem, high - 0.36), vec2(stem + side * 0.3, high - 0.62), 0.075));
}

// Ground that something is about to rush along: no frame, only embers dragged over scorched stone
// the way the blow will go. They gather into arrowheads and run faster as it comes closer.
void draw_lane(vec2 at, vec2 half_size, float time, out vec3 light, out float cover) {
	float ahead = at.x + half_size.x;
	float arrival = ahead / (2.0 * half_size.x);
	float aside = abs(at.y) / half_size.y;
	float stream = ahead - time * 1.6 - progress * progress * 3.0;
	float across = at.y / max(half_size.y, 0.3);
	float streaks = noise(vec2(stream * 1.3, across * 15.0)) * 0.6 + noise(vec2(stream * 3.1, across * 31.0)) * 0.4;
	float sparks = noise(vec2(stream * 7.0, at.y * 11.0));
	float reached = 1.0 - smoothstep(progress - 0.04, progress + 0.04, arrival + (streaks - 0.5) * 0.12);
	float ends = smoothstep(0.0, 0.5, ahead) * smoothstep(0.0, 0.5, 2.0 * half_size.x - ahead);
	float body = (1.0 - smoothstep(0.35, 1.0, aside)) * ends;

	// The heads bend back like a wake, with long torn tails.
	float spacing = max(1.0, half_size.y * 2.1);
	float place = fract((stream + pow(aside, 1.5) * half_size.y * 0.9) / spacing);
	float slim = 1.0 - smoothstep(0.55, 0.92, aside);
	float crest = smoothstep(0.86, 0.95, place) * (1.0 - smoothstep(0.95, 0.985, place)) * slim;
	float tail = pow(place, 2.5) * (1.0 - step(0.95, place)) * smoothstep(0.42, 0.75, streaks) * slim;

	// Loose embers along both sides show how wide it is.
	float edge = (1.0 - smoothstep(0.03, 0.12, abs(aside - 0.87))) * smoothstep(0.5, 0.72, sparks);

	float urgency = smoothstep(0.7, 1.0, progress);
	float strength = mix(0.4, 1.0, reached) + urgency * 0.4;
	light = ember * (crest * 1.3 + tail * 1.2 + edge * 1.4 + body * reached * 0.12) * strength;
	light += hot * (crest * 0.7 + tail * tail * 0.8 + edge * 0.5) * strength * mix(0.3, 1.0, reached);
	cover = ends * clamp(body * 0.34 + (crest + tail) * 0.68 * strength + edge * 0.6, 0.0, 0.85);
}

void vertex() {
	VERTEX = lie_on_ground(VERTEX, MODEL_MATRIX, CLEARANCE);
}

void fragment() {
	vec2 at = (UV - 0.5) * size;
	vec2 half_size = size * 0.5;
	if (shape == 2) {
		vec3 lane_light;
		float lane_cover;
		draw_lane(at, half_size, TIME, lane_light, lane_cover);
		ALBEDO = lane_light;
		ALPHA = lane_cover;
	} else {
		float reach = min(half_size.x, half_size.y);
		// How far inside the border, how far along it, and when the embers get here.
		float inside;
		float along;
		float arrival;
		if (shape == 0) {
			inside = reach - length(at);
			along = (atan(at.y, at.x) / TAU + 0.5) * round(TAU * reach / 0.3) * 0.3;
			arrival = length(at) / reach;
		} else {
			vec2 gap = half_size - abs(at);
			inside = min(gap.x, gap.y);
			along = gap.x < gap.y ? at.y : at.x;
			arrival = 1.0 - inside / reach;
		}
		float band = min(0.3, reach * 0.3);
		float has_runes = step(0.2, band);
		float pixel = fwidth(inside);
		float line_width = max(0.012, band * 0.07);
		float outline = 1.0 - smoothstep(line_width - pixel, line_width + pixel, abs(inside - line_width * 2.0));
		float inner_line = (1.0 - smoothstep(0.006 - pixel, 0.006 + pixel, abs(inside - band * 1.25))) * has_runes;
		// The line glows into the ground on its inner side.
		float halo = exp(-max(0.0, inside) / (band * 0.55));
		vec2 cell = vec2(along / 0.3, (inside - band * 0.42) / (band * 0.62));
		float runes = step(0.0, cell.y) * step(cell.y, 1.0) * has_runes
				* rune(vec2(fract(cell.x), cell.y), hash(vec2(floor(cell.x), 3.0)));

		float crackle = noise(at * 4.0 + vec2(0.0, TIME * 0.6)) * 0.6 + noise(at * 11.0 - TIME * 0.8) * 0.4;
		float veins = pow(1.0 - abs(crackle * 2.0 - 1.0), 6.0);
		float front = progress * 1.08 + (crackle - 0.5) * 0.1;
		float reached = 1.0 - smoothstep(front - 0.08, front + 0.02, arrival);
		float crest = reached * smoothstep(front - 0.3, front, arrival) * step(progress, 0.995);
		float urgency = smoothstep(0.7, 1.0, progress);

		float carved = clamp(outline + inner_line * 0.45 + runes * 0.55, 0.0, 1.0);
		float glow = reached * (0.16 + 0.24 * arrival * arrival + veins * 0.35) + crest * 0.4 + halo * 0.55;
		vec3 light = ember * (carved * 1.25 + glow * 0.95);
		light += hot * (outline * (0.45 + urgency) + crest * 0.25 + veins * reached * (0.12 + urgency * 0.4));
		light += hot * runes * reached * 0.6;
		// Scorched stone under the light keeps it red on pale and coloured floors alike.
		float veil = 0.3 * smoothstep(0.0, band, inside) + 0.3 * halo;
		ALBEDO = light;
		ALPHA = smoothstep(0.0, pixel, inside) * clamp(max(veil, carved * 0.9) + glow * 0.4, 0.0, 0.88);
	}
}
