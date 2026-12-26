class_name CharacterModel
extends Node3D
## The body of a character. Scenes say what it does; how that looks stays in here.
## Loops come from the movement, every other clip of the model is an action that plays once.

const IDLE := &"idle"
const RUN := &"run"
## Not every body has one. The others run in reverse.
const RUN_BACK := &"run_back"
const REST := &"rest"
## Not every body has one. The others run in the empty air.
const FALL := &"fall"
const ACTION_FADE_IN_SECONDS := 0.02
const ACTION_FADE_OUT_SECONDS := 0.1
## How quickly the body falls in and out of a run.
const GAIT_CHANGES_PER_SECOND := 9.0
## Short enough to read as a blow and not as a change of colour.
const FLASH_SECONDS := 0.12
const HOLLOW := preload("res://game/characters/hollow.tres")
const RIGHT_HAND := "hand.R"
const LEFT_HAND := "hand.L"
## From the wrist to the middle of the fist.
const GRIP := Transform3D(Basis.IDENTITY, Vector3(0.0, 0.035, 0.0))

@export var model: PackedScene
## These actions take over the whole body. The others leave the legs and the cape running.
@export var whole_body_actions: Array[StringName] = [&"dash"]
## Flows from one action into the next, and steps into its actions while it stands.
@export var is_fluid := false
## How many times as fast it steps, for clips made with short steps.
@export var stride_rate := 1.0
## Carried from the start, like a shield.
@export var in_left_hand: PackedScene

## How red the whole body glows because it is about to strike, everything it carries included.
var menace := 0.0:
	set(value):
		if value != menace:
			var was_warning := menace > 0.0
			menace = value
			_set_on_meshes(&"menace", menace)
			if was_warning != (menace > 0.0):
				BodyTint.warn(self, menace > 0.0)

var _skeleton: Skeleton3D
var _tree := AnimationTree.new()
var _clips: AnimationPlayer
var _hips := HipsTurn.new()
var _carry := PoseCarry.new()
var _hands: Dictionary[String, BoneAttachment3D] = {}
var _actions: Array[StringName] = []
var _wanted_gait := 0.0
var _gait := 0.0
var _wanted_retreat := 0.0
var _retreat := 0.0
var _has_back_steps := false
## The actions that leave the legs alone while it runs.
var _upper_body_actions: Array[AnimationNodeOneShot] = []
var _is_running := true
## A blow keeps the legs that long, even in the middle of a run.
var _busy_legs_seconds := 0.0


func _ready() -> void:
	var body := model.instantiate()
	add_child(body)
	_skeleton = body.find_child("Skeleton3D", true, false)
	ToonLook.dress(body)
	_skeleton.add_child(_carry)
	_skeleton.add_child(_hips)
	if is_fluid:
		_skeleton.add_child(LooseParts.new())
	for hand: String in [LEFT_HAND, RIGHT_HAND]:
		_hands[hand] = BoneAttachment3D.new()
		_hands[hand].bone_name = hand
		_skeleton.add_child(_hands[hand])
	if in_left_hand:
		hold(in_left_hand, LEFT_HAND)
	_clips = body.find_child("AnimationPlayer", true, false)
	_build_tree(body, _clips)


func _process(delta: float) -> void:
	_busy_legs_seconds = maxf(0.0, _busy_legs_seconds - delta)
	_gait = move_toward(_gait, _wanted_gait, GAIT_CHANGES_PER_SECOND * delta)
	_tree.set("parameters/gait/blend_amount", _gait)
	if _has_back_steps:
		_retreat = move_toward(_retreat, _wanted_retreat, GAIT_CHANGES_PER_SECOND * delta)
		_tree.set("parameters/retreat/blend_amount", _retreat)


## What it does while it stands and nothing else is asked of it.
func rest_in(loop: StringName) -> void:
	((_tree.tree_root as AnimationNodeBlendTree).get_node(IDLE) as AnimationNodeAnimation).animation = loop


## Stands and runs the way one does with this weapon, as far as there are clips for it.
func move_in_style(style: StringName) -> void:
	for gait: StringName in [IDLE, RUN, RUN_BACK]:
		var node := (_tree.tree_root as AnimationNodeBlendTree).get_node(gait) as AnimationNodeAnimation
		node.animation = in_style(style, gait)


## The clip of that style, or the usual one.
func in_style(style: StringName, clip: StringName) -> StringName:
	var own := StringName("%s_%s" % [style, clip])
	return own if knows(own) else clip


func knows(clip: StringName) -> bool:
	return _clips.has_animation(clip)


## The movement as the body sees it: x is ahead, y is to its right, full speed is 1 long.
func move(movement: Vector2) -> void:
	var stride := Stride.towards(movement)
	_hips.wanted = stride.turn
	_wanted_gait = minf(1.0, absf(stride.pace))
	if stride.pace != 0.0:
		_wanted_retreat = 1.0 if stride.pace < 0.0 else 0.0
		_tree.set("parameters/pace/scale", (absf(stride.pace) if _has_back_steps else stride.pace) * stride_rate)
	if is_fluid:
		_give_legs_to_run(stride.pace != 0.0 and _busy_legs_seconds == 0.0)


## Rows with its arms and legs where no floor is.
func fall() -> void:
	if _clips.has_animation(FALL):
		rest_in(FALL)
		move(Vector2.ZERO)
	else:
		move(Vector2.RIGHT)


## Plays an action from its first frame, cutting off the one before. It may take the legs away from a run
## for a moment. With another pace it goes that many times as fast.
func play(action: StringName, legs_seconds := 0.0, pace := 1.0) -> void:
	if _actions.has(action):
		_set_pace(action, pace)
	_busy_legs_seconds = legs_seconds
	if is_fluid:
		_carry.begin()
		_begin_rest()
		_give_legs_to_run(_wanted_gait > 0.0 and legs_seconds == 0.0)
	for other in _actions:
		var request := AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT
		if other == action:
			request = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
		_tree.set("parameters/%s/request" % other, request)


func _set_pace(action: StringName, pace: float) -> void:
	var clip := (_tree.tree_root as AnimationNodeBlendTree).get_node(action + "_clip") as AnimationNodeAnimation
	if pace == 1.0 and not clip.use_custom_timeline:
		return
	clip.use_custom_timeline = pace != 1.0
	clip.stretch_time_scale = true
	clip.timeline_length = _clips.get_animation(action).length / pace


## Nothing comes after it: the body stays the way it ends.
func play_last(action: StringName) -> void:
	play(action)
	var seconds := _clips.get_animation(action).length - ACTION_FADE_OUT_SECONDS
	create_tween().tween_callback(hold_still.bind(true)).set_delay(seconds)


func is_playing(action: StringName) -> bool:
	return _tree.get("parameters/%s/active" % action)


## Stops in the middle of whatever it is doing, and goes on from there.
func hold_still(is_held: bool) -> void:
	_tree.process_mode = Node.PROCESS_MODE_DISABLED if is_held else Node.PROCESS_MODE_INHERIT


## The body as it stands now, with all it carries, but without anything that would move it.
func copy_pose() -> Skeleton3D:
	var copy: Skeleton3D = _skeleton.duplicate(0)
	for modifier in copy.find_children("*", "SkeletonModifier3D", true, false):
		modifier.free()
	# A chain hangs in the world and not from the pose.
	for chain in copy.find_children("*", "MultiMeshInstance3D", true, false):
		chain.free()
	return copy


func pose_transform() -> Transform3D:
	return _skeleton.global_transform


## A golden edge all around, everything it carries included.
func gild() -> void:
	_set_on_meshes(&"gilded", 1.0)


## Skin and cloth from cold to warm, and steel from dark to bright, each from -1 to 1.
func vary(skin_tone: float, steel_tone: float) -> void:
	_set_on_meshes(&"skin_tone", skin_tone)
	_set_on_meshes(&"steel_tone", steel_tone)


## How tall the model itself is, whatever it carries.
func height() -> float:
	var skin: MeshInstance3D = _skeleton.find_children("*", "MeshInstance3D", false, false)[0]
	return skin.get_aabb().end.y


## Lights up as if struck, everything it carries included.
func flash() -> void:
	create_tween().tween_method(_set_flash, Preferences.flash_share, 0.0, FLASH_SECONDS)
	_set_flash(Preferences.flash_share)


## A pale edge around the whole body, from 0 to 1.
func stand_out(share: float) -> void:
	_set_on_meshes(&"presence", share)


## Whether water shows it.
func show_reflection(is_shown: bool) -> void:
	_set_on_meshes(&"reflected", 1.0 if is_shown else 0.0)


## One can look through it, everything it carries included.
func turn_hollow(is_hollow: bool) -> void:
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = HOLLOW if is_hollow else null


## Puts something in a hand, instead of what was there.
func hold(thing: PackedScene, hand: String = RIGHT_HAND) -> Node3D:
	drop(hand)
	var held: Node3D = thing.instantiate()
	ToonLook.dress(held)
	held.transform = GRIP
	_hands[hand].add_child(held)
	return held


## Hangs something on any bone, for as long as the body lasts.
func carry(thing: Node3D, bone: StringName) -> void:
	var holder := BoneAttachment3D.new()
	holder.bone_name = bone
	_skeleton.add_child(holder)
	holder.add_child(thing)


func drop(hand: String) -> void:
	for held in _hands[hand].get_children():
		held.queue_free()


## Where a hand is now.
func hand_place(hand: String) -> Vector3:
	return _hands[hand].global_position


func _give_legs_to_run(is_running: bool) -> void:
	if is_running == _is_running:
		return
	_is_running = is_running
	_carry.begin()
	if not is_running:
		_begin_rest()
	for action in _upper_body_actions:
		action.filter_enabled = is_running


## What it does out of boredom waits until it has rested for a while.
func _begin_rest() -> void:
	_tree.set("parameters/%s/seek_request" % REST, 0.0)


func _set_flash(brightness: float) -> void:
	_set_on_meshes(&"flash", brightness)


func _set_on_meshes(parameter: StringName, value: float) -> void:
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		mesh.set_instance_shader_parameter(parameter, value)


## idle and run are blended by speed; each action is then laid over the result.
func _build_tree(body: Node, player: AnimationPlayer) -> void:
	var blend := AnimationNodeBlendTree.new()
	blend.add_node(IDLE, _clip(IDLE))
	blend.add_node(REST, AnimationNodeTimeSeek.new())
	blend.add_node(RUN, _clip(RUN))
	blend.add_node(&"pace", AnimationNodeTimeScale.new())
	blend.add_node(&"gait", AnimationNodeBlend2.new())
	_has_back_steps = player.has_animation(RUN_BACK)
	if _has_back_steps:
		blend.add_node(RUN_BACK, _clip(RUN_BACK))
		blend.add_node(&"retreat", AnimationNodeBlend2.new())
		blend.connect_node(&"retreat", 0, RUN)
		blend.connect_node(&"retreat", 1, RUN_BACK)
	blend.connect_node(&"pace", 0, &"retreat" if _has_back_steps else RUN)
	blend.connect_node(REST, 0, IDLE)
	blend.connect_node(&"gait", 0, REST)
	blend.connect_node(&"gait", 1, &"pace")
	var last := &"gait"
	for clip in player.get_animation_list():
		if player.get_animation(clip).loop_mode != Animation.LOOP_NONE:
			continue
		_actions.append(clip)
		blend.add_node(clip + "_clip", _clip(clip))
		blend.add_node(clip, _overlay(clip, player))
		blend.connect_node(clip, 0, last)
		blend.connect_node(clip, 1, clip + "_clip")
		last = clip
	blend.connect_node(&"output", 0, last)
	_tree.tree_root = blend
	body.add_child(_tree)
	_tree.anim_player = _tree.get_path_to(player)
	_tree.active = true


func _clip(clip: StringName) -> AnimationNodeAnimation:
	var node := AnimationNodeAnimation.new()
	node.animation = clip
	return node


func _overlay(action: StringName, player: AnimationPlayer) -> AnimationNodeOneShot:
	var node := AnimationNodeOneShot.new()
	node.fadein_time = ACTION_FADE_IN_SECONDS
	node.fadeout_time = ACTION_FADE_OUT_SECONDS
	if whole_body_actions.has(action):
		return node
	node.filter_enabled = true
	_upper_body_actions.append(node)
	var animation := player.get_animation(action)
	for track in animation.get_track_count():
		var path := animation.track_get_path(track)
		if _belongs_to_upper_body(path.get_concatenated_subnames()):
			node.set_filter_path(path, true)
	return node


## The root is part of it, so that an action can spin the whole body.
func _belongs_to_upper_body(bone: String) -> bool:
	if bone == "root":
		return true
	if bone.begins_with("cape"):
		return false
	var index := _skeleton.find_bone(bone)
	while index >= 0:
		if _skeleton.get_bone_name(index) == "spine":
			return true
		index = _skeleton.get_bone_parent(index)
	return false
