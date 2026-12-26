shader_type spatial;
// The knight's other clothes. The model stays the same: its own colours say what is cape, tabard, steel or
// gold, and where each piece lay when it was sewn says how a pattern runs over it. So the ink runs down the
// cape and not down the screen.

#define DYED
#include "res://game/feedback/noise.gdshaderinc"

const int EMBER = 1;
const int FROST = 2;
const int INK = 3;
const int MARBLE = 4;
const int DAWN = 5;
const int CANDLE = 6;

uniform int look = 1;

// x is ahead, y is up, z is to its right.
varying vec3 sewn;

void vertex() {
	sewn = CUSTOM0.xyz;
}

vec2 heart_of(vec2 cell) {
	return vec2(hash(cell), hash(cell + 57.0)) * 0.8 + 0.1;
}

// x: how near the seam between two plates is. y: which plate it is.
vec2 plates(vec2 at) {
	vec2 cell = floor(at);
	vec2 inside = fract(at);
	float nearest = 8.0;
	float second = 8.0;
	float which = 0.0;
	for (int i = 0; i < 9; i++) {
		vec2 step_to = vec2(mod(float(i), 3.0) - 1.0, floor(float(i) / 3.0) - 1.0);
		float far = length(step_to + heart_of(cell + step_to) - inside);
		float closer = step(far, nearest);
		second = mix(min(second, far), nearest, closer);
		which = mix(which, hash(cell + step_to + 13.0), closer);
		nearest = min(nearest, far);
	}
	return vec2(second - nearest, which);
}

// Each look gives the cloth of the cape and the plume (down: 0 at the shoulders or the helmet, 1 at the end),
// and how much of it shines by itself.

// Burnt cloth that still glows in its cracks, more towards the hem.
vec4 ember_cloth(vec2 at, float down, float time) {
	vec2 bent = at + (vec2(noise(at * 5.0), noise(at * 5.0 + 20.0)) - 0.5) * 0.12;
	vec2 plate = plates(bent * vec2(8.0, 6.0));
	float breath = 0.55 + 0.45 * noise(vec2(plate.y * 9.0, time * 0.8));
	float hot = smoothstep(0.25, 1.0, down) * breath;
	float cracks = (1.0 - smoothstep(0.015, 0.06 + 0.10 * hot, plate.x)) * smoothstep(0.1, 0.45, hot);
	float eaten = smoothstep(0.90, 0.97, down + (noise(at * 14.0) - 0.5) * 0.10);
	float glowing = clamp(cracks + eaten * (0.5 + 0.5 * breath), 0.0, 1.0);
	vec3 charred = vec3(0.034, 0.029, 0.032) * (0.7 + 0.6 * plate.y);
	return vec4(mix(charred, vec3(1.0, 0.70, 0.24), glowing), glowing * (0.7 + 0.7 * hot));
}

// Window frost that has grown from the hem over deep blue.
vec4 frost_cloth(vec2 at, float down, float time) {
	vec2 plate = plates(at * vec2(6.5, 5.0) + (vec2(noise(at * 9.0), noise(at * 9.0 + 40.0)) - 0.5) * 0.5);
	float turn = floor(plate.y * 3.0) * 1.0472 + 0.5;
	vec2 along = vec2(cos(turn), sin(turn));
	float needles = noise(vec2(dot(at, along) * 7.0, dot(at, vec2(-along.y, along.x)) * 70.0));
	float grown = smoothstep(plate.y * 0.35, plate.y * 0.35 + 0.45, down + (noise(at * 16.0) - 0.5) * 0.12);
	float seams = 1.0 - smoothstep(0.0, 0.09, plate.x);
	float rime = grown * clamp(0.35 + 0.65 * smoothstep(0.35, 0.8, needles) + seams * 0.5, 0.0, 1.0);
	vec2 crumb = floor(at * 34.0);
	float glint = step(0.93, hash(crumb)) * pow(0.5 + 0.5 * sin(time * 2.2 + hash(crumb + 3.0) * 40.0), 12.0);
	vec3 cloth = mix(vec3(0.018, 0.06, 0.16), vec3(0.05, 0.17, 0.33), down);
	return vec4(mix(cloth, vec3(0.50, 0.72, 0.86), rime) + glint * grown * 0.5, glint * grown * 1.4 + rime * 0.06);
}

// A page of old writing, and ink that runs down over it.
vec4 ink_cloth(vec2 at, float down, float time) {
	float column = at.x * 17.0;
	float index = floor(column);
	float aside = abs(fract(column) - 0.5) * 2.0;
	float chance = hash(vec2(index, 3.0));
	// What has run dry, and one drop that is still on its way.
	float length_is = 0.22 + 0.56 * chance * chance + 0.12 * noise(vec2(column * 0.7, 9.0));
	float way = fract(time * (0.045 + 0.05 * chance) + chance * 7.0);
	float drop = mix(length_is - 0.05, 1.15, way * way);
	float body = 1.0 - smoothstep(0.72, 0.88, aside + smoothstep(length_is - 0.22, length_is, down) * 0.8 - (1.0 - smoothstep(0.12, 0.42, down)) * 0.35);
	float running = (1.0 - smoothstep(0.16, 0.30, aside)) * step(down, drop) * step(0.35, chance);
	float bead = 1.0 - smoothstep(0.7, 1.0, length(vec2(aside * 1.5, (down - drop) * 26.0)));
	float shoulders = 1.0 - smoothstep(0.20, 0.25, down + (noise(at * 9.0) - 0.5) * 0.14);
	float ink = clamp(max(max(body, shoulders), max(running, bead * step(0.35, chance))), 0.0, 1.0);
	// Lines of a hand nobody can read any more.
	float row = down * 17.0;
	float pen = noise(vec2(at.x * 60.0, floor(row) * 7.0)) * 0.7 + noise(vec2(at.x * 23.0, floor(row) * 3.0 + 5.0)) * 0.5;
	float written = (1.0 - smoothstep(0.10, 0.24, abs(fract(row) - 0.5 + (pen - 0.6) * 0.5))) * smoothstep(0.42, 0.55, pen);
	vec3 page = vec3(0.47, 0.37, 0.22) * (0.78 + 0.3 * noise(at * 6.0)) * (1.0 - 0.45 * smoothstep(0.86, 1.0, down));
	page = mix(page, vec3(0.05, 0.035, 0.05), written * 0.75);
	vec3 wet = vec3(0.010, 0.010, 0.026) + vec3(0.10, 0.12, 0.24) * smoothstep(0.35, 0.6, aside) * body * smoothstep(0.2, 0.45, down) * 0.35;
	return vec4(mix(page, wet, ink), 0.0);
}

// White stone that has once been broken, and is joined again with gold.
vec4 marble_cloth(vec2 at, float down, float time) {
	// The veins of a block all run one way.
	vec2 bent = vec2(at.x * 7.0 + at.y * 4.0, at.y * 2.2 - at.x * 1.2) + (vec2(noise(at * 9.0), noise(at * 9.0 + 17.0)) - 0.5) * 0.9;
	float vein = abs(noise(bent) * 2.0 - 1.0);
	float grey = 1.0 - smoothstep(0.0, 0.16, vein);
	float fine = 1.0 - smoothstep(0.0, 0.10, abs(noise(bent * 2.6 + 8.0) * 2.0 - 1.0));
	vec2 broken = plates(at * 2.7 + (vec2(noise(at * 9.0), noise(at * 9.0 + 7.0)) - 0.5) * 0.35);
	float seam = 1.0 - smoothstep(0.018, 0.045, broken.x);
	// Now and then a glint wanders through the gold.
	float glint = exp(-abs(fract(down * 0.5 + at.x * 0.3 - time * 0.12) - 0.5) * 26.0);
	vec3 stone = vec3(0.56, 0.55, 0.53) * (0.9 + 0.14 * broken.y);
	stone = mix(stone, vec3(0.22, 0.23, 0.26), clamp(grey * 0.75 + fine * 0.30, 0.0, 1.0));
	return vec4(mix(stone, vec3(0.92, 0.60, 0.17), seam), seam * (0.10 + glint * 1.6));
}

// The sky before the sun: night at the shoulders, and the first light at the hem.
vec4 dawn_cloth(vec2 at, float down, float time) {
	float cloud = noise(vec2(at.x * 5.0 + time * 0.08, down * 13.0)) - 0.5;
	float sky = down + cloud * 0.16;
	vec3 color = mix(vec3(0.012, 0.016, 0.075), vec3(0.09, 0.035, 0.17), smoothstep(0.1, 0.4, sky));
	color = mix(color, vec3(0.52, 0.13, 0.22), smoothstep(0.35, 0.68, sky));
	color = mix(color, vec3(0.95, 0.62, 0.30), smoothstep(0.66, 0.96, sky));
	// The sun is still below the hem. One sees its rays.
	vec2 from_sun = vec2(at.x * 1.1, 1.08 - down);
	float angle = atan(from_sun.x, from_sun.y);
	float rays = smoothstep(0.45, 0.75, noise(vec2(angle * 9.0 + time * 0.12, 2.0)));
	float near = 1.0 - smoothstep(0.10, 0.62, length(from_sun));
	vec2 cell = floor(at * 21.0);
	vec2 star_at = fract(at * 21.0) - 0.5 - (vec2(hash(cell), hash(cell + 4.0)) - 0.5) * 0.6;
	float star = step(0.80, hash(cell + 8.0)) * (1.0 - smoothstep(0.03, 0.20, length(star_at)));
	star *= (1.0 - smoothstep(0.30, 0.48, down)) * (0.6 + 0.4 * sin(time * 1.7 + hash(cell) * 30.0));
	color = mix(color, vec3(1.0, 0.80, 0.46), rays * near * 0.75);
	color = mix(color, vec3(0.85, 0.92, 1.0), star);
	return vec4(color, star * 1.3 + near * (0.05 + 0.45 * rays) + 0.04);
}

// Wax that has run down in drops, with the light of a candle behind its hem.
vec4 candle_cloth(vec2 at, float down, float time) {
	float column = at.x * 11.0 + noise(vec2(down * 3.0, 4.0)) * 0.5;
	float index = floor(column);
	float aside = abs(fract(column) - 0.5) * 2.0;
	float length_is = 0.35 + 0.5 * hash(vec2(index, 6.0));
	float wide = 0.62 + 0.25 * smoothstep(length_is - 0.13, length_is - 0.03, down);
	float run = (1.0 - smoothstep(wide - 0.16, wide, aside)) * (1.0 - smoothstep(length_is - 0.02, length_is + 0.01, down + aside * aside * 0.05));
	float edge = smoothstep(wide - 0.5, wide - 0.1, aside) * run;
	float flicker = 0.78 + 0.22 * noise(vec2(time * 5.0, 1.0));
	float sway = noise(vec2(at.x * 4.0 + time * 0.5, time * 0.9)) - 0.5;
	float glow = smoothstep(0.42, 1.0, down + sway * 0.12);
	// Small flames stand along the hem.
	float flame = at.x * 9.0 + (noise(vec2(down * 9.0 - time * 1.6, at.x * 3.0)) - 0.5) * 1.1;
	float which = floor(flame);
	float tall = (0.08 + 0.20 * hash(vec2(which, 2.0))) * (0.75 + 0.5 * noise(vec2(time * 3.0, which)));
	float up = (1.0 - down) / tall;
	float shape = 0.75 * pow(clamp(1.0 - up, 0.0, 1.0), 0.65) * smoothstep(-0.5, 0.35, up);
	float tongue = 1.0 - smoothstep(0.45, 1.0, abs(fract(flame) - 0.5) * 2.0 / max(shape, 0.01));
	tongue *= step(up, 1.0);
	vec3 wax = mix(vec3(0.20, 0.13, 0.075), vec3(0.62, 0.50, 0.33), run) * (1.0 - edge * 0.35);
	wax = mix(wax, vec3(1.0, 0.70, 0.28), glow * glow * 0.45);
	return vec4(mix(wax, vec3(1.0, 0.86, 0.52), tongue), (glow * glow * 0.30 + tongue * 0.95) * flicker);
}

vec4 cloth_of(vec2 at, float down, float time) {
	if (look == EMBER) {
		return ember_cloth(at, down, time);
	} else if (look == FROST) {
		return frost_cloth(at, down, time);
	} else if (look == INK) {
		return ink_cloth(at, down, time);
	} else if (look == MARBLE) {
		return marble_cloth(at, down, time);
	} else if (look == DAWN) {
		return dawn_cloth(at, down, time);
	}
	return candle_cloth(at, down, time);
}

vec3 steel_of() {
	if (look == EMBER) {
		return vec3(0.52, 0.40, 0.35);
	} else if (look == FROST) {
		return vec3(1.05, 1.32, 1.42);
	} else if (look == INK) {
		return vec3(0.36, 0.38, 0.50);
	} else if (look == MARBLE) {
		return vec3(1.62, 1.42, 1.10);
	} else if (look == DAWN) {
		return vec3(1.40, 0.98, 0.86);
	}
	return vec3(0.66, 0.58, 0.46);
}

vec3 gold_of() {
	if (look == FROST) {
		return vec3(0.62, 1.10, 5.0);
	} else if (look == INK) {
		return vec3(0.62, 0.66, 0.90);
	} else if (look == DAWN) {
		return vec3(1.12, 1.10, 2.6);
	}
	return vec3(1.15, 1.12, 1.0);
}

vec3 tabard_of() {
	if (look == EMBER) {
		return vec3(0.050, 0.036, 0.036);
	} else if (look == FROST) {
		return vec3(0.035, 0.10, 0.19);
	} else if (look == INK) {
		return vec3(0.014, 0.014, 0.034);
	} else if (look == MARBLE) {
		return vec3(0.10, 0.115, 0.15);
	} else if (look == DAWN) {
		return vec3(0.040, 0.026, 0.13);
	}
	return vec3(0.050, 0.034, 0.030);
}

// The colour of a piece of the knight, and how much of it shines by itself.
vec4 dyed(vec3 paint, vec3 at, float is_metal, float time) {
	float is_gold = step(paint.b * 2.0, paint.r);
	vec3 metal_paint = paint * mix(steel_of(), gold_of(), is_gold);
	float is_wine = step(paint.g * 4.0, paint.r);
	float is_navy = step(paint.r * 3.0, paint.b);
	// The model has darker folds in its colours. They stay.
	float fold = mix(paint.b / 0.12, paint.r / 0.23, is_wine);
	float is_plume = step(1.3, at.y);
	float down = mix((1.16 - at.y) / 0.92, clamp((0.02 - at.x) / 0.30, 0.0, 1.0), is_plume);
	vec4 cloth = cloth_of(mix(vec2(at.z, at.y), vec2(at.x, at.z + at.y), is_plume), clamp(down, 0.0, 1.0), time);
	vec4 other = vec4(mix(paint, tabard_of() * fold, is_navy), 0.0);
	vec4 matte = mix(other, vec4(cloth.rgb * mix(1.0, fold, 0.6), cloth.a), is_wine);
	return mix(matte, vec4(metal_paint, 0.0), is_metal);
}

#include "res://game/characters/toon.gdshaderinc"
