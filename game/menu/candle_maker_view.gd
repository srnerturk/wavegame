class_name CandleMakerView
extends SubViewportContainer
## The candle maker on his chest, in a small world of his own. He looks towards his candles.

const SIZE := Vector2(440, 520)
const VIEW_HEIGHT := 1.95
const MIDDLE := 0.82
const TURN := deg_to_rad(-32.0)
const AMBIENT := Color(0.5, 0.5, 0.85)
const MOON := Color(0.7, 0.78, 1.0)

var _clips: AnimationPlayer


func _ready() -> void:
	custom_minimum_size = SIZE
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	add_child(view)
	view.add_child(_create_camera())
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-40, -35, 0)
	moon.light_color = MOON
	moon.light_energy = 0.7
	view.add_child(moon)
	for place: Vector3 in [Vector3(1.0, 1.0, 0.9), Vector3(0.2, 1.75, 0.5)]:
		view.add_child(_create_candle_light(place))
	var body: Node3D = CandleMaker.MODEL.instantiate()
	body.rotation.y = TURN
	view.add_child(body)
	ToonLook.dress(body)
	_clips = body.find_child("AnimationPlayer", true, false)
	_clips.play(CandleMaker.IDLE)


func greet() -> void:
	_clips.play(CandleMaker.WAVE, CandleMaker.BLEND_SECONDS)
	_clips.queue(CandleMaker.IDLE)


func talk(seconds: float) -> void:
	_clips.play(CandleMaker.TALK, CandleMaker.BLEND_SECONDS)
	await get_tree().create_timer(seconds, true, false, true).timeout
	if _clips.current_animation == CandleMaker.TALK:
		_clips.play(CandleMaker.IDLE, CandleMaker.BLEND_SECONDS)


func _create_candle_light(place: Vector3) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = CandleMaker.LIGHT_COLOR
	light.light_energy = 1.3
	light.omni_range = 3.0
	light.position = place
	return light


func _create_camera() -> Camera3D:
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = VIEW_HEIGHT
	camera.position = Vector3(0, MIDDLE, 5)
	var environment := Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = AMBIENT
	environment.ambient_light_energy = 0.6
	camera.environment = environment
	return camera
