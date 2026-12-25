class_name KingFall
extends Node3D
## The end of the king: light breaks out of him, the last blow throws him over the edge, and only his crown stays.

signal burst
## It has come down on the floor and rolls.
signal crown_fell
signal over

const CROWN := preload("res://content/models/king_crown.glb")
const BURST_SECONDS := 1.0
const REACH := 7.0
const CHIPS := 40
## The crown jumps, rolls after him in a bend, spins and lies down.
const CROWN_FROM := 2.4
const CROWN_RADIUS := 0.24
const DROP_SECONDS := 0.45
const ROLL_SECONDS := 1.5
const ROLL_DISTANCE := 2.6
const ROLL_BEND := 1.1
const SPIN_SECONDS := 1.0

var _king: CrownedKing
var _way_out: Vector2
var _crown: Node3D


## The way leads from him to the middle of a gap.
static func create(king: CrownedKing, way_out: Vector2) -> KingFall:
	var effect := KingFall.new()
	effect._king = king
	effect._way_out = way_out
	return effect


func crown_place() -> Vector3:
	return _crown.global_position


func _ready() -> void:
	global_position = _king.global_position
	_king.fall()
	var light := OmniLight3D.new()
	light.light_color = _king.light_color
	light.light_energy = 0.0
	light.omni_range = 14.0
	light.position.y = BossFall.HEART_HEIGHT
	add_child(light)
	var tween := create_tween()
	tween.tween_property(light, "light_energy", 6.0 * Preferences.flash_share, BURST_SECONDS).set_ease(Tween.EASE_IN)
	tween.tween_callback(_throw_out)
	tween.tween_property(light, "light_energy", 0.0, 0.6)
	tween.tween_method(_roll, 0.0, 1.0, ROLL_SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_method(_lie_down, 0.0, 1.0, SPIN_SECONDS)
	tween.tween_callback(over.emit)


func _throw_out() -> void:
	var place := global_position
	var outward := _way_out.normalized() if _way_out != Vector2.ZERO else -_king.facing
	var flight := FallEffect.create(_king.give_up_body(), outward, _way_out.length())
	_king.queue_free()
	flight.position = place
	add_sibling(flight)
	for height: float in [0.8, 1.8]:
		_add(place + Vector3.UP * height, ShatterEffect.create(outward, _king.light_color, CHIPS))
	_add(place + Vector3.UP * 0.3, BlastEffect.create(REACH, _king.light_color))
	add_sibling(ScreenRipple.create(place))
	_crown = CROWN.instantiate()
	add_child(_crown)
	ToonLook.dress(_crown)
	_crown.position.y = CROWN_FROM
	var drop := create_tween()
	drop.tween_property(_crown, "position:y", CROWN_RADIUS, DROP_SECONDS).set_ease(Tween.EASE_IN).set_trans(
		Tween.TRANS_BOUNCE)
	drop.tween_callback(crown_fell.emit)
	burst.emit()


## On its rim, along a bend that ends before the edge.
func _roll(share: float) -> void:
	var outward := _way_out.normalized() if _way_out != Vector2.ZERO else Vector2.RIGHT
	var way := minf(ROLL_DISTANCE, _way_out.length() * 0.6) if _way_out != Vector2.ZERO else ROLL_DISTANCE
	var place := outward * way * share + outward.orthogonal() * ROLL_BEND * sin(share * PI * 0.5)
	_crown.position = Ground.to_world(place, CROWN_RADIUS)
	var heading := outward.rotated(-share * 0.8)
	var upright := Basis(Vector3.UP, -heading.angle()) * Basis(Vector3.RIGHT, PI / 2.0)
	_crown.basis = upright * Basis(Vector3.UP, share * way / CROWN_RADIUS)


func _lie_down(share: float) -> void:
	var tilt := PI / 2.0 * (1.0 - share) * absf(cos(share * 14.0))
	_crown.basis = Basis(Vector3.UP, share * TAU * 1.5) * Basis(Vector3.RIGHT, tilt)
	_crown.position.y = CROWN_RADIUS * sin(tilt)


func _add(place: Vector3, effect: Node3D) -> void:
	effect.position = place
	add_sibling(effect)
