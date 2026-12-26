shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// One great snowflake that opens on the floor around the knight. Its six arms end exactly where
// the calm ends, and hoarfrost hangs between them.

#include "res://game/feedback/noise.gdshaderinc"
#include "res://game/feedback/ground.gdshaderinc"

uniform vec3 color : source_color = vec3(0.3, 0.72, 1.0);
uniform vec3 pale : source_color = vec3(0.86, 0.97, 1.0);
uniform float reach = 5.0;
uniform float grown = 0.0;
uniform float fade = 0.0;

const float SIXTH = 1.0471976;

void vertex() {
	VERTEX = follow_ground(VERTEX, MODEL_MATRIX);
}

// A needle from a point of the arm outwards, thinner towards its end.
float needle(vec2 at, float root, float way, float long_is, float thick) {
	vec2 along = vec2(cos(way), sin(way));
	vec2 off = at - vec2(root, 0.0);
	float gone = dot(off, along);
	float share = clamp(gone / long_is, 0.0, 1.0);
	float aside = length(off - along * share * long_is);
	float wide = thick * (1.0 - share * 0.85);
	return 1.0 - smoothstep(wide * 0.35, wide, aside);
}

void fragment() {
	vec2 from_middle = (UV - 0.5) * 2.0;
	float far = length(from_middle);
	float angle = atan(from_middle.y, from_middle.x) + 0.2;
	// All six arms are one, and each has two like halves.
	float turned = mod(angle + SIXTH * 0.5, SIXTH) - SIXTH * 0.5;
	vec2 at = vec2(cos(turned), abs(sin(turned))) * far;
	float arm = needle(at, 0.03, 0.0, 0.95, 0.022);
	for (int i = 0; i < 6; i++) {
		float root = 0.2 + float(i) * 0.125;
		float long_is = 0.27 * sin((float(i) + 1.2) / 6.6 * 3.1416);
		arm = max(arm, needle(at, root, SIXTH, long_is, 0.015));
		vec2 twig = at - vec2(root, 0.0) - vec2(0.5, 0.866) * long_is * 0.55;
		arm = max(arm, needle(twig, 0.0, 0.0, long_is * 0.42, 0.010));
		arm = max(arm, needle(twig, 0.0, SIXTH * 2.0, long_is * 0.36, 0.010));
	}
	vec2 place = from_middle * reach;
	float heart = 1.0 - smoothstep(0.0, 0.022, abs(at.x - 0.13));
	heart = max(heart, 1.0 - smoothstep(0.0, 0.012, abs(at.x + at.y * 0.577 - 0.24)));
	arm = max(arm, heart * step(far, 0.3) * 0.7);
	float grain = noise(place * 2.2);
	float needles = noise(vec2(angle * 26.0, far * reach * 1.6)) * noise(vec2(angle * 61.0, far * reach * 0.8));
	float hoar = smoothstep(0.5, 0.95, far + (grain - 0.5) * 0.4) * (1.0 - smoothstep(0.86, 1.0, far + needles * 0.35 - 0.05));
	float front = grown * 1.08;
	float open = 1.0 - smoothstep(front - 0.1, front, far + (grain - 0.5) * 0.08);
	float to_crest = (far - grown * 0.96) * 18.0;
	float crest = exp(-to_crest * to_crest) * (1.0 - grown * grown);
	float left = smoothstep(fade * 1.25 - 0.25, fade * 1.25, noise(place * 3.4) * 0.7 + 0.3 * (1.0 - far));
	vec2 crumb = floor(place * 6.0);
	float glitter = step(0.93, hash(crumb)) * (1.0 - smoothstep(0.03, 0.22, length(place * 6.0 - crumb - 0.5)));
	glitter *= 0.5 + 0.5 * sin(TIME * 7.0 + hash(crumb + 2.0) * 40.0);
	vec3 light = mix(color, pale, 0.45) * arm * 1.1 + color * exp(-at.y * 16.0) * 0.22 * (1.0 - far);
	light += color * hoar * (0.05 + needles * 1.5) + pale * glitter * 0.7 + color * 0.035;
	light = light * open * left + mix(color, pale, 0.6) * crest * 0.7;
	ALBEDO = light;
	ALPHA = (1.0 - smoothstep(0.985, 1.0, far)) * (1.0 - fade * fade);
}
