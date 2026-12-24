extends GutTest
## Everything else steps back while a special attack is heard.

var ducker: Ducker


func before_each() -> void:
	ducker = Ducker.new()
	add_child(ducker)


func after_each() -> void:
	if is_instance_valid(ducker):
		ducker.free()


func _change_db(channel: StringName) -> float:
	var effect: AudioEffectAmplify = AudioServer.get_bus_effect(AudioServer.get_bus_index(channel), 0)
	return effect.volume_db


func test_music_and_ambience_step_back_further_than_the_sword() -> void:
	ducker.duck()
	await wait_seconds(0.2)
	assert_almost_eq(_change_db(&"Music"), -9.0, 0.01)
	assert_almost_eq(_change_db(&"Ambience"), -9.0, 0.01)
	assert_almost_eq(_change_db(&"Action"), -4.0, 0.01)


func test_danger_never_steps_back() -> void:
	assert_does_not_have(Ducker.DEPTHS_DB, &"Danger")


func test_the_volumes_the_player_chose_are_left_alone() -> void:
	var music := AudioServer.get_bus_index(&"Music")
	var chosen := AudioServer.get_bus_volume_db(music)
	ducker.duck()
	await wait_seconds(0.2)
	assert_eq(AudioServer.get_bus_volume_db(music), chosen)


func test_everything_comes_back_in_real_time() -> void:
	ducker.duck()
	await wait_seconds(0.2)
	Engine.time_scale = 0.05
	ducker.restore()
	var is_back: bool = await wait_until(
		func() -> bool: return is_zero_approx(_change_db(&"Music")), 0.05)
	Engine.time_scale = 1.0
	assert_true(is_back)


func test_a_scene_that_ends_midway_leaves_nothing_quiet() -> void:
	ducker.duck()
	await wait_seconds(0.2)
	ducker.free()
	assert_eq(_change_db(&"Music"), 0.0)
