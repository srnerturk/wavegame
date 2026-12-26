@abstract
class_name Enemy
extends CharacterBody3D
## What every enemy shares: emerging, finding a way to its prey, being pushed and slowed.
## Subclasses decide how to attack.

signal struck_prey
## The blow is on its way, but can still be escaped.
signal attack_started
## Something dangerous that now lives on its own, like an arrow.
signal threat_released(threat: Threat)
## It is free again.
signal ice_broken
## Thrown back, it has met a wall or somebody else.
signal crashed
## Thrown back, it has left the floor where nothing holds it.
signal went_over(outward: Vector2)

const EMERGE_SECONDS := 0.4
const REPATH_SECONDS := 0.2
const FIRST_MENACE := 0.35
## How far a heavy blow throws it, and how fast.
const THROWN_DISTANCE := 2.4
const THROWN_SPEED := 14.0
## Whoever stood right before a wall is only pushed against it.
const LEAST_CRASH_DISTANCE := 0.4
## Where a body hangs that clings to an edge, and how long it takes down and up.
const HANGING_OUT := 0.55
const HANGING_DEPTH := 0.95
const HANGING_MOVE_SECONDS := 0.22
const HANGING_SWAY := 0.14
const HANGING_SWAYS_PER_SECOND := 1.6
const REELED_IN_DISTANCE := 1.3
const REELING_SPEED := 26.0
## How far a blow throws the body back for a moment, and how soon it is home.
const JOLT_DISTANCE := 0.24
const JOLT_SECONDS := 0.22
const KNOCKBACK_DISTANCE := 0.5
## On ice a push does not end where it would on stone.
const KNOCKBACK_GLIDE_SPEED := 6.0
## Below this share of its speed an enemy counts as stuck behind another one.
const BLOCKED_SPEED_SHARE := 0.3
const DETOUR_DEGREES := 70.0
const CHILLED_TINT := Color(0.35, 0.75, 1.0, 0.55)
const FROZEN_TINT := Color(0.45, 0.82, 1.0, 0.72)
const ELITE_SIZE := 1.3
## How far the bodies of one kind differ, so that a crowd is no row of twins.
const SIZE_SPREAD := 0.12
## Between the head and the crown.
const CROWN_GAP := 0.2
const INSTANT_TURN := 0.0
const EYE_HEIGHT := 0.6
## What holds a room together.
const BARRIERS := Room.WALL_LAYER | Room.EDGE_LAYER | Room.BROKEN_LAYER
const IMAGES := &"images"
const ATTACK := &"attack"
const HURT := &"hurt"

@export var speed := 4.0
@export var body_radius := 0.4
## Zero turns at once.
@export var turn_degrees_per_second := INSTANT_TURN

var prey: Node3D
## The ground it walks on. Set it before the enemy enters the tree.
var relief := Relief.new()
var facing := Vector2.RIGHT
## Which way it went over the end of the floor. Zero while it stands on it.
var edge := Vector2.ZERO
## It only looks like the others of its kind, and harms nobody.
var is_image := false

## Of the body one sees. The body others bump into stays the same, or it could get stuck.
var _size := 1.0
## Null until something has struck it.
var _jolting: Tween
## On its way through the air. It does nothing else until it lands.
var _thrown := Vector2.ZERO
var _thrown_so_far := 0.0
var _is_reeled_in := false
var _clinging_seconds := 0.0
var _hanging_seconds := 0.0
var _emerging_seconds := 0.0
var _slow_seconds := 0.0
var _frozen_seconds := 0.0
## Null unless it is frozen.
var _ice: FrostShell
## Starts at a random point so a crowd does not look for its path in the same frame.
var _seconds_until_repath := randf() * REPATH_SECONDS
var _is_blocked := false
## How it glides over ice, in metres per second.
var _drift := Vector2.ZERO
var _has_walked := false
## Which way this enemy steps around others, so that a crowd surrounds its prey.
var _detour_side := 1.0 if randf() < 0.5 else -1.0

var is_thrown: bool:
	get:
		return not _thrown.is_zero_approx()

## It hangs on a broken edge and can do nothing else.
var is_clinging: bool:
	get:
		return _clinging_seconds > 0.0

@onready var _body: CharacterModel = $Body
@onready var _portal: Node3D = $Portal
@onready var _navigation: NavigationAgent3D = $Navigation
@onready var _footing := Footing.new(self, $Shape)


func _ready() -> void:
	# Bodies that overlap push each other apart, and must not do it through the floor.
	axis_lock_linear_y = true
	_footing.relief = relief
	add_child(ContactShadow.create(body_radius))
	_stand()
	_navigation.target_position = prey.global_position
	_body.scale = Vector3.ONE * 0.01
	facing = _offset_to_prey().normalized()


func _physics_process(delta: float) -> void:
	_stand()
	_update_frost(delta)
	if _emerging_seconds < EMERGE_SECONDS:
		_emerge(delta)
		return
	if is_thrown:
		_fly_on(delta)
		return
	if is_clinging:
		_hang(delta)
		return
	if _ice:
		_glide(delta)
		return
	_update_slow(delta)
	velocity = Vector3.ZERO
	_has_walked = false
	_act(delta)
	if not _has_walked:
		_glide(delta)
	_body.rotation.y = -facing.angle()
	_body.move(Ground.to_plane(velocity).rotated(-facing.angle()) / speed)


## One step of this enemy's own behaviour.
@abstract func _act(delta: float) -> void


## The weight is only seen, the distance counts.
func knock_back(direction: Vector2, distance := KNOCKBACK_DISTANCE, weight := 1.0) -> void:
	if is_clinging:
		_body.flash()
		return
	_shift(direction * distance)
	if _is_on_ice():
		_drift = direction * KNOCKBACK_GLIDE_SPEED
	_body.flash()
	_jolt(direction, JOLT_DISTANCE * weight)
	# An attack goes on whatever hits it, so its body must not pretend otherwise.
	if not _body.is_playing(ATTACK):
		_body.play(HURT)


## Only the look: the body is thrown back and swings home.
func _jolt(direction: Vector2, distance: float) -> void:
	if _jolting:
		_jolting.kill()
	_lean_away(distance, direction)
	_jolting = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_jolting.tween_method(_lean_away.bind(direction), distance, 0.0, JOLT_SECONDS)


func _lean_away(distance: float, direction: Vector2) -> void:
	_body.position.x = direction.x * distance
	_body.position.z = direction.y * distance


## Slides towards a point without passing the given distance from it.
func pull_towards(center: Vector2, nearest_distance: float, step: float) -> void:
	var offset := center - Ground.to_plane(global_position)
	var way := minf(step, offset.length() - nearest_distance)
	if way > 0.0:
		_shift(offset.normalized() * way)


## Flies away until it lands or crashes into something.
func throw_back(direction: Vector2) -> void:
	_let_go()
	_is_reeled_in = false
	_thrown_so_far = 0.0
	_thrown = direction * THROWN_DISTANCE


## Comes flying to whoever stands there.
func reel_in(center: Vector2) -> void:
	_let_go()
	var offset := center - Ground.to_plane(global_position)
	_is_reeled_in = true
	_thrown_so_far = 0.0
	_thrown = offset.normalized() * maxf(0.0, offset.length() - REELED_IN_DISTANCE)


func _fly_on(delta: float) -> void:
	var step := _thrown.limit_length((REELING_SPEED if _is_reeled_in else THROWN_SPEED) * delta)
	var own_mask := collision_mask
	# Nobody in between holds up what is reeled in.
	if _is_reeled_in:
		collision_mask = Room.WALL_LAYER
	var collision := _shift(step)
	collision_mask = own_mask
	_thrown -= step
	_thrown_so_far += step.length()
	if collision == null:
		return
	if _falls_at(collision):
		return
	var is_crash := not _is_reeled_in and _thrown_so_far >= LEAST_CRASH_DISTANCE
	_thrown = Vector2.ZERO
	if is_crash:
		crashed.emit()


## The wind takes it along, over a broken edge if there is one.
func blow_along(step: Vector2) -> void:
	if is_thrown or is_clinging or _emerging_seconds < EMERGE_SECONDS:
		return
	var collision := _shift(step)
	if collision:
		_falls_at(collision)


func _falls_at(collision: KinematicCollision3D) -> bool:
	if not _is_gap(collision):
		return false
	_thrown = Vector2.ZERO
	edge = -Ground.to_plane(collision.get_normal()).normalized()
	went_over.emit(edge)
	return true


func _is_gap(collision: KinematicCollision3D) -> bool:
	return (collision.get_collider() as CollisionObject3D).collision_layer == Room.BROKEN_LAYER


## Holds on to the edge it was thrown over, and is back on its feet after this time.
func cling(outward: Vector2, seconds: float) -> void:
	edge = outward
	_clinging_seconds = seconds
	_hanging_seconds = 0.0
	facing = -outward
	_calm_down()
	if _jolting:
		_jolting.kill()


func _hang(delta: float) -> void:
	_hanging_seconds += delta
	_clinging_seconds -= delta
	if not is_clinging:
		_let_go()
		return
	var down := minf(_hanging_seconds, _clinging_seconds) / HANGING_MOVE_SECONDS
	var depth := smoothstep(0.0, 1.0, down)
	_body.position = Ground.to_world(edge) * HANGING_OUT * depth + Vector3.DOWN * HANGING_DEPTH * depth
	_body.rotation.y = -facing.angle()
	_body.rotation.z = sin(_hanging_seconds * TAU * HANGING_SWAYS_PER_SECOND) * HANGING_SWAY * depth
	_body.move(Vector2.RIGHT)


func _let_go() -> void:
	if edge == Vector2.ZERO:
		return
	edge = Vector2.ZERO
	_clinging_seconds = 0.0
	_body.position = Vector3.ZERO
	_body.rotation.z = 0.0


func slow(seconds: float) -> void:
	_slow_seconds = seconds
	_set_tint(CHILLED_TINT)


## Neither moves nor attacks until the ice melts. An attack it had begun goes on afterwards.
func freeze(seconds: float) -> void:
	_frozen_seconds = seconds
	_slow_seconds = 0.0
	_set_tint(FROZEN_TINT)
	_body.hold_still(true)
	if _ice == null:
		_ice = FrostShell.create(body_radius)
		add_child(_ice)


## The ice lets go before its time.
func thaw() -> void:
	_frozen_seconds = 0.0


func burn(seconds: float) -> void:
	add_child(BurningFlames.create(seconds, body_radius))


## One of a kind to look at: a little taller or smaller, with its own skin and steel. What hits it stays the same.
func vary() -> void:
	_size = randf_range(1.0 - SIZE_SPREAD, 1.0 + SIZE_SPREAD)
	_body.vary(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0))


## Larger, gilded and crowned.
func make_elite() -> void:
	_size = ELITE_SIZE
	_body.gild()
	var crown := EliteCrown.new()
	crown.position.y = _body.height() * ELITE_SIZE + CROWN_GAP
	add_child(crown)


func become_image() -> void:
	is_image = true
	add_to_group(IMAGES)
	_body.show_reflection(false)


## Somebody saw through its trick. Only those who split have one.
func stagger() -> void:
	pass


## Whether its blow lands within this time, if the prey stays where it is.
func is_about_to_strike(seconds: float) -> bool:
	return _ice == null and not is_clinging and _strikes_within(seconds)


## The shield is gone for good. Only bearers have one to lose.
func lose_shield() -> void:
	_body.drop(CharacterModel.LEFT_HAND)


## Hands the body over to whoever shows the end of this enemy.
func give_up_body() -> Node3D:
	set_physics_process(false)
	if _jolting:
		_jolting.kill()
	_body.position = Vector3.ZERO
	_body.rotation.z = 0.0
	_calm_down()
	remove_child(_body)
	return _body


## For enemies that strike with their own body. What others release tells for itself.
func _strikes_within(_seconds: float) -> bool:
	return false


## Turns red from the first moment of its windup until its blow, so that nothing has to be drawn on the floor.
func _threaten(share: float) -> void:
	_body.menace = lerpf(FIRST_MENACE, 1.0, clampf(share, 0.0, 1.0))


func _calm_down() -> void:
	_body.menace = 0.0


func _start_attack() -> void:
	_body.play(ATTACK)
	attack_started.emit()


## Paths lie on the plane, below a body that stands on a terrace.
func _stand() -> void:
	_footing.stand()
	_navigation.path_height_offset = -global_position.y


func _emerge(delta: float) -> void:
	_emerging_seconds += delta
	_body.scale = Vector3.ONE * _size * clampf(_emerging_seconds / EMERGE_SECONDS, 0.01, 1.0)
	_body.rotation.y = -facing.angle()
	_portal.visible = _emerging_seconds < EMERGE_SECONDS


func _update_frost(delta: float) -> void:
	if _ice == null:
		return
	_frozen_seconds -= delta
	if _frozen_seconds <= 0.0:
		_ice.melt()
		_ice = null
		_clear_tint()
		_body.hold_still(false)
		ice_broken.emit()


func _update_slow(delta: float) -> void:
	if _slow_seconds <= 0.0:
		return
	_slow_seconds -= delta
	if _slow_seconds <= 0.0:
		_clear_tint()


func _approach(delta: float) -> void:
	var heading := _find_heading(delta)
	_turn_towards(_offset_to_prey() if turn_degrees_per_second > 0.0 else heading, delta)
	if _is_blocked:
		heading = heading.rotated(deg_to_rad(DETOUR_DEGREES) * _detour_side)
	_walk(heading)
	_is_blocked = get_real_velocity().length() < velocity.length() * BLOCKED_SPEED_SHARE


func _walk(heading: Vector2) -> void:
	var wanted := heading * speed * _pace()
	_drift = Slide.towards(_drift, wanted, get_physics_process_delta_time()) if _is_on_ice() else wanted
	velocity = Ground.to_world(_drift)
	_has_walked = true
	move_and_slide()


## Ice carries on whoever stops walking.
func _glide(delta: float) -> void:
	_drift = Slide.towards(_drift, Vector2.ZERO, delta) if _is_on_ice() else Vector2.ZERO
	if _drift != Vector2.ZERO:
		_shift(_drift * delta)


func _is_on_ice() -> bool:
	return relief.is_icy(Ground.to_plane(global_position))


## Share of its speed it can use now.
func _pace() -> float:
	return Chill.SPEED_FACTOR if _slow_seconds > 0.0 else 1.0


func _turn_towards(direction: Vector2, delta: float) -> void:
	if direction.is_zero_approx():
		return
	var turn := facing.angle_to(direction)
	if turn_degrees_per_second > INSTANT_TURN:
		var most := deg_to_rad(turn_degrees_per_second) * delta
		turn = clampf(turn, -most, most)
	facing = facing.rotated(turn)


## Falls back to a straight line until the path is ready.
func _find_heading(delta: float) -> Vector2:
	_seconds_until_repath -= delta
	if _seconds_until_repath <= 0.0:
		_seconds_until_repath = REPATH_SECONDS
		_navigation.target_position = _goal()
	var waypoint := Ground.to_plane(_navigation.get_next_path_position() - global_position)
	var direction := Ground.to_plane(_goal() - global_position) if waypoint.length() < 0.05 else waypoint
	return direction.normalized()


## Where it wants to go.
func _goal() -> Vector3:
	return prey.global_position


## Moves this far or until something is in the way. In a crowd the bodies push each other apart, which could end
## behind a wall, where nobody ever gets back from.
func _shift(step: Vector2) -> KinematicCollision3D:
	var from := global_position
	var collision := move_and_collide(Ground.to_world(step))
	if not _is_open_between(from, global_position, collision_mask & BARRIERS):
		global_position = from
	return collision


## Nothing of these layers lies in between. Walls and edges stand on the plane.
func _is_way_clear(layers := Room.WALL_LAYER) -> bool:
	return _is_open_between(global_position, prey.global_position, layers)


func _is_open_between(from: Vector3, to: Vector3, layers: int) -> bool:
	var query := PhysicsRayQueryParameters3D.create(
		Ground.to_world(Ground.to_plane(from), EYE_HEIGHT), Ground.to_world(Ground.to_plane(to), EYE_HEIGHT), layers)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _offset_to_prey() -> Vector2:
	return Ground.to_plane(prey.global_position - global_position)


func _set_tint(color: Color) -> void:
	BodyTint.lay_over(_body, color)


func _clear_tint() -> void:
	BodyTint.clear(_body)
