shader_type canvas_item;

uniform vec4 flash_color : source_color = vec4(1.0);
uniform float amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float edge = smoothstep(0.35, 0.75, distance(UV, vec2(0.5)));
	COLOR = vec4(flash_color.rgb, edge * amount * 0.7);
}
