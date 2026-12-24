shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
// A seal burnt into the floor: a carved border with runes, embers creeping up to it from inside.
// Everything is measured in metres, so lines and runes keep their size on small and large marks.

uniform vec3 ember : source_color = vec3(1.0, 0.09, 0.02);
uniform vec3 hot : source_color = vec3(1.0, 0.42, 0.12);
instance uniform vec2 size = vec2(2.0);
instance uniform int shape = 0; // 0 circle, 1 square, 2 lane
instance uniform float progress = 0.0;

float hash(vec2 at) {
	return fract(sin(dot(at, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 at) {
	vec2 cell = floor(at);
	vec2 f = fract(at);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x), f.y
	);
}

float stroke(vec2 at, vec2 from, vec2 to, float width) {
	vec2 line = to - from;
	float along = clamp(dot(at - from, line) / dot(line, line), 0.0, 1.0);
	return 1.0 - smoothstep(width * 0.5, width, length(at - from - line * along));
}

// One stem and two slanted strokes, picked by chance, read as a rune. The cell is 1 by 1.
float rune(vec2 at, float seed) {
	float side = fract(seed * 13.0) < 0.5 ? -1.0 : 1.0;
	float stem = 0.5 - side * 0.14;
	float high = 0.62 + 0.3 * fract(seed * 29.0);
	float lit = stroke(at, vec2(stem, 0.06), vec2(stem, 0.94), 0.11);
	lit = max(lit, stroke(at, vec2(stem, high), vec2(stem + side * 0.3, high - 0.28), 0.11));
	return max(lit, step(0.35, fract(seed * 53.0)) * stroke(at, vec2(stem, high - 0.36), vec2(stem + side * 0.3, high - 0.62), 0.11));
}

void fragment() {
	vec2 at = (UV - 0.5) * size;
	vec2 half_size = size * 0.5;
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
		arrival = shape == 1 ? 1.0 - inside / reach : UV.x;
	}
	float band = min(0.3, reach * 0.3);
	float has_runes = step(0.2, band) * step(float(shape), 1.5);
	float line_width = max(0.02, band * 0.14);
	float outline = 1.0 - smoothstep(line_width, line_width * 1.8, abs(inside - line_width * 1.8));
	float inner_line = (1.0 - smoothstep(0.012, 0.03, abs(inside - band * 1.25))) * has_runes;
	vec2 cell = vec2(along / 0.3, (inside - band * 0.38) / (band * 0.68));
	float runes = step(0.0, cell.y) * step(cell.y, 1.0) * has_runes
			* rune(vec2(fract(cell.x), cell.y), hash(vec2(floor(cell.x), 3.0)));

	float crackle = noise(at * 5.0 + vec2(0.0, TIME * 0.7)) * 0.6 + noise(at * 13.0 - TIME * 0.9) * 0.4;
	float veins = pow(1.0 - abs(crackle * 2.0 - 1.0), 9.0);
	float front = progress * 1.04 + (crackle - 0.5) * 0.08;
	float reached = 1.0 - smoothstep(front - 0.02, front + 0.02, arrival);
	float crest = reached * smoothstep(front - 0.16, front, arrival) * step(progress, 0.995);
	float urgency = smoothstep(0.7, 1.0, progress);

	float carved = clamp(outline + inner_line * 0.7 + runes * 0.9, 0.0, 1.0);
	float glow = reached * (0.1 + 0.3 * arrival + veins * 0.7) + crest * 0.6;
	vec3 light = ember * (carved * 1.5 + glow * 0.9);
	light += hot * (outline * (0.35 + urgency) + crest * 0.5 + veins * reached * (0.3 + urgency * 0.7));
	light += hot * runes * reached * 0.9;
	// Scorched stone under the light keeps it red on pale and coloured floors alike.
	float scorched = 0.42;
	ALBEDO = light;
	ALPHA = step(0.0, inside) * clamp(max(scorched * smoothstep(0.0, band * 0.5, inside), carved) + glow * 0.35, 0.0, 0.95);
}
