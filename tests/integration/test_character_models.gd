extends GutTest
## What the scenes rely on in every character model that comes out of Blender.

const LOOPS: Array[StringName] = [&"idle", &"run"]
const KNIGHT := "knight"
const KNIGHT_ACTIONS: Array[StringName] = [
	&"dash", &"slash_left", &"slash_right", &"finisher", &"hurt"
]
const GOLEM := "golem"
const GOLEM_ACTIONS: Array[StringName] = [
	&"attack", &"charge", &"slam", &"roar", &"stunned", &"death"
]
const COMMANDER := "dawnless_commander"
const COMMANDER_ACTIONS: Array[StringName] = [
	&"cut_right", &"cut_left", &"lunge", &"crescent", &"roar", &"kneel", &"rise", &"death"
]
const ENEMY_ACTIONS: Array[StringName] = [&"attack", &"hurt"]
## Name, height, most triangles, running speed. No speed means its feet are hidden or paws.
const MODELS := [
	[KNIGHT, 1.8, 12000, 6.0],
	["goblin", 1.3, 5000, 4.0],
	["rat", 0.6, 1500, 0.0],
	["skeleton", 1.65, 5000, 3.5],
	["powder_goblin", 1.4, 5000, 3.6],
	["frostling", 1.55, 5000, 4.0],
	["emberling", 1.4, 5000, 4.0],
	["orc", 1.75, 5000, 3.0],
	["frozen_soldier", 1.75, 6000, 3.6],
	["snow_wolf", 0.95, 3000, 0.0],
	["rampart_archer", 1.65, 5000, 3.5],
	["bell_ringer", 1.9, 5000, 0.0],
	["mage", 2.0, 5000, 0.0],
	[GOLEM, 3.3, 9000, 2.5],
	[COMMANDER, 2.77, 9000, 4.2],
]
## Name, scene and the bone that lands the blow.
const STRIKERS := [
	["goblin", "runner", "hand.R"], ["rat", "swarmling", "head"], ["orc", "shieldbearer", "hand.R"],
	["frostling", "frostling", "hand.R"], ["emberling", "emberling", "hand.R"],
	["frozen_soldier", "frozen_soldier", "hand.R"],
]

var _scene: Node3D
var _player: AnimationPlayer
var _skeleton: Skeleton3D


func test_has_every_movement(params: Array = use_parameters(MODELS)) -> void:
	_open(params[0])
	for clip in LOOPS:
		assert_eq(_player.get_animation(clip).loop_mode, Animation.LOOP_LINEAR, clip)
	for clip: StringName in {KNIGHT: KNIGHT_ACTIONS, GOLEM: GOLEM_ACTIONS, COMMANDER: COMMANDER_ACTIONS}.get(params[0], ENEMY_ACTIONS):
		assert_eq(_player.get_animation(clip).loop_mode, Animation.LOOP_NONE, clip)


func test_stands_on_the_floor_at_the_right_height(params: Array = use_parameters(MODELS)) -> void:
	_open(params[0])
	var box := _bounds()
	assert_almost_eq(box.position.y, 0.0, 0.04)
	assert_almost_eq(box.end.y, params[1], 0.15)


func test_looks_ahead(params: Array = use_parameters(MODELS)) -> void:
	_open(params[0])
	assert_gt(_bone("toe.R").x, _bone("foot.R").x + 0.02)
	assert_gt(_bone("toe.R").z, 0.02, "its right is on the right")


func test_stays_within_the_triangle_budget(params: Array = use_parameters(MODELS)) -> void:
	_open(params[0])
	var triangles := 0
	for mesh in _meshes():
		for i in mesh.mesh.get_surface_count():
			triangles += mesh.mesh.surface_get_array_index_len(i) / 3
	assert_between(triangles, 500, params[2])


## A planted foot moves back exactly as fast as the body moves on.
func test_feet_do_not_slide_while_running(params: Array = use_parameters(MODELS)) -> void:
	_open(params[0])
	if params[3] == 0.0:
		pass_test("its feet do not show")
		return
	var step := 1.0 / 60.0
	for i in range(1, 4):
		var speed := (_foot_at(step * i) - _foot_at(step * (i + 1))) / step
		assert_almost_eq(speed, params[3], 0.7)


## The warning ends when the rules strike, so that is when the blow has to land.
func test_the_blow_lands_when_its_warning_ends(params: Array = use_parameters(STRIKERS)) -> void:
	_open(params[0])
	var charger: Charger = load("res://game/enemies/%s.tscn" % params[1]).instantiate()
	var windup := charger.windup_seconds
	charger.free()
	var before := _reach_at(params[2], windup - 0.12)
	var landed := _reach_at(params[2], windup)
	assert_gt(landed, before + 0.1, "it lunges at the end of the warning")
	assert_gt(landed, _reach_at(params[2], _player.get_animation(&"attack").length) + 0.05)


## The giant's fist comes down in the middle of its circle.
func test_the_giant_fist_lands_in_its_circle() -> void:
	_open(GOLEM)
	_pose(&"attack", FistAttack.WINDUP_SECONDS)
	var fist := _bone("hand.R")
	assert_lt(fist.y, 0.8)
	assert_almost_eq(Ground.to_plane(fist), Vector2(FistAttack.AHEAD, 0.0), Vector2(0.5, 0.5))


## His blade comes down when the circle under it is full.
func test_the_commander_cuts_when_the_warning_ends() -> void:
	_open(COMMANDER)
	for i in DuelAttack.CLIPS.size():
		var lands := DuelAttack.LANDS_AT[i]
		_pose(DuelAttack.CLIPS[i], lands - 0.12)
		var before := _bone("hand.R")
		_pose(DuelAttack.CLIPS[i], lands)
		assert_gt(before.distance_to(_bone("hand.R")), 0.2, DuelAttack.CLIPS[i])


## The rules release the beam at once, so the blade has to cross the front within its flash.
func test_the_blade_sweeps_as_fast_as_the_beam() -> void:
	_open(KNIGHT)
	for clip: StringName in [&"slash_left", &"slash_right", &"finisher"]:
		var from := _blade_angle(clip, 0.0)
		var to := _blade_angle(clip, BeamEffect.SWEEP_SECONDS + 0.01)
		assert_lt(from * to, 0.0, "%s crosses the front" % clip)
		assert_gt(absf(from) + absf(to), deg_to_rad(110), clip)
		assert_eq(signf(to), 1.0 if clip == &"slash_right" else -1.0, clip)


func _open(model: String) -> void:
	_scene = (load("res://content/models/%s.glb" % model) as PackedScene).instantiate()
	add_child_autofree(_scene)
	_player = _scene.find_child("AnimationPlayer", true, false)
	_skeleton = _scene.find_child("Skeleton3D", true, false)


func _reach_at(bone: String, seconds: float) -> float:
	_pose(&"attack", seconds)
	return _bone(bone).x


func _foot_at(seconds: float) -> float:
	_pose(&"run", seconds)
	return _bone("foot.L").x


func _blade_angle(clip: StringName, seconds: float) -> float:
	_pose(clip, seconds)
	var pose := _skeleton.global_transform * _skeleton.get_bone_global_pose(_skeleton.find_bone("hand.R"))
	var tip := pose * Vector3(0, 1, 0)
	return Ground.to_plane(tip).angle()


func _pose(clip: StringName, seconds: float) -> void:
	_player.play(clip)
	_player.seek(seconds, true)


func _bone(bone: String) -> Vector3:
	return (_skeleton.global_transform * _skeleton.get_bone_global_pose(_skeleton.find_bone(bone))).origin


func _bounds() -> AABB:
	var box := AABB()
	for mesh in _meshes():
		var part := mesh.global_transform * mesh.mesh.get_aabb()
		box = part if box.size == Vector3.ZERO else box.merge(part)
	return box


func _meshes() -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	found.assign(_scene.find_children("*", "MeshInstance3D", true, false))
	return found
