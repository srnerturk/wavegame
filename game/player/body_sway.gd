class_name BodySway
extends RefCounted
## Gives a body weight: it leans against every change of its speed and needs a moment to turn.
## Only the look has weight. Movement and aim answer at once.

const MOST_LEAN := deg_to_rad(13.0)
## How long a change of speed is felt.
const MOMENTUM_SECONDS := 0.16
## A spring: it swings a little past upright.
const STIFFNESS := 260.0
const DAMPING := 21.0
const TURNS_PER_SECOND := 22.0
const HURRIED_TURNS_PER_SECOND := 70.0
const HURRY_SECONDS := 0.12
## Faster than a run, the body falls behind by this share of what is too fast,
const TRAILING := 0.2
## and it comes gliding after in about this time.
const GLIDE_SECONDS := 0.12

## Where the body looks, as an angle on the ground plane.
var facing := 0.0
## Which way it leans on the ground plane, and how far in radians.
var lean := Vector2.ZERO
## How far the body is from its place in the rules, on the ground plane.
var behind := Vector2.ZERO

var _momentum := Vector2.ZERO
var _lean_speed := Vector2.ZERO
var _hurry_seconds := 0.0


func tick(delta: float, velocity: Vector2, aim: float) -> void:
	_hurry_seconds = maxf(0.0, _hurry_seconds - delta)
	var turns := HURRIED_TURNS_PER_SECOND if _hurry_seconds > 0.0 else TURNS_PER_SECOND
	facing = wrapf(lerp_angle(facing, aim, 1.0 - exp(-turns * delta)), -PI, PI)
	_momentum = _momentum.lerp(velocity, 1.0 - exp(-delta / MOMENTUM_SECONDS))
	var wanted := ((velocity - _momentum) / Player.SPEED).limit_length() * MOST_LEAN
	_lean_speed += ((wanted - lean) * STIFFNESS - _lean_speed * DAMPING) * delta
	lean += _lean_speed * delta
	var too_fast := velocity - velocity.limit_length(Player.SPEED)
	behind = (behind - too_fast * TRAILING * delta) * exp(-delta / GLIDE_SECONDS)


## Looks there without turning.
func face(angle: float) -> void:
	facing = angle


## Thrown back a little, and home again at once.
func kick(push: Vector2) -> void:
	behind += push


## A blow falls where one aims, so the body has to be there too.
func hurry() -> void:
	_hurry_seconds = HURRY_SECONDS


func basis() -> Basis:
	var turned := Basis(Vector3.UP, -facing)
	if lean.is_zero_approx():
		return turned
	return Basis(Vector3.UP.cross(Ground.to_world(lean.normalized())), lean.length()) * turned
