class_name CandleMaker
extends StaticBody3D
## The old candle maker. He waits beside the door, and whoever comes close hears what he has to say.
## Whoever walks away in the middle hears it from the beginning next time.

signal told
## He has begun to speak, or fallen silent.
signal spoke(is_speaking: bool)

const MODEL := preload("res://content/models/candle_maker.glb")
const IDLE := &"idle"
const TALK := &"talk"
const WAVE := &"wave"
const BLEND_SECONDS := 0.25
const HEARING_DISTANCE := 3.8
const LEAVING_DISTANCE := 6.0
const HEIGHT := 1.85
const LISTENER_HEIGHT := 2.1
const RADIUS := 0.45
const TURN := deg_to_rad(-55.0)
const LIGHT_COLOR := Color(1.0, 0.72, 0.36)

var _talk: Talk
var _listener: Node3D
var _conversation: Conversation
var _has_told := false
var _clips: AnimationPlayer


static func create(talk: Talk, listener: Node3D) -> CandleMaker:
	var maker := CandleMaker.new()
	maker._talk = talk
	maker._listener = listener
	return maker


func _ready() -> void:
	# He is in nobody's way but the knight's: light and arrows pass.
	collision_layer = Room.EDGE_LAYER
	collision_mask = 0
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = RADIUS
	shape.shape = cylinder
	shape.position.y = cylinder.height / 2.0
	add_child(shape)
	var body: Node3D = MODEL.instantiate()
	body.rotation.y = TURN
	add_child(body)
	ToonLook.dress(body)
	add_child(ContactShadow.create(RADIUS))
	add_child(_candle_light())
	add_child(LightDust.create_around(1.2, LIGHT_COLOR))
	_clips = body.find_child("AnimationPlayer", true, false)
	_clips.play(WAVE)
	_clips.queue(IDLE)


## Where the light of his candle is.
func candle_place() -> Vector3:
	return global_position + Vector3.UP * HEIGHT


## Whoever takes his gift at the door has heard enough.
func hush() -> void:
	if _conversation:
		_conversation.queue_free()
		_has_told = true
		_fall_silent()


func _process(_delta: float) -> void:
	var distance := Ground.to_plane(_listener.global_position - global_position).length()
	if _conversation:
		if distance > LEAVING_DISTANCE:
			_conversation.queue_free()
			_fall_silent()
	elif distance < HEARING_DISTANCE and not _has_told:
		_begin()


func _begin() -> void:
	_conversation = Conversation.create(_talk, {
		Talk.CANDLE_MAKER: Speaker.new(self, HEIGHT),
		Talk.KNIGHT: Speaker.new(_listener, LISTENER_HEIGHT),
	}, false)
	_conversation.over.connect(_end)
	add_child(_conversation)
	_clips.play(TALK, BLEND_SECONDS)
	spoke.emit(true)


func _end() -> void:
	_has_told = true
	_fall_silent()
	told.emit()


func _fall_silent() -> void:
	_conversation = null
	_clips.play(IDLE, BLEND_SECONDS)
	spoke.emit(false)


func _candle_light() -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = LIGHT_COLOR
	light.light_energy = 1.6
	light.omni_range = 4.5
	light.position.y = HEIGHT
	return light
