shader_type canvas_item;
// Letters of beaten metal: light falls on them from above.

uniform float height = 100.0;
uniform vec3 above : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 below : source_color = vec3(0.72, 0.5, 0.32);

varying float down;

void vertex() {
	down = VERTEX.y / height;
}

void fragment() {
	COLOR.rgb *= mix(above * 1.12, below, smoothstep(0.25, 0.85, down));
}
