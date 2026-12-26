// The paint of every body, shared by the shaders that dress it.
// Painted light: two wide steps that melt into each other, and a cold rim so that every
// character stands out from the dark floor. Colours come from the model's vertices.

uniform float metal : hint_range(0.0, 1.0) = 0.0;
uniform float glow : hint_range(0.0, 1.0) = 0.0;
uniform float glow_strength = 3.0;
uniform vec3 rim_color : source_color = vec3(0.55, 0.7, 1.0);
uniform float rim_strength = 0.35;
// A body that is struck lights up for an instant.
instance uniform float flash = 0.0;
// The golden edge of an elite.
instance uniform float gilded = 0.0;
// The knight stands out from the dark.
instance uniform float presence = 0.0;
// No two of a crowd are the same: skin and cloth from cold to warm, steel from dark to bright.
instance uniform float skin_tone = 0.0;
instance uniform float steel_tone = 0.0;
// What is about to strike turns red. Index 5 belongs to the mirror that is drawn over the same body.
instance uniform float menace : instance_index(6) = 0.0;

void fragment() {
	vec3 varied = mix(1.0 + skin_tone * vec3(0.34, 0.12, -0.25), vec3(1.0 + steel_tone * 0.45), metal);
	vec3 paint = COLOR.rgb;
	float shining = 0.0;
#ifdef DYED
	vec4 dye = dyed(paint, sewn, metal, TIME);
	paint = dye.rgb;
	shining = dye.a;
#endif
	vec3 color = paint * mix(varied, vec3(1.0), glow);
	color = mix(color, vec3(0.9, 0.08, 0.03) * (0.4 + dot(color, vec3(0.4))), menace * 0.75);
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 world_normal = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	// Metal mirrors a bright ceiling and a dark floor.
	float sky = smoothstep(-0.2, 0.9, world_normal.y);
	color *= mix(1.0, mix(0.6, 1.5, sky), metal);
	ALBEDO = color * (1.0 - glow);
	ROUGHNESS = mix(0.9, 0.35, metal);
	SPECULAR = 0.0;
	// What looks down gets less of the light that comes from everywhere.
	AO = mix(0.7, 1.0, smoothstep(-0.9, 0.5, world_normal.y));
	float rim = smoothstep(0.4, 1.0, 1.0 - facing);
	rim *= rim * rim_strength * (0.4 + 0.6 * sky);
	EMISSION = paint * (glow * glow_strength + shining) + rim_color * rim * (1.0 - glow) * (0.25 + color)
			+ vec3(0.85, 0.95, 1.0) * flash * (0.7 + 0.8 * (1.0 - facing))
			+ vec3(1.0, 0.09, 0.02) * menace * (0.45 + 1.2 * pow(1.0 - facing, 1.5))
			+ vec3(1.0, 0.72, 0.3) * gilded * pow(1.0 - facing, 1.6) * 1.3
			+ (vec3(0.18, 0.22, 0.26) + color) * presence * (0.12 + 0.9 * pow(1.0 - facing, 3.0));
}

void light() {
	float slope = dot(NORMAL, LIGHT);
	float lit = 0.6 * smoothstep(-0.05, 0.35, slope) + 0.4 * smoothstep(0.3, 0.8, slope);
	DIFFUSE_LIGHT += lit * ATTENUATION * LIGHT_COLOR / PI;
	float shine = pow(max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0), 40.0);
	SPECULAR_LIGHT += metal * smoothstep(0.1, 0.8, shine) * 0.4 * ATTENUATION * LIGHT_COLOR / PI;
}
