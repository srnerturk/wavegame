class_name Player
extends CharacterBody3D
## Turns input into movement, aim and slash intent. The arena decides what a slash does.

signal slash_requested
signal special_requested
signal spell_requested
## One step of a dash, on the ground plane.
signal dashed(from: Vector2, to: Vector2)
signal dash_started(direction: Vector2)

const SPEED := 6.0
const DASH_SPEED := 20.0
const INVULNERABLE_SECONDS := 1.0
## A click this long before the sword recovers still counts.
const SLASH_BUFFER_SECONDS := 0.15
const BLINK_SECONDS := 0.1
## The second blow comes back from the other side.
const BACKHAND_STEP := 1
const CHARGED_LIGHT := SpecialEffect.GOLD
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
		_lantern.light_energy = _lantern_energy * value
		_body.stand_out(value)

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
var _aim_arc := AimArc.create()

@onready var _body: CharacterModel = $Body
@onready var _footing := Footing.new(self, $Shape)
@onready var _lantern: OmniLight3D = $Lantern
@onready var _lantern_energy := _lantern.light_energy
@onready var _sword_light: OmniLight3D = $SwordLight
@onready var _calm_light := _sword_light.light_color
@onready var _calm_energy := _sword_light.light_energy


func _ready() -> void:
	add_child(ContactShadow.create(BODY_RADIUS))
	add_child(_aim_arc)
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
	var movement := _read_movement()
	_update_aim(movement)
	_look(movement, delta)
	_update_dash(movement)
	_move(movement, delta)
	_sway.tick(delta, Ground.to_plane(velocity), look.angle())
	_update_slash(delta)
	if Input.is_action_just_pressed("special"):
		special_requested.emit()
	if Input.is_action_just_pressed("spell"):
		spell_requested.emit()
	_body.transform = Transform3D(_sway.basis(), Ground.to_world(_sway.behind))
	_body.visible = fmod(_invulnerable_seconds, BLINK_SECONDS * 2.0) <= BLINK_SECONDS


## Holds the player still while a screen or a fade is in the way.
func set_active(is_active: bool) -> void:
	set_physics_process(is_active)
	_aim_arc.visible = is_active
	Pointer.is_aiming = is_active
	_body.move(Vector2.ZERO)
	_slash_buffer_seconds = 0.0
	_body.show()


func equip(sword: SwordResource) -> void:
	_sword = sword
	_lash = _body.hold(sword.carried_model()).get_node_or_null("Lash")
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


func place_at(place: Vector3) -> void:
	global_position = place
	velocity = Vector3.ZERO
	_drift = Vector2.ZERO
	_footing.stand()


## Returns whether the blow got through.
func try_hurt() -> bool:
	if is_protected or _dash.is_active or _invulnerable_seconds > 0.0:
		return false
	_invulnerable_seconds = INVULNERABLE_SECONDS
	_body.play(&"hurt")
	return true


## Where a blow goes when enemies stand there, as seen from the knight.
func aim_blow(enemies: Array[Vector2]) -> Vector2:
	return AimAssist.bend(aim, enemies, _sword.reach)


## Every weapon has its own series of blows. Step 0 is the first of them.
## Returns the sweep's sign so the beam can follow the blade: positive goes to the right.
func play_swing(step: int, reach: float, direction: Vector2) -> float:
	_turn_to(direction)
	var sweep_sign := 1.0 if step == BACKHAND_STEP else -1.0
	_body.play(swing_clip(_sword.id, step))
	_sway.hurry()
	if _lash:
		_lash.strike(direction, reach, sweep_sign)
	return sweep_sign


func play_finisher() -> void:
	play_swing(SwingSeries.LENGTH - 1, _sword.reach, aim)


## Draws the light in, until the finisher lets it go.
func play_gather() -> void:
	_body.play(gather_clip(_sword.id))
	_sway.hurry()


func play_cast(spell: StringName) -> void:
	_turn_to(aim)
	_body.play(spell)
	_sway.hurry()


## Beaten, it falls on its knees and does not get up.
func fall() -> void:
	set_active(false)
	_body.play_last(&"defeat")
	var upright := Transform3D(Basis(Vector3.UP, -_sway.facing))
	create_tween().tween_property(_body, "transform", upright, UPRIGHT_SECONDS)


static func gather_clip(sword: StringName) -> StringName:
	return "%s_gather" % sword


static func swing_clip(sword: StringName, step: int) -> StringName:
	return "%s_%d" % [sword, step + 1]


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
		_body.play(&"dash_end")


func _update_dash(movement: Vector2) -> void:
	if Input.is_action_just_pressed("dash") and _dash.try_start():
		_dash_direction = aim if movement.is_zero_approx() else movement.normalized()
		_turn_to(_dash_direction)
		_body.play(&"dash")
		dash_started.emit(_dash_direction)


func _move(movement: Vector2, delta: float) -> void:
	var is_gliding := relief.is_icy(Ground.to_plane(global_position))
	if _dash.is_active:
		_drift = Vector2.ZERO
		velocity = Ground.to_world(_dash_direction * DASH_SPEED)
	else:
		_drift = Slide.towards(_drift, movement * SPEED, delta) if is_gliding else movement * SPEED
		velocity = Ground.to_world(_drift)
	_body.move(movement.rotated(-_sway.facing))
	var from := Ground.to_plane(global_position)
	move_and_slide()
	_footing.stand()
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
