class_name RewardBurst
extends ColorRect
## A medal is won: light gathers, strikes it, and gold tracery opens around it and falls to dust.
## RewardBurst.over(medal) is all it takes. It takes no room, no clicks, and is gone by itself.

## The light has struck: the moment for a sound.
signal struck

const SHADER := preload("res://game/feedback/rewards/reward_burst.gdshader")
const SECONDS := 1.4
const STRIKE_SECONDS := 0.3
## How wide it opens, in widths of the medal, and what part of that the forged ring covers.
const SPREAD := 4.4
const RIM := 0.33
const LEAVES := 8
const SPARKS := 26
## The picture waits in the dark, and leaves the light white-hot.
const WAITING := Color(0.2, 0.2, 0.26)
const WHITE_HOT := Color(2.4, 2.1, 1.7)
const COOLING_SECONDS := 0.45

var _seconds := SECONDS
var _strike := STRIKE_SECONDS
var _delay := 0.0
var _light := ShaderMaterial.new()
var _picture: CanvasItem


## Several in a row are best started a little after each other.
static func over(medal: Medal, delay := 0.0) -> RewardBurst:
	var burst := RewardBurst.new()
	burst._cover(medal, SPREAD, RIM)
	burst._delay = delay
	medal.add_child(burst)
	return burst


## Twelve leaves, more sparks, and tails of light for the four parts that fly in.
static func grand(medal: Medal, spread: float, rim: float, strike: float, seconds: float) -> RewardBurst:
	var burst := RewardBurst.new()
	burst._cover(medal, spread, rim)
	burst._strike = strike
	burst._seconds = seconds
	burst._light.set_shader_parameter("leaves", 12)
	burst._light.set_shader_parameter("sparks", 44)
	burst._light.set_shader_parameter("carries_parts", true)
	return burst


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Menus stop the time of the fight, and neighbours are drawn later.
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 1
	_light.shader = SHADER
	material = _light


func _cover(medal: Medal, spread: float, rim: float) -> void:
	var side := medal.custom_minimum_size.x
	size = Vector2.ONE * side * spread
	position = (Vector2.ONE * side - size) / 2.0
	_picture = medal.picture()
	_light.set_shader_parameter("rim", rim)


func _ready() -> void:
	_light.set_shader_parameter("strike", _strike)
	_light.set_shader_parameter("over", _seconds)
	_light.set_shader_parameter("seed", randf() * 50.0)
	_light.set_shader_parameter("flash", Preferences.flash_share)
	_picture.modulate = WAITING
	var tween := create_tween().set_ignore_time_scale(true)
	tween.tween_method(_play, 0.0, _strike, _strike).set_delay(_delay)
	tween.tween_callback(_strike_medal)
	tween.tween_method(_play, _strike, _seconds, _seconds - _strike)
	tween.tween_callback(queue_free)


## Whoever closes the screen early finds the medal as it should be.
func _exit_tree() -> void:
	_picture.modulate = Color.WHITE


func _play(second: float) -> void:
	_light.set_shader_parameter("seconds", second)


func _strike_medal() -> void:
	struck.emit()
	_picture.modulate = Color.WHITE.lerp(WHITE_HOT, Preferences.flash_share)
	create_tween().set_ignore_time_scale(true).tween_property(_picture, "modulate", Color.WHITE, COOLING_SECONDS)
