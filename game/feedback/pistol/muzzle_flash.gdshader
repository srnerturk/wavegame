shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Light that bursts out of an old barrel towards UV.x = 1: a long jet among
// torn petals. It has the colour of the combo and never that of danger.

#include "res://game/feedback/noise.gdshaderinc"

uniform vec4 core_color : source_color = vec4(0.15, 0.9, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(0.6, 1.0, 1.0, 1.0);
uniform float fade : hint_range(0.0, 1.0) = 0.0;
uniform float seed = 0.0;

// A jet along its way, ragged at its sides. From 0 to 1.
float jet(vec2 at, float way, float long_is, float wide, float chance) {
	vec2 ahead = vec2(cos(way), sin(way));
	float gone = dot(at, ahead) / long_is;
	float aside = dot(at, vec2(-ahead.y, ahead.x));
	float ragged = noise(vec2(gone * 7.0 - fade * 6.0 + chance, chance)) - 0.5;
	float shape = wide * smoothstep(-0.02, 0.22, gone) * pow(clamp(1.0 - gone, 0.0, 1.0), 0.8);
	float tongue = noise(vec2(aside / wide * 2.5 + chance, gone * 3.0 - fade * 5.0)) - 0.5;
	return step(0.0, gone) * step(gone, 1.0) * clamp(1.0 - abs(aside + ragged * wide * 0.4) / max(shape * (1.0 + tongue * 1.2), 0.001), 0.0, 1.0);
}

void fragment() {
	// The muzzle is a fifth of the way in.
	vec2 at = vec2(UV.x * 1.25 - 0.25, UV.y - 0.5);
	float opened = smoothstep(0.0, 0.25, fade + 0.12);
	float heat = jet(at, 0.0, 0.95 * opened, 0.17, seed);
	// Four more of chance length, wide open like the petals of a torn flower.
	for (int i = 0; i < 4; i++) {
		float chance = hash(vec2(seed, float(i)));
		float way = (float(i) - 1.5) * 0.62 + (chance - 0.5) * 0.5;
		heat = max(heat, jet(at, way, (0.26 + 0.34 * chance) * opened, 0.13, seed + float(i) * 4.0) * 0.85);
	}
	heat = max(heat, clamp(1.0 - length(at) / 0.15, 0.0, 1.0));
	// It goes out from the muzzle, so that the tips fly on.
	heat -= smoothstep(0.25, 1.0, fade) * (1.25 - length(at));
	vec3 light = rim_color.rgb * smoothstep(0.0, 0.3, heat) * 0.55 + core_color.rgb * smoothstep(0.12, 0.5, heat);
	ALBEDO = light + vec3(1.0) * smoothstep(0.4, 0.85, heat) * 1.1;
	ALPHA = 1.0 - fade * fade;
}
