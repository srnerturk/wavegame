shader_type canvas_item;
// Bends the picture along a ring that runs outwards over the floor.

uniform sampler2D picture : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 centre = vec2(0.5);
uniform float aspect = 1.7778;
uniform float radius = 0.0;
uniform float strength = 0.0;
// The camera looks down at an angle, so a circle on the floor is seen flattened.
uniform float flatness = 0.574;

void fragment() {
	vec2 offset = (SCREEN_UV - centre) * vec2(aspect, 1.0 / flatness);
	float far = length(offset);
	float wave = exp(-pow((far - radius) / 0.07, 2.0));
	vec2 bend = offset / max(far, 0.001) * wave * strength * vec2(1.0 / aspect, flatness);
	vec2 at = SCREEN_UV - bend;
	// The colours part a little on the crest, as in glass.
	COLOR = vec4(
		texture(picture, at - bend * 0.15).r, texture(picture, at).g, texture(picture, at + bend * 0.15).b, 1.0
	);
}
