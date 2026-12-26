class_name Player
extends CharacterBody3D
## Turns input into movement, aim and slash intent. The arena decides what a slash does.

signal slash_requested
## Fresh when the button was pressed just now, and not only held.
signal throw_requested(is_fresh: bool)
## Down on the ground again after a leap.
signal landed
signal special_requested
## One step of a dash, on the ground plane.
signal dashed(from: Vector2, to: Vector2)
signal dash_started(direction: Vector2)

const SPEED := 6.0
const DASH_SPEED := 20.0
const INVULNERABLE_SECONDS := 1.0
## A click this long before the sword recovers still counts.
const SLASH_BUFFER_SECONDS := 0.15
const BLINK_SECONDS := 0.1
## How long the blade leaves light in the air.
const GLOWING_SECONDS := 0.2
const DASH_SWEEP := -1.0
const RECALL := &"spear_catch"
const LANDING := &"hammer_land"
## The legs stay under the weight of a landing this long.
const LANDED_SECONDS := 0.3
## How far a blow carries the knight, and the last one of a series or one out of a dash.
const STEP_AHEAD := 0.35
## How far a shot throws the body back, for the eye only.
const RECOIL := 0.14
const LEAP_AHEAD := 0.8
const CHARGED_LIGHT := SpecialEffect.GOLD
const OVERFLOW_REACH := 0.7
const OVERFLOW_HEIGHT := 1.5
const CHARGED_ENERGY := 4.0
## The second render layer. The sword's own light leaves it out, or the armour would burn white.
const KNIGHT_LAYER := 2
const BODY_RADIUS := 0.4
const UPRIGHT_SECONDS := 0.2
## Who points at an enemy points at its body and not at the floor under it.
const CHEST_HEIGHT := 0.7
## After a blow it looks there this long before it turns back to where it runs.
const TURNED_SECONDS := 0.4

var aim := Vector2.RIGHT:
	set(value):
		aim = value
		_aim_arc.point(value)
## Where the body turns to.
var look := Vector2.RIGHT
## True while a special attack plays out.
var is_protected := false
## True while it holds a light that stands there: it neither moves nor aims.
var is_held_still := false
## The ground it walks on.
var relief: Relief:
	get:
		return _footing.relief
	set(value):
		_footing.relief = value
		if _lash:
			_lash.relief = value
## The sword shines while a mighty blow waits in it.
var is_charged := false:
	set(value):
		is_charged = value
		_sword_light.light_color = CHARGED_LIGHT if value else _calm_light
		_sword_light.light_energy = CHARGED_ENERGY if value else _calm_energy

## How much of its own light the knight needs, from 0 to 1. In the dark it also stands out from the crowd.
var lantern := 0.0:
	set(value):
		lantern = value
		var shown := 1.0 if is_overflowing else value
		_lantern.light_energy = _lantern_energy * shown
		_body.stand_out(shown)

## Its helmet has cracked, and the light of the sun comes out of it.
var is_overflowing := false:
	set(value):
		if value and not is_overflowing:
			_lantern.light_color = CHARGED_LIGHT
			var motes := LightDust.create_around(OVERFLOW_REACH, CHARGED_LIGHT)
			motes.position.y = OVERFLOW_HEIGHT
			add_child(motes)
		is_overflowing = value
		lantern = lantern

## How far the dash has returned.
var dash_ratio: float:
	get:
		return _dash.ratio

var _dash := Dash.new()
## How it glides over ice.
var _drift := Vector2.ZERO
var _dash_direction := Vector2.ZERO
var _invulnerable_seconds := 0.0
var _slash_buffer_seconds := 0.0
var _turned_seconds := 0.0
var _aims_with_mouse := true
var _sword: SwordResource
## Only the whip has one.
var _lash: ChainLash
var _sway := BodySway.new()
var _lunge := Lunge.new()
var _leap := Leap.new()
var _movement := Vector2.ZERO
## Which of the weapon's series is under way.
var _series := -1
var _trail := BladeTrail.new()
var _aim_arc := AimArc.create()

@onready var _body: CharacterModel = $Body
@onready var _loading_hand := LoadingHand.create(_body)
@onready var _footing := Footing.new(self, $Shape)
@onready var _lantern: OmniLight3D = $Lantern
@onready var _lantern_energy := _lantern.light_energy
@onready var _sword_light: OmniLight3D = $SwordLight
@onready var _calm_light := _sword_light.light_color
@onready var _calm_energy := _sword_light.light_energy


func _ready() -> void:
	add_child(ContactShadow.create(BODY_RADIUS))
	add_child(_aim_arc)
	add_child(_trail)
	add_child(_loading_hand)
	Pointer.is_aiming = true
	for mesh: MeshInstance3D in _body.find_children("*", "MeshInstance3D", true, false):
		mesh.layers = KNIGHT_LAYER


func _exit_tree() -> void:
	Pointer.is_aiming = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_aims_with_mouse = true
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
		_aims_with_mouse = false


func _physics_process(delta: float) -> void:
	_tick_dash(delta)
	_invulnerable_seconds = maxf(0.0, _invulnerable_seconds - delta)
	var movement := Vector2.ZERO if is_held_still else _read_movement()
	_movement = movement
	if not is_held_still:
		_update_aim(movement)
	_look(movement, delta)
	if not (_leap.is_active or is_held_still):
		_update_dash(movement)
	_move(movement, delta)
	_sway.tick(delta, Ground.to_plane(velocity), look.angle())
	if not (_leap.is_active or is_held_still):
		_update_actions(delta)
	_body.transform = Transform3D(_sway.basis(), Ground.to_world(_sway.behind, _leap.height))
	_body.visible = fmod(_invulnerable_seconds, BLINK_SECONDS * 2.0) <= BLINK_SECONDS


func _update_actions(delta: float) -> void:
	_update_slash(delta)
	if Input.is_action_pressed("throw") and not _dash.is_active:
		throw_requested.emit(Input.is_action_just_pressed("throw"))
	if Input.is_action_just_pressed("special"):
		special_requested.emit()


## Holds the player still while a screen or a fade is in the way.
func set_active(is_active: bool) -> void:
	set_physics_process(is_active)
	_leap = Leap.new()
	_aim_arc.visible = is_active
	Pointer.is_aiming = is_active
	_body.move(Vector2.ZERO)
	_slash_buffer_seconds = 0.0
	_body.show()


func equip(sword: SwordResource) -> void:
	_sword = sword
	_series = -1
	_loading_hand.stop()
	_body.move_in_style(sword.id)
	var held := _body.hold(sword.carried_model())
	_lash = held.get_node_or_null("Lash")
	_trail.follow(held)
	if _lash:
		_lash.relief = relief
	if sword.second_model:
		_body.hold(sword.second_model, CharacterModel.LEFT_HAND)
	else:
		_body.drop(CharacterModel.LEFT_HAND)


func sword_place() -> Vector3:
	return _sword_light.global_position


func copy_pose() -> Skeleton3D:
	return _body.copy_pose()


func pose_transform() -> Transform3D:
	return _body.pose_transform()


func set_dash_cooldown(seconds: float) -> void:
	_dash.cooldown_seconds = seconds


func give_dash_back() -> void:
	_dash.give_back()


## The wind or a chain takes the knight along. Returns whether it holds: a dash or a leap is faster.
func drag_along(step: Vector2) -> bool:
	if _dash.is_active or _leap.is_active:
		return false
	var hit := move_and_collide(Ground.to_world(step))
	if hit:
		var along := hit.get_remainder().slide(hit.get_normal())
		move_and_collide(Vector3(along.x, 0.0, along.z))
	return true


func place_at(place: Vector3) -> void:
	global_position = place
	velocity = Vector3.ZERO
	_drift = Vector2.ZERO
	_footing.stand()


## Returns whether the blow got through.
func try_hurt() -> bool:
	if is_protected or _dash.is_active or _leap.is_active or _invulnerable_seconds > 0.0:
		return false
	_invulnerable_seconds = INVULNERABLE_SECONDS
	_act(&"hurt")
	return true


## Where a blow goes when enemies stand there, as seen from the knight.
func aim_blow(enemies: Array[Vector2], reach := _sword.reach) -> Vector2:
	return AimAssist.bend(aim, enemies, reach, deg_to_rad(_sword.aim_help_degrees))


## Where a leap comes down: at the pointer, or at the enemy that a stick points at.
func aimed_distance(enemies: Array[Vector2], farthest: float) -> float:
	if _aims_with_mouse:
		return minf(_mouse_offset().length(), farthest)
	return AimAssist.distance(aim, enemies, farthest)


## A movement that every weapon knows, in the way of this one.
func _act(clip: StringName) -> void:
	_loading_hand.stop()
	_body.play(_body.in_style(_sword.id, clip))


## Every weapon has series of blows of its own, and each step 0 begins the next of them.
## Returns which of all its blows this is, so that the beam can follow the blade.
func play_swing(step: int, reach: float, direction: Vector2) -> int:
	if step == 0:
		_series = (_series + 1) % (_sword.sweeps.size() / _sword.series_length)
	var blow := maxi(0, _series) * _sword.series_length + step
	_strike(swing_clip(_sword.id, blow), reach, direction, _sword.sweeps[blow])
	return blow


## A clip of its own, or the last blow it knows, which is its mightiest.
func play_special() -> void:
	var own := StringName("%s_special" % _sword.id)
	if _body.knows(own):
		_strike(own, _sword.reach, aim, 1.0)
		return
	var blow := _sword.sweeps.size() - 1
	_strike(swing_clip(_sword.id, blow), _sword.reach, aim, _sword.sweeps[blow])


func play_dash_blow(reach: float, direction: Vector2) -> void:
	_strike(dash_clip(_sword.id), reach, direction, DASH_SWEEP)


func play_throw(direction: Vector2, reach: float) -> void:
	_strike(throw_clip(_sword), reach, direction, 1.0)


## What is in the way of it, like a dash, takes its place. The time goes on all the same.
func play_reload(seconds: float) -> void:
	if _dash.is_active:
		return
	_body.play(StringName("%s_reload" % _sword.id), 0.0, LoadingHand.MADE_FOR_SECONDS / seconds)
	_loading_hand.begin(seconds)


func play_recall() -> void:
	_body.play(RECALL)


## Up into the air, and down on whatever stands there.
func leap(direction: Vector2, distance: float) -> void:
	_strike(throw_clip(_sword), distance, direction, 1.0)
	_lunge.stop()
	_leap.start(direction, distance)


func play_landing() -> void:
	_body.play(LANDING, LANDED_SECONDS)


## A step towards what it strikes. Whoever shoots only slows down. Enemies are seen from the knight.
func lunge(direction: Vector2, distance: float, enemies: Array[Vector2]) -> void:
	_lunge.start(direction, 0.0 if _sword.shoots else distance, _movement, enemies, _sword.slowed_share)


func _strike(clip: StringName, reach: float, direction: Vector2, sweep_sign: float) -> void:
	_turn_to(direction)
	_loading_hand.stop()
	_body.play(clip, Lunge.SLOWED_SECONDS)
	_sway.hurry()
	if _lash:
		_lash.strike(direction, reach, sweep_sign)
	elif _sword.shoots:
		_sway.kick(-direction * RECOIL)
	else:
		_trail.glow(GLOWING_SECONDS)


## Draws the light in, until the finisher lets it go.
func play_gather() -> void:
	_body.play(gather_clip(_sword.id))
	_sway.hurry()


## Beaten, it falls on its knees and does not get up.
func fall() -> void:
	set_active(false)
	_body.play_last(&"defeat")
	var upright := Transform3D(Basis(Vector3.UP, -_sway.facing))
	create_tween().tween_property(_body, "transform", upright, UPRIGHT_SECONDS)


static func gather_clip(sword: StringName) -> StringName:
	return "%s_gather" % sword


static func swing_clip(sword: StringName, blow: int) -> StringName:
	return "%s_%d" % [sword, blow + 1]


static func dash_clip(sword: StringName) -> StringName:
	return "%s_dash" % sword


static func throw_clip(sword: SwordResource) -> StringName:
	return "%s_%s" % [sword.id, sword.second_clip]


func _read_movement() -> Vector2:
	return _screen_to_ground(Input.get_vector("move_left", "move_right", "move_up", "move_down"))


func _screen_to_ground(screen: Vector2) -> Vector2:
	return screen.rotated(-get_viewport().get_camera_3d().global_rotation.y)


func _update_aim(movement: Vector2) -> void:
	var wanted := _mouse_offset() if _aims_with_mouse else _stick_direction(movement)
	if not wanted.is_zero_approx():
		aim = wanted.normalized()


func _look(movement: Vector2, delta: float) -> void:
	_turned_seconds = maxf(0.0, _turned_seconds - delta)
	if is_protected:
		look = aim
	elif _turned_seconds == 0.0 and not movement.is_zero_approx():
		look = movement.normalized()


func _turn_to(direction: Vector2) -> void:
	look = direction
	_turned_seconds = TURNED_SECONDS


func _stick_direction(movement: Vector2) -> Vector2:
	var stick := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	return movement if stick.is_zero_approx() else _screen_to_ground(stick)


func _mouse_offset() -> Vector2:
	return _offset_at(get_viewport().get_mouse_position())


func _offset_at(mouse: Vector2) -> Vector2:
	var camera := get_viewport().get_camera_3d()
	var hit: Variant = Plane(Vector3.UP, global_position.y + CHEST_HEIGHT).intersects_ray(
		camera.project_ray_origin(mouse), camera.project_ray_normal(mouse)
	)
	return Vector2.ZERO if hit == null else Ground.to_plane(hit - global_position)


## Whatever cut the dash off goes on.
func _tick_dash(delta: float) -> void:
	var was_dashing := _dash.is_active
	_dash.tick(delta)
	if was_dashing and not _dash.is_active and _body.is_playing(&"dash"):
		_act(&"dash_end")


func _update_dash(movement: Vector2) -> void:
	if Input.is_action_just_pressed("dash") and _dash.try_start():
		_dash_direction = aim if movement.is_zero_approx() else movement.normalized()
		_turn_to(_dash_direction)
		_lunge.stop()
		_loading_hand.stop()
		_body.play(&"dash")
		dash_started.emit(_dash_direction)


func _move(movement: Vector2, delta: float) -> void:
	var was_leaping := _leap.is_active
	var is_gliding := relief.is_icy(Ground.to_plane(global_position))
	if _dash.is_active:
		_drift = Vector2.ZERO
		velocity = Ground.to_world(_dash_direction * DASH_SPEED)
	elif _leap.is_active:
		_drift = Vector2.ZERO
		velocity = Ground.to_world(_leap.advance(delta))
	else:
		var run_speed := SPEED * _lunge.run_share
		_drift = Slide.towards(_drift, movement * SPEED, delta) if is_gliding else movement * run_speed
		velocity = Ground.to_world(_drift + _lunge.advance(delta))
	_body.move(movement.rotated(-_sway.facing))
	var from := Ground.to_plane(global_position)
	move_and_slide()
	_footing.stand()
	if _dash.is_active:
		dashed.emit(from, Ground.to_plane(global_position))
	if was_leaping and not _leap.is_active:
		landed.emit()


func _update_slash(delta: float) -> void:
	_slash_buffer_seconds = maxf(0.0, _slash_buffer_seconds - delta)
	if Input.is_action_pressed("slash") or Input.is_action_just_pressed("slash"):
		_slash_buffer_seconds = SLASH_BUFFER_SECONDS
	# Whoever holds the button strikes when the dash ends, whoever presses it anew strikes at once.
	if _slash_buffer_seconds > 0.0 and (not _dash.is_active or Input.is_action_just_pressed("slash")):
		slash_requested.emit()


func clear_slash_request() -> void:
	_slash_buffer_seconds = 0.0
