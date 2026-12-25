extends GutTest
## The knight's other clothes: the same model in other colours.

var model: CharacterModel


func before_each() -> void:
	model = CharacterModel.new()
	model.model = load("res://content/models/knight.glb")
	add_child_autofree(model)
	model.hold(Run.SWORDS[0].model)


func after_each() -> void:
	ToonLook.mirror = null


func _skin() -> MeshInstance3D:
	return KnightLook.skin_of(model)


func _shader_of(surface: String) -> Shader:
	return _material_of(surface).shader


func _material_of(surface: String) -> ShaderMaterial:
	var skin := _skin()
	for i in skin.mesh.get_surface_count():
		if skin.mesh.surface_get_material(i).resource_name.begins_with(surface):
			return skin.get_surface_override_material(i)
	return null


func test_every_look_dresses_cloth_and_steel(look: StringName = use_parameters(KnightLook.LOOKS)) -> void:
	KnightLook.wear(model, look)
	assert_eq(_shader_of("matte"), KnightLook.SHADER)
	assert_eq(_shader_of("metal"), KnightLook.SHADER)
	assert_eq(_shader_of("glow"), ToonLook.SHADER, "the light in the visor stays")
	assert_eq(_material_of("metal").get_shader_parameter("metal"), 1.0)
	assert_eq(_material_of("matte").get_shader_parameter("look"), KnightLook.LOOKS.find(look) + 1)


func test_the_weapon_keeps_its_own_colours() -> void:
	KnightLook.wear(model, &"look_ink")
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if mesh != _skin():
			for i in mesh.mesh.get_surface_count():
				assert_ne((mesh.get_surface_override_material(i) as ShaderMaterial).shader, KnightLook.SHADER)


func test_no_look_is_the_usual_knight(none: StringName = use_parameters([&"", &"look_of_nobody"])) -> void:
	KnightLook.wear(model, &"look_frost")
	KnightLook.wear(model, none)
	assert_eq(_shader_of("matte"), ToonLook.SHADER)
	assert_eq(_shader_of("metal"), ToonLook.SHADER)


func test_the_body_stays_the_same() -> void:
	var before := _skin().mesh
	var bones: PackedInt32Array = before.surface_get_arrays(0)[Mesh.ARRAY_BONES]
	KnightLook.wear(model, &"look_dawn")
	var after := _skin().mesh
	assert_eq(after.get_surface_count(), before.get_surface_count())
	assert_eq(after.surface_get_arrays(0)[Mesh.ARRAY_BONES], bones)
	assert_eq(after.get_aabb().size.snappedf(0.01), before.get_aabb().size.snappedf(0.01))


## So that a pattern runs down the cape, whatever the cape is doing.
func test_every_corner_remembers_where_it_was_sewn() -> void:
	KnightLook.wear(model, &"look_ink")
	var arrays := _skin().mesh.surface_get_arrays(0)
	var corner: Vector3 = arrays[Mesh.ARRAY_VERTEX][0]
	var sewn: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
	assert_almost_eq(Vector3(sewn[0], sewn[1], sewn[2]), Vector3(corner.z, corner.y, corner.x), Vector3.ONE * 0.001)


func test_water_shows_every_look() -> void:
	KnightLook.wear(model, &"look_marble")
	var water := ShaderMaterial.new()
	ToonLook.mirror = water
	assert_eq(_material_of("matte").next_pass, water)
