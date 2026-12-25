extends GutTest
## Blows drive the mist apart, and it closes again.

var haze: PartingMist


func before_each() -> void:
	haze = PartingMist.new()
	var sheet := MeshInstance3D.new()
	sheet.mesh = PlaneMesh.new()
	(sheet.mesh as PlaneMesh).material = ShaderMaterial.new()
	((sheet.mesh as PlaneMesh).material as ShaderMaterial).shader = load("res://game/rooms/low_mist.gdshader")
	haze.sheets = [sheet]
	haze.add_child(sheet)
	add_child_autofree(haze)


func _clearings() -> PackedVector4Array:
	return ((haze.sheets[0].mesh as PlaneMesh).material as ShaderMaterial).get_shader_parameter("clearings")


func test_mist_opens_where_a_blow_passed_and_closes_again() -> void:
	haze.part(Vector2(2.0, 3.0), 1.5)
	haze._process(PartingMist.OPENING_SECONDS)
	var clearing := _clearings()[0]
	assert_eq(Vector3(clearing.x, clearing.y, clearing.z), Vector3(2.0, 3.0, 1.5))
	assert_almost_eq(clearing.w, 1.0, 0.01)
	haze._process(PartingMist.SECONDS)
	assert_almost_eq(_clearings()[0].w, 0.0, 0.001)
	assert_true(haze.is_whole)


func test_the_oldest_clearing_makes_room_for_a_new_one() -> void:
	for i in PartingMist.MOST + 1:
		haze.part(Vector2(i, 0.0), 1.0)
	haze._process(0.01)
	var clearings := _clearings()
	assert_eq(clearings.size(), PartingMist.MOST)
	assert_eq(clearings[0].x, 1.0)


func test_a_long_blade_opens_a_long_lane() -> void:
	haze.follow_blow(PlacedBeam.new(LineBeam.new(6.0, 1.0, 1), Vector2.ZERO, Vector2.RIGHT))
	haze._process(0.01)
	var clearings := _clearings()
	assert_gt(clearings[1].x, clearings[0].x)
	assert_almost_eq(clearings[0].y, 0.0, 0.001)


func test_a_burst_opens_the_mist_ring_by_ring() -> void:
	haze.burst(Vector2.ZERO, 1.6)
	haze._process(PartingMist.OPENING_SECONDS)
	var clearings := _clearings()
	assert_almost_eq(clearings[0].w, 1.0, 0.01)
	assert_eq(clearings[1].w, 0.0, "the wider ring is still to come")
	assert_gt(clearings[1].z, clearings[0].z)
	haze._process(PartingMist.RING_SECONDS)
	assert_almost_eq(_clearings()[1].w, 1.0, 0.01)
