shader_type spatial;
render_mode cull_disabled;
// Cloth that hangs down from its pole at x = 0 and flies out along x as the wind pulls.

uniform float pull : hint_range(0.0, 1.0) = 0.0;
uniform float cloth_length = 1.7;
uniform vec3 cloth : source_color = vec3(0.42, 0.06, 0.13);
uniform vec3 hem : source_color = vec3(0.62, 0.48, 0.24);

void vertex() {
	float along = VERTEX.x / cloth_length;
	float hang = mix(1.35, 0.06, pull);
	float across = VERTEX.y * (1.0 - along * 0.75);
	float wave = sin(along * 9.0 - TIME * mix(2.0, 17.0, pull)) * along * mix(0.05, 0.16, pull);
	vec2 way = vec2(cos(hang), -sin(hang));
	VERTEX = vec3(way * VERTEX.x + vec2(-way.y, way.x) * across, wave);
	NORMAL = normalize(vec3(0.0, 0.0, 1.0) + vec3(-wave * 3.0, 0.0, 0.0));
}

void fragment() {
	float edge = step(0.4, abs(UV.y - 0.5));
	ALBEDO = mix(cloth, hem, edge);
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
}
