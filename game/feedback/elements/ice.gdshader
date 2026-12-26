shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// Crystals that burst out of the ground. The mesh stands around its middle, the crystal grows
// from its foot. Each instance carries its delay in seconds.

uniform vec3 color : source_color = vec3(0.3, 0.72, 1.0);
uniform vec3 pale : source_color = vec3(0.88, 0.98, 1.0);
uniform float half_height = 0.5;
uniform float seconds = 0.0;
uniform float melted = 0.0;

varying float up;

void vertex() {
	up = VERTEX.y / (half_height * 2.0) + 0.5;
	float age = clamp((seconds - INSTANCE_CUSTOM.r) / 0.16, 0.0, 1.0);
	// Shoots a little past its height, then settles.
	float back = age - 1.0;
	float grown = (1.0 + 2.7 * back * back * back + 1.7 * back * back) * (1.0 - melted);
	VERTEX = vec3(VERTEX.x * min(1.0, grown * 1.4), up * half_height * 2.0 * grown, VERTEX.z * min(1.0, grown * 1.4));
}

void fragment() {
	// One flat tone per facet.
	vec3 facet = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	float lit = clamp(dot(facet, normalize(vec3(-0.35, 0.8, 0.5))) * 0.5 + 0.5, 0.0, 1.0);
	float rim = pow(1.0 - clamp(abs(dot(facet, VIEW)), 0.0, 1.0), 2.0);
	vec3 light = mix(color * 0.35, color, smoothstep(0.25, 0.6, lit));
	light = mix(light, pale, smoothstep(0.62, 0.85, lit) * 0.8);
	ALBEDO = light + pale * (rim * 0.45 + pow(up, 4.0) * 0.5);
}
