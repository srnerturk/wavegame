shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

// UV.x runs along the sweep, UV.y from the player to the rim.
uniform vec4 core_color : source_color = vec4(0.2, 0.9, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0);
uniform float strength = 1.0;
uniform float sweep : hint_range(0.0, 1.0) = 1.0;
uniform float fade : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float swept = 1.0 - smoothstep(sweep - 0.05, sweep + 0.001, UV.x * 0.95);
	float inner = pow(UV.y, 2.5) * 0.35;
	float rim = smoothstep(0.80, 0.93, UV.y) * (1.0 - smoothstep(0.97, 1.0, UV.y));
	float streaks = 0.75 + 0.25 * sin(UV.y * 40.0 + UV.x * 6.0);
	// Fading eats the beam from the inside out, so the rim lingers.
	float remaining = smoothstep(fade - 0.2, fade + 0.05, UV.y + 0.05) * (1.0 - fade);
	ALBEDO = (core_color.rgb * inner * streaks + rim_color.rgb * rim * 2.2) * strength;
	ALPHA = clamp(swept * remaining, 0.0, 1.0);
}
