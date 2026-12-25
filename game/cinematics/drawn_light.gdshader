shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// Threads of pale light are drawn out of the knight and over the marble to the throne, and there they
// wind around it. Measured in metres; they run along the plane's own length.

uniform vec3 light : source_color = vec3(1.0, 0.8, 0.46);
uniform vec3 heart : source_color = vec3(1.0, 0.96, 0.84);
uniform vec2 size = vec2(8.0, 12.0);
uniform vec2 begin = vec2(0.0, 5.4);
uniform vec2 end = vec2(0.0, -3.0);
uniform float reach = 2.6;
// 0 to 1: first the way there, then the ring around the end, while the way empties behind it.
uniform float progress = 0.0;
uniform float fade = 0.0;

#include "res://game/feedback/noise.gdshaderinc"

const float WAY_SHARE = 0.6;
const int THREADS = 4;

void fragment() {
	vec2 at = (UV - 0.5) * size;
	vec2 way = end - begin;
	float along = dot(at - begin, way) / dot(way, way);
	float beside = dot(at - begin, normalize(vec2(-way.y, way.x)));
	float gone = clamp(progress / WAY_SHARE, 0.0, 1.0);
	float opened = clamp((progress - WAY_SHARE) / (1.0 - WAY_SHARE), 0.0, 1.0);

	float shine = 0.0;
	float core = 0.0;
	float belly = sin(3.14159 * clamp(along, 0.0, 1.0));
	float on_way = (1.0 - smoothstep(gone - 0.12, gone + 0.002, along)) * smoothstep(opened * 0.9 - 0.02, opened * 0.9 + 0.2, along);
	for (int i = 0; i < THREADS; i++) {
		float own = float(i);
		float bend = sin(along * (7.0 + own) + own * 1.9 + TIME * 0.8) * 0.5 + (noise(vec2(along * 9.0, own * 5.0)) - 0.5) * 0.6;
		float gap = abs(beside - bend * belly);
		float pulse = 0.45 + 0.55 * noise(vec2(along * 14.0 - TIME * 5.0, own * 3.0));
		shine += exp(-gap * 7.0) * 0.3 * pulse * on_way;
		core += exp(-gap * gap * 900.0) * pulse * on_way;
	}

	vec2 round_end = at - end;
	float away = length(round_end);
	vec2 turned = round_end / max(away, 0.001);
	float spin = TIME * 1.4 + away * 1.6;
	vec2 whirl = vec2(turned.x * cos(spin) - turned.y * sin(spin), turned.x * sin(spin) + turned.y * cos(spin));
	float strands = smoothstep(0.5, 0.85, noise(whirl * 2.6 + 11.0));
	float ring = (1.0 - smoothstep(reach * opened - 0.5, reach * opened + 0.05, away)) * smoothstep(0.3, 1.2, away);
	float front = exp(-abs(away - reach * opened) * 6.0) * (1.0 - opened * 0.6);
	shine += step(0.001, opened) * (ring * strands * 0.7 + front * 0.5);
	core += step(0.001, opened) * ring * smoothstep(0.75, 0.95, noise(whirl * 2.6 + 11.0)) * 0.6;

	vec2 rim = smoothstep(vec2(0.0), vec2(0.8), size * 0.5 - abs(at));
	ALBEDO = (light * shine + heart * core) * rim.x * rim.y * (1.0 - fade);
}
