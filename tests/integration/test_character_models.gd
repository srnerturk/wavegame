extends GutTest
## What the scenes rely on in every character model that comes out of Blender.

const LOOPS: Array[StringName] = [&"idle", &"run"]
const KNIGHT := "knight"
const KNIGHT_ACTIONS: Array[StringName] = [
	&"dash", &"hurt",
	&"dawn_1", &"dawn_2", &"dawn_3", &"spear_1", &"spear_2", &"spear_3",
	&"hammer_1", &"hammer_2", &"hammer_3", &"daggers_1", &"daggers_2", &"daggers_3",
	&"whip_1", &"whip_2", &"whip_3",
	&"dawn_gather", &"spear_gather", &"hammer_gather", &"daggers_gather", &"whip_gather",
	&"ice_wave", &"flame_wave", &"dash_end", &"defeat",
]
const GOLEM := "golem"
const GOLEM_ACTIONS: Array[StringName] = [
	&"attack", &"charge", &"slam", &"roar", &"stunned", &"death"
]
const COMMANDER := "dawnless_commander"
const COMMANDER_ACTIONS: Array[StringName] = [
	&"cut_right", &"cut_left", &"lunge", &"crescent", &"roar", &"kneel", &"rise", &"death"
]
const GRAVEDIGGER := "gravedigger"
const GRAVEDIGGER_ACTIONS: Array[StringName] = [&"slam", &"slash_1", &"slash_2", &"roar", &"hurt", &"death"]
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
	["hollow_armour", 1.75, 6000, 4.8],
	["ram_bearer", 1.91, 7000, 2.6],
	["chain_warden", 1.97, 7000, 2.8],
	["snow_wolf", 0.95, 3000, 0.0],
	["rampart_archer", 1.65, 5000, 3.5],
	["bell_ringer", 1.9, 5000, 0.0],
	["mage", 2.0, 5000, 0.0],
	[GOLEM, 3.3, 9000, 2.5],
	[COMMANDER, 2.77, 9000, 4.2],
	[GRAVEDIGGER, 2.6, 12000, 2.4],
]
## Name, scene and the bone that lands the blow.
const STRIKERS := [
	["goblin", "runner", "hand.R"], ["rat", "swarmling", "head"], ["orc", "shieldbearer", "hand.R"],
	["frostling", "frostling", "hand.R"], ["emberling", "emberling", "hand.R"],
	["frozen_soldier", "frozen_soldier", "hand.R"],
	["hollow_armour", "hollow_armour", "hand.R"],
]

var _scene: Node3D
var _player: AnimationPlayer
var _skeleton: Skeleton3D


func test_has_every_movement(params: Array = use_parameters(MODELS)) -> void:
	_open(params[0])
	for clip in LOOPS:
		assert_eq(_player.get_animation(clip).loop_mode, Animation.LOOP_LINEAR, clip)
	for clip: StringName in {KNIGHT: KNIGHT_ACTIONS, GOLEM: GOLEM_ACTIONS, COMMANDER: COMMANDER_ACTIONS, GRAVEDIGGER: GRAVEDIGGER_ACTIONS}.get(params[0], ENEMY_ACTIONS):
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


## "blade" is the middle of the shovel's iron: the scene warns with a circle where it comes down.
func test_the_gravediggers_shovel_hits_the_ground_ahead_of_him() -> void:
	_open(GRAVEDIGGER)
	_pose(&"slam", 0.58)
	assert_gt(_bone("blade").y, 2.6, "raised over his head")
	_pose(&"slam", 0.7)
	var iron := _bone("blade")
	assert_between(iron.y, 0.0, 0.2)
	assert_almost_eq(Ground.to_plane(iron), Vector2(2.5, 0.0), Vector2(0.25, 0.25))


func test_the_gravediggers_shovel_sweeps_across_the_front(params: Array = use_parameters([[&"slash_1", 0.45, 1.0], [&"slash_2", 0.4, -1.0]])) -> void:
	_open(GRAVEDIGGER)
	var from := _iron_at(params[0], params[1] - 0.12)
	var landed := _iron_at(params[0], params[1])
	assert_gt(from.angle() * params[2], deg_to_rad(30), "it comes from the side")
	assert_lt(absf(landed.angle()), deg_to_rad(12), "it lands ahead")
	assert_gt(landed.length(), 2.2)
	assert_lt(_iron_at(params[0], params[1] + 0.12).angle() * params[2], deg_to_rad(-30), "it goes on to the other side")


func test_the_gravediggers_second_sweep_begins_where_the_first_one_ended() -> void:
	_open(GRAVEDIGGER)
	var end := _iron_at(&"slash_1", _player.get_animation(&"slash_1").length)
	assert_lt(end.distance_to(_iron_at(&"slash_2", 0.0)), 0.05)


## He is not killed: he sits down, and goes on talking from there.
func test_the_beaten_gravedigger_talks_from_where_he_sat_down() -> void:
	_open(GRAVEDIGGER)
	for clip: StringName in [&"talk", &"sit_talk"]:
		assert_eq(_player.get_animation(clip).loop_mode, Animation.LOOP_LINEAR, clip)
	_pose(&"death", _player.get_animation(&"death").length)
	assert_lt(_bone("pelvis").y, 0.45, "sitting")
	assert_lt(_bone("blade").y, 0.25, "the shovel lies on the floor")
	var bones: Array[String] = ["head", "hand.L", "hand.R", "foot.L", "foot.R", "blade"]
	var sat := bones.map(_bone)
	for seconds: float in [0.0, _player.get_animation(&"sit_talk").length]:
		_pose(&"sit_talk", seconds)
		for i in bones.size():
			assert_lt(_bone(bones[i]).distance_to(sat[i]), 0.02, bones[i])


## The rules release the beam at once, so the blade has to cross the front within its flash.
func test_the_blade_sweeps_as_fast_as_the_beam() -> void:
	_open(KNIGHT)
	var dawn := Run.SWORDS[0]
	assert_eq(dawn.sweeps.size(), 9)
	for blow in dawn.sweeps.size():
		var clip := Player.swing_clip(dawn.id, blow)
		var from := _blade_angle(clip, 0.0)
		var to := _blade_angle(clip, BeamEffect.SWEEP_SECONDS + 0.01)
		assert_lt(from * to, 0.0, "%s crosses the front" % clip)
		assert_gt(absf(from) + absf(to), deg_to_rad(110), clip)
		assert_eq(signf(to), dawn.sweeps[blow], clip)


## The rules strike the moment the button is pressed, so no weapon may wind up first.
func test_every_weapon_strikes_at_once() -> void:
	_open(KNIGHT)
	for sword in Run.SWORDS:
		for step in sword.sweeps.size():
			var clip := Player.swing_clip(sword.id, step)
			var hand := "hand.L" if clip == &"daggers_2" else "hand.R"
			var from := _tip(clip, 0.0, hand)
			var to := _tip(clip, BeamEffect.SWEEP_SECONDS + 0.02, hand)
			assert_gt(from.distance_to(to), 0.45, clip)


## Coming back from one blow is winding up for the next: nothing jumps in between.
func test_each_blow_begins_where_the_last_one_ended() -> void:
	_open(KNIGHT)
	for sword in Run.SWORDS:
		for step in sword.sweeps.size():
			var clip := Player.swing_clip(sword.id, step)
			var next := Player.swing_clip(sword.id, (step + 1) % sword.sweeps.size())
			for hand: String in ["hand.R", "hand.L"]:
				var end := _tip(clip, 1.0 / sword.swings_per_second, hand)
				assert_lt(end.distance_to(_tip(next, 0.0, hand)), 0.2, "%s %s" % [clip, hand])


## Backwards it steps back, instead of playing its run in reverse.
func test_the_knight_steps_backwards_without_sliding() -> void:
	_open(KNIGHT)
	assert_eq(_player.get_animation(&"run_back").loop_mode, Animation.LOOP_LINEAR)
	assert_eq(_player.get_animation(&"run_back").length, _player.get_animation(&"run").length, "they blend in step")
	var fastest := 0.0
	var step := 1.0 / 60.0
	for i in 23:
		_pose(&"run_back", step * i)
		var foot := _bone("foot.L")
		_pose(&"run_back", step * (i + 1))
		if foot.y < 0.13:
			fastest = maxf(fastest, (_bone("foot.L").x - foot.x) / step)
	assert_almost_eq(fastest, 6.0, 1.2)


## Without another blow the knight goes back to resting.
func test_a_swing_ends_at_rest() -> void:
	_open(KNIGHT)
	_pose(&"idle", 0.0)
	var rest := _bone("hand.R")
	for sword in Run.SWORDS:
		for step in sword.sweeps.size():
			var clip := Player.swing_clip(sword.id, step)
			_pose(clip, _player.get_animation(clip).length)
			assert_lt(_bone("hand.R").distance_to(rest), 0.05, clip)


## Time runs slow while a special gathers, so the knight has only a few frames of game time for it.
func test_a_special_is_gathered_when_it_breaks_loose() -> void:
	_open(KNIGHT)
	var gathered := Run.SPECIAL_WINDUP_SECONDS * Run.SPECIAL_TIME_SCALE
	for sword in Run.SWORDS:
		var clip := Player.gather_clip(sword.id)
		var last_blow := Player.swing_clip(sword.id, sword.sweeps.size() - 1)
		for hand: String in ["hand.R", "hand.L"]:
			assert_lt(_tip(clip, gathered, hand).distance_to(_tip(last_blow, 0.0, hand)), 0.3, "%s %s" % [clip, hand])
		assert_gt(_tip(clip, 0.0, "hand.R").distance_to(_tip(clip, gathered, "hand.R")), 0.4, clip)


## The spell leaves at once, so the free hand has to be out within a few frames.
func test_the_free_hand_casts_at_once() -> void:
	_open(KNIGHT)
	_pose(Spell.FLAME_WAVE, 0.08)
	assert_gt(_bone("hand.L").x, 0.45, "ahead of the body")
	_pose(Spell.ICE_WAVE, 0.0)
	var raised := _bone("hand.L").y
	_pose(Spell.ICE_WAVE, 0.08)
	assert_lt(_bone("hand.L").y, raised - 0.5, "down to the floor")


func test_a_beaten_knight_ends_on_its_knees() -> void:
	_open(KNIGHT)
	_pose(&"defeat", _player.get_animation(&"defeat").length)
	for knee: String in ["shin.L", "shin.R"]:
		assert_between(_bone(knee).y, 0.05, 0.17, knee)
	assert_lt(_bone("pelvis").y, 0.45)


func test_a_dash_is_left_from_where_it_ended() -> void:
	_open(KNIGHT)
	_pose(&"dash", Dash.ACTIVE_SECONDS)
	var low := _bone("head")
	_pose(&"dash_end", 0.0)
	assert_lt(_bone("head").distance_to(low), 0.05)


func test_the_resting_knight_looks_at_its_sword_with_both_feet_planted() -> void:
	_open(KNIGHT)
	_pose(&"idle", 0.0)
	var hand := _bone("hand.R")
	var feet := {"foot.L": _bone("foot.L"), "foot.R": _bone("foot.R")}
	var highest := 0.0
	for tenth in int(_player.get_animation(&"idle").length * 10.0):
		_pose(&"idle", tenth / 10.0)
		highest = maxf(highest, _bone("hand.R").y - hand.y)
		for foot: String in feet:
			assert_lt(_bone(foot).distance_to(feet[foot]), 0.03, "%s at %.1f" % [foot, tenth / 10.0])
	assert_gt(highest, 0.12)


func _open(model: String) -> void:
	_scene = (load("res://content/models/%s.glb" % model) as PackedScene).instantiate()
	add_child_autofree(_scene)
	_player = _scene.find_child("AnimationPlayer", true, false)
	_skeleton = _scene.find_child("Skeleton3D", true, false)


func _iron_at(clip: StringName, seconds: float) -> Vector2:
	_pose(clip, seconds)
	return Ground.to_plane(_bone("blade"))


func _reach_at(bone: String, seconds: float) -> float:
	_pose(&"attack", seconds)
	return _bone(bone).x


func _foot_at(seconds: float) -> float:
	_pose(&"run", seconds)
	return _bone("foot.L").x


func _blade_angle(clip: StringName, seconds: float) -> float:
	return Ground.to_plane(_tip(clip, seconds, "hand.R")).angle()


## The end of a blade one long.
func _tip(clip: StringName, seconds: float, hand: String) -> Vector3:
	_pose(clip, seconds)
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(_skeleton.find_bone(hand)) * Vector3.UP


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


## A step has to be seen from far above: the feet change places between the blows.
func test_the_knight_steps_into_its_blows() -> void:
	_open(KNIGHT)
	var dawn := Run.SWORDS[0]
	for blow in dawn.sweeps.size():
		var clip := Player.swing_clip(dawn.id, blow)
		_pose(clip, 0.0)
		var before := [_bone("foot.L"), _bone("foot.R")]
		var moved := 0.0
		for moment: float in [0.05, 0.1, 0.15]:
			_pose(clip, moment)
			moved = maxf(moved, maxf(before[0].distance_to(_bone("foot.L")), before[1].distance_to(_bone("foot.R"))))
		assert_gt(moved, 0.25, clip)


func test_every_weapon_strikes_out_of_a_dash_at_once() -> void:
	_open(KNIGHT)
	for sword in Run.SWORDS:
		assert_eq(sword.sweeps.size(), 9)
		assert_eq(sword.slopes.size(), 9)
		assert_true(_player.has_animation(Player.throw_clip(sword.id)), sword.id)
		var clip := Player.dash_clip(sword.id)
		var from := _tip(clip, 0.0, "hand.R")
		assert_gt(from.distance_to(_tip(clip, 0.08, "hand.R")), 0.45, clip)


func test_the_light_leaves_the_blade_ahead() -> void:
	_open(KNIGHT)
	var clip := Player.throw_clip(&"dawn")
	assert_lt(_blade_angle(clip, 0.0) * _blade_angle(clip, 0.08), 0.0)
