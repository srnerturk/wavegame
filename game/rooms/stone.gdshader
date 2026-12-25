shader_type spatial;
// Old stone: big stains, a mottled skin and fine grain, all from its place in the world, so no
// texture is needed and no two stones look alike. Light turns over it softly.

uniform float stains : hint_range(0.0, 1.0) = 0.3;
uniform float grain : hint_range(0.0, 1.0) = 0.1;
uniform float roughness_of_skin : hint_range(0.0, 1.0) = 0.16;
uniform vec3 cold_stone : source_color = vec3(0.94, 0.97, 1.0);
uniform vec3 warm_stone : source_color = vec3(1.0, 0.96, 0.9);
uniform float polish : hint_range(0.0, 2.0) = 1.0;

#include "res://game/feedback/noise.gdshaderinc"

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	vec3 steep = abs(up);
	// The plane this stone lies in, and its two directions.
	vec3 across = vec3(1.0, 0.0, 0.0);
	vec3 along = vec3(0.0, 0.0, 1.0);
	if (steep.y < max(steep.x, steep.z)) {
		across = steep.x > steep.z ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
		along = vec3(0.0, 1.0, 0.0);
	}
	vec2 at = vec2(dot(place, across), dot(place, along));

	float stain = noise(at * 0.42 + 7.0) * 0.6 + noise(at * 1.15) * 0.4;
	float skin = noise(at * 8.0);
	float fine = noise(at * 23.0);
	float shade = 1.0 + stains * (smoothstep(0.2, 0.8, stain) * 2.0 - 1.0);
	shade *= 1.0 + grain * (skin + fine - 1.0);
	vec3 tint = mix(cold_stone, warm_stone, smoothstep(0.3, 0.7, noise(at * 0.65 + 31.0)));
	ALBEDO = COLOR.rgb * shade * tint;

	vec2 slope = vec2(noise(at * 8.0 + vec2(0.4, 0.0)), noise(at * 8.0 + vec2(0.0, 0.4))) - skin;
	vec3 bent = normalize(up - (across * slope.x + along * slope.y) * roughness_of_skin);
	NORMAL = normalize((VIEW_MATRIX * vec4(bent, 0.0)).xyz);
	ROUGHNESS = 0.9;
	SPECULAR = 0.0;
	AO = mix(0.6, 1.0, smoothstep(-0.9, 0.5, up.y));
}

void light() {
	float lit = smoothstep(-0.08, 0.95, dot(NORMAL, LIGHT));
	DIFFUSE_LIGHT += lit * ATTENUATION * LIGHT_COLOR / PI;
	// Feet have polished it a little. Dark stone shines less, or walls would gleam in the depth.
	float shine = pow(max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0), 18.0);
	SPECULAR_LIGHT += ALBEDO * polish * shine * lit * ATTENUATION * LIGHT_COLOR / PI;
}
