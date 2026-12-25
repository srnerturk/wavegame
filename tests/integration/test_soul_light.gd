extends GutTest
## The light of a slain enemy flies to a candle.


func test_it_arrives_once_and_is_gone() -> void:
	var arrivals := [0]
	var light := SoulLight.create(Vector3(3.0, 2.0, -4.0), func() -> void: arrivals[0] += 1)
	add_child_autofree(light)
	assert_eq(arrivals[0], 0)
	await wait_seconds(SoulLight.SECONDS + 0.2)
	assert_eq(arrivals[0], 1)
	assert_almost_eq(light.global_position, Vector3(3.0, 2.0, -4.0), Vector3.ONE * 0.05)
	await wait_seconds(SoulLight.FADE_SECONDS + 0.2)
	assert_false(is_instance_valid(light))
