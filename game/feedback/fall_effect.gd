class_name FallEffect
extends Node3D
## The body of somebody who went over a broken edge: it turns over and sinks into the clouds.
## The rules have already forgotten the enemy, so nothing can touch this.

const SECONDS := 1.3
const OUTWARD_SPEED := 3.4
const LIFT := 2.6
## How fast it flies to the end of the floor before it falls.
const RUN_UP_SPEED := 14.0
const GRAVITY := 17.0
const SPIN := 3.2
## Where the sea of clouds lies, below the floor.
const CLOUDS := -6.0
const SPLASH_RADIUS := 1.5
const SPLASH_COLOR := Color(0.72, 0.62, 0.95)

var _body: CharacterModel
var _velocity: Vector3
var _axis: Vector3
var _age := 0.0
## Seconds until there is no floor below it.
var _run_up := 0.0
var _outward: Vector3


## Takes over a body that is no longer in the scene. It lies this far from the end of the floor.
static func create(body: CharacterModel, outward: Vector2, distance: float) -> FallEffect:
	var effect := FallEffect.new()
	effect._body = body
	effect._outward = Ground.to_world(outward)
	effect._run_up = maxf(0.0, distance) / RUN_UP_SPEED
	effect._velocity = Ground.to_world(outward) * OUTWARD_SPEED + Vector3.UP * LIFT
	effect._axis = Vector3.UP.cross(Ground.to_world(outward)).normalized()
	return effect


func _ready() -> void:
	add_child(_body)
	_body.fall()


func _process(delta: float) -> void:
	if _run_up > 0.0:
		_run_up -= delta
		position += _outward * RUN_UP_SPEED * delta
		return
	var was_above := position.y > CLOUDS
	_age += delta
	_velocity += Vector3.DOWN * GRAVITY * delta
	position += _velocity * delta
	rotate(_axis, SPIN * delta)
	if was_above and position.y <= CLOUDS:
		_splash()
	if _age >= SECONDS:
		queue_free()


func _splash() -> void:
	_body.hide()
	var ring := BlastEffect.create(SPLASH_RADIUS, SPLASH_COLOR)
	ring.position = position
	add_sibling(ring)
