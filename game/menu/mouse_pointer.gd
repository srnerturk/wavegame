class_name MousePointer
extends Node
## An iron point in the menus and a small light in the fight. It leaves while a gamepad is used.

enum Shape { POINT, RETICLE }

const PICTURES: Dictionary[Shape, Texture2D] = {
	Shape.POINT: preload("res://content/interface/pointer.png"),
	Shape.RETICLE: preload("res://content/interface/reticle.png"),
}
## Where the pictures touch what they point at, as a share of their size.
const TIPS: Dictionary[Shape, Vector2] = {Shape.POINT: Vector2(0.09, 0.043), Shape.RETICLE: Vector2(0.5, 0.5)}
const KINDS: Array[Input.CursorShape] = [Input.CURSOR_ARROW, Input.CURSOR_POINTING_HAND]
const USUAL_SIZE := 44
const USUAL_HEIGHT := 1080
const SMALLEST := 32
## No system shows a larger one.
const LARGEST := 256
## A resting stick is never quite still.
const STICK_REST := 0.3

## Set while the knight can strike.
var is_aiming := false
var shape := Shape.POINT
var is_away := false


## Some systems count in points, each of which is several pixels.
static func size_for(screen_height: int, pixels_per_point: float) -> int:
	return clampi(roundi(USUAL_SIZE * screen_height / pixels_per_point / USUAL_HEIGHT), SMALLEST, LARGEST)


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_wear()


## The system would hold on to the pictures longer than the game lives.
func _exit_tree() -> void:
	for kind in KINDS:
		Input.set_custom_mouse_cursor(null, kind)


func _process(_delta: float) -> void:
	var wanted := Shape.RETICLE if is_aiming and not get_tree().paused else Shape.POINT
	if wanted != shape:
		shape = wanted
		_wear()


func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_go(false)
	elif event is InputEventJoypadButton:
		_go(true)
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_REST:
		_go(true)


func _go(away: bool) -> void:
	if away == is_away:
		return
	is_away = away
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if away else Input.MOUSE_MODE_VISIBLE


func _wear() -> void:
	var screen := get_window().current_screen
	var pixels_per_point := DisplayServer.screen_get_scale(screen) if OS.get_name() == "macOS" else 1.0
	var size := size_for(DisplayServer.screen_get_size(screen).y, pixels_per_point)
	var picture := PICTURES[shape].get_image()
	picture.resize(size, size, Image.INTERPOLATE_LANCZOS)
	var texture := ImageTexture.create_from_image(picture)
	for kind in KINDS:
		Input.set_custom_mouse_cursor(texture, kind, TIPS[shape] * size)
