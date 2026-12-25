class_name LeapingNumber
extends Label3D
## A number that leaps out of an enemy white-hot, cools to its colour, and falls as it fades.

const SECONDS := 0.85
const FONT := preload("res://content/fonts/body_bold.tres")
const GOTHIC := preload("res://content/fonts/GrenzeGotisch.ttf")
const GOLD_FRAME := Color(0.86, 0.55, 0.16)
const INK := Color(0.03, 0.025, 0.06)
## How fast it is thrown aside and up, in metres a second.
const FLING := 1.7
const LEAP := 5.2
const GRAVITY := 11.0
## Fine enough to stay sharp on large screens.
const METRES_PER_POINT := 0.004
const SMALL := 0.35
const SWOLLEN := 1.35
const SWELL_SECONDS := 0.09
const SETTLE_SECONDS := 0.14
## The last part of its way, on which it fades and shrinks.
const FADING_SHARE := 0.4
const SHRUNK := 0.7

const COOLING_SECONDS := 0.2
## It leans the way it is thrown and rights itself.
const LEAN_DEGREES := 14.0

var color: Color

var _speed: Vector3
var _lean := 0.0
var _size := SMALL
## The camera never turns, so its angle at the start is good enough.
var _view := Basis.IDENTITY
## Only what counts most has one.
var _frame: Label3D
var _seconds := 0.0
var _swell: Tween


static func create(shown: String, size: int, tint: Color, away: Vector2) -> LeapingNumber:
	var number := LeapingNumber.new()
	number.text = shown
	number.font_size = size
	number.font = FONT
	number.color = tint
	number._speed = Ground.to_world(away * FLING) + Vector3.UP * LEAP
	return number


## In gothic figures with a rim of gold, for what counts most.
static func create_framed(shown: String, size: int, tint: Color, away: Vector2) -> LeapingNumber:
	var number := create(shown, size, tint, away)
	number.font = GOTHIC
	number._frame = Label3D.new()
	number._frame.text = shown
	number._frame.font = GOTHIC
	number._frame.font_size = size
	number.add_child(number._frame)
	return number


func _ready() -> void:
	_dress(self, font_size / 5)
	outline_modulate = INK
	if _frame:
		_dress(_frame, font_size * 2 / 7)
		_frame.outline_modulate = GOLD_FRAME
		_frame.render_priority = render_priority - 2
		_frame.outline_render_priority = outline_render_priority - 2
	var camera := get_viewport().get_camera_3d()
	if camera:
		_view = camera.global_basis.orthonormalized()
	_lean = -deg_to_rad(LEAN_DEGREES) * signf(_view.x.dot(_speed))
	modulate = Color.WHITE
	_pop()


func _process(delta: float) -> void:
	_seconds += delta
	if _seconds >= SECONDS:
		queue_free()
		return
	_speed.y -= GRAVITY * delta
	position += _speed * delta
	var left := minf(1.0, (1.0 - _seconds / SECONDS) / FADING_SHARE)
	modulate = Color(Color.WHITE.lerp(color, minf(1.0, _seconds / COOLING_SECONDS)), left)
	outline_modulate.a = left
	if _frame:
		_frame.modulate.a = left
		_frame.outline_modulate.a = left
	_stand(lerpf(SHRUNK, 1.0, left))


func _dress(label: Label3D, rim: int) -> void:
	label.no_depth_test = true
	label.pixel_size = METRES_PER_POINT
	label.outline_size = rim


func _stand(share: float) -> void:
	var upright := minf(1.0, _seconds / SECONDS * 2.0)
	basis = (_view * Basis(Vector3.BACK, _lean * (1.0 - upright))).scaled_local(Vector3.ONE * _size * share)


## Shows a new amount and starts its time again, without leaping once more.
func renew(shown: String) -> void:
	text = shown
	_seconds = 0.0
	_speed = Vector3.UP * GRAVITY * SECONDS / 2.0 * 0.25
	_pop()


func _pop() -> void:
	if _swell:
		_swell.kill()
	_size = SMALL
	_stand(1.0)
	_swell = create_tween()
	_swell.tween_property(self, "_size", SWOLLEN, SWELL_SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_swell.tween_property(self, "_size", 1.0, SETTLE_SECONDS).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
