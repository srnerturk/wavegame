// Bends flat meshes over terraces and stairs. ReliefMap sets both; without a size all is flat.
global uniform sampler2D relief_map : filter_linear, repeat_disable;
global uniform vec2 relief_size;
// From wall to wall, also in rooms that are flat.
global uniform vec2 room_size;

float ground_height(vec2 place) {
	return textureLod(relief_map, place / relief_size + 0.5, 0.0).r;
}

// For what stands at its own height, like a beam: every corner keeps its distance to the ground.
vec3 follow_ground(vec3 corner, mat4 model) {
	if (relief_size.x <= 0.0) {
		return corner;
	}
	vec3 world = (model * vec4(corner, 1.0)).xyz;
	world.y += ground_height(world.xz) - ground_height(model[3].xz);
	return (inverse(model) * vec4(world, 1.0)).xyz;
}

// For marks whose bearer may stand on another level than the ground they cover.
vec3 lie_on_ground(vec3 corner, mat4 model, float clearance) {
	if (relief_size.x <= 0.0) {
		return corner;
	}
	vec3 world = (model * vec4(corner, 1.0)).xyz;
	world.y = ground_height(world.xz) + clearance;
	return (inverse(model) * vec4(world, 1.0)).xyz;
}
