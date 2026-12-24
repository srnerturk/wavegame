class_name Player
extends CharacterBody3D
## Turns input into movement, aim and slash intent. The arena decides what a slash does.

signal slash_requested
signal special_requested
## One step of a dash, on the ground plane.
signal dashed(from: Vector2, to: Vector2)
signal dash_started

const SPEED := 6.0
const DASH_SPEED := 20.0
const INVULNERABLE_SECONDS := 1.0
## A click this long before the sword recovers still counts.
const SLASH_BUFFER_SECONDS := 0.15
const BLINK_SECONDS := 0.1
const SWORD_REST_DEGREES := 60.0
const SWORD_SWING_SECONDS := 0.1

var aim := Vector2.RIGHT
## True while a special attack plays out.
var is_protected := false

var _dash := Dash.new()
var _dash_direction := Vector2.ZERO
var _invulnerable_seconds := 0.0
var _slash_buffer_seconds := 0.0
var _aims_with_mouse := true
var _sword_side := 1.0
var _sword_tween: Tween

@onready var _body: Node3D = $Body
@onready var _sword_pivot: Node3D = $Body/SwordPivot
@onready var _blade: MeshInstance3D = $Body/SwordPivot/Blade


func _ready() -> void:
	_sword_pivot.rotation_degrees.y = SWORD_REST_DEGREES


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_aims_with_mouse = true
	elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
		_aims_with_mouse = false


func _physics_process(delta: float) -> void:
	_dash.tick(delta)
	_invulnerable_seconds = maxf(0.0, _invulnerable_seconds - delta)
	var movement := _read_movement()
	_update_aim(movement)
	_update_dash(movement)
	_move(movement)
	_update_slash(delta)
	if Input.is_action_just_pressed("special"):
		special_requested.emit()
	_body.rotation.y = -aim.angle()
	_body.visible = fmod(_invulnerable_seconds, BLINK_SECONDS * 2.0) <= BLINK_SECONDS


## Holds the player still while a screen or a fade is in the way.
func set_active(is_active: bool) -> void:
	set_physics_process(is_active)
	_slash_buffer_seconds = 0.0
	_body.show()


func equip(sword: SwordResource) -> void:
	var blade := _blade.mesh.duplicate() as BoxMesh
	blade.size = sword.blade_size
	_blade.mesh = blade
	_blade.position.x = 0.45 + sword.blade_size.x / 2.0


func set_dash_cooldown(seconds: float) -> void:
	_dash.cooldown_seconds = seconds


func place_at(place: Vector3) -> void:
	global_position = place
	velocity = Vector3.ZERO


## Returns whether the blow got through.
func try_hurt() -> bool:
	if is_protected or _dash.is_active or _invulnerable_seconds > 0.0:
		return false
	_invulnerable_seconds = INVULNERABLE_SECONDS
	return true


## Sweeps the sword to its other side. Returns the sweep's sign so the beam can follow it.
func play_swing() -> float:
	_sword_side = -_sword_side
	if _sword_tween:
		_sword_tween.kill()
	_sword_tween = create_tween()
	_sword_tween.tween_property(
		_sword_pivot, "rotation_degrees:y", SWORD_REST_DEGREES * _sword_side, SWORD_SWING_SECONDS
	).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	return -_sword_side


func _read_movement() -> Vector2:
	return _screen_to_ground(Input.get_vector("move_left", "move_right", "move_up", "move_down"))


func _screen_to_ground(screen: Vector2) -> Vector2:
	return screen.rotated(-get_viewport().get_camera_3d().global_rotation.y)


func _update_aim(movement: Vector2) -> void:
	var wanted := _mouse_offset() if _aims_with_mouse else _stick_direction(movement)
	if not wanted.is_zero_approx():
		aim = wanted.normalized()


func _stick_direction(movement: Vector2) -> Vector2:
	var stick := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	return movement if stick.is_zero_approx() else _screen_to_ground(stick)


func _mouse_offset() -> Vector2:
	var camera := get_viewport().get_camera_3d()
	var mouse := get_viewport().get_mouse_position()
	var hit: Variant = Plane(Vector3.UP).intersects_ray(
		camera.project_ray_origin(mouse), camera.project_ray_normal(mouse)
	)
	return Vector2.ZERO if hit == null else Ground.to_plane(hit - global_position)


func _update_dash(movement: Vector2) -> void:
	if Input.is_action_just_pressed("dash") and _dash.try_start():
		_dash_direction = aim if movement.is_zero_approx() else movement.normalized()
		dash_started.emit()


func _move(movement: Vector2) -> void:
	var planar := _dash_direction * DASH_SPEED if _dash.is_active else movement * SPEED
	velocity = Ground.to_world(planar)
	var from := Ground.to_plane(global_position)
	move_and_slide()
	if _dash.is_active:
		dashed.emit(from, Ground.to_plane(global_position))


func _update_slash(delta: float) -> void:
	_slash_buffer_seconds = maxf(0.0, _slash_buffer_seconds - delta)
	if Input.is_action_pressed("slash") or Input.is_action_just_pressed("slash"):
		_slash_buffer_seconds = SLASH_BUFFER_SECONDS
	if _slash_buffer_seconds > 0.0 and not _dash.is_active:
		slash_requested.emit()


func clear_slash_request() -> void:
	_slash_buffer_seconds = 0.0
