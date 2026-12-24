extends GutTest
## Hazards tell when something about them changes.

const Phase := HazardCycle.Phase


func _add_spikes(head_start: float = 0.0) -> Spikes:
	var spikes: Spikes = load("res://game/hazards/spikes.tscn").instantiate()
	spikes.closed_seconds = 0.05
	spikes.warning_seconds = 0.05
	spikes.open_seconds = 0.05
	spikes.head_start_seconds = head_start
	watch_signals(spikes)
	add_child_autofree(spikes)
	return spikes


func test_a_trap_tells_every_phase_it_enters() -> void:
	var spikes := _add_spikes()
	await wait_physics_frames(8)
	assert_signal_emitted_with_parameters(spikes, "phase_changed", [Phase.WARNING], 0)
	assert_signal_emitted_with_parameters(spikes, "phase_changed", [Phase.OPEN], 1)


func test_a_trap_with_a_head_start_can_be_asked_for_its_phase() -> void:
	var spikes := _add_spikes(0.06)
	assert_eq(spikes.phase, Phase.WARNING)
	assert_signal_not_emitted(spikes, "phase_changed")


func test_a_trap_calms_down_for_good() -> void:
	var spikes := _add_spikes()
	spikes.shut_down()
	await wait_physics_frames(8)
	assert_signal_emit_count(spikes, "calmed", 1)
	assert_signal_not_emitted(spikes, "phase_changed")


func test_a_circle_of_embers_catches_fire_once() -> void:
	var prey: Node3D = autofree(Node3D.new())
	add_child(prey)
	prey.position.x = 50.0
	var patch: FirePatch = load("res://game/enemies/fire_patch.tscn").instantiate()
	patch.prey = prey
	watch_signals(patch)
	add_child_autofree(patch)
	await wait_physics_frames(5)
	assert_signal_not_emitted(patch, "ignited")
	await wait_seconds(FirePatch.WARNING_SECONDS + 0.2)
	assert_signal_emit_count(patch, "ignited", 1)
