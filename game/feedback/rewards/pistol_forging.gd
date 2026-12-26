class_name PistolForging
extends Control
## The antique pistol is whole: its four parts fly together on tails of light and melt into one weapon.
## PistolForging.over(medal) is all it takes, on the medal of the pistol.

## The parts have become one: the moment for a sound.
signal struck

const SECONDS := 1.5
const STRIKE_SECONDS := 0.72
## In widths of the medal.
const SPREAD := 5.4
const RIM := 0.27
const PART_SIDE := 1.0
const LAST_SCALE := 0.45
const APPEAR_SECONDS := 0.14
## They turn on their way until they fit.
const TURN := 2.2
## The path of the parts in half pictures. The tails in reward_burst.gdshader follow the same one.
const START := 0.78
const SWIRL := 1.1
const HOT := Color(2.0, 1.75, 1.35)

var _burst: RewardBurst
var _parts: Array[TextureRect] = []


static func over(medal: Medal) -> PistolForging:
	var forging := PistolForging.new()
	forging._build(medal)
	medal.add_child(forging)
	return forging


## Where a part is at this share of its way, seen from the middle, in half pictures.
static func way(index: int, share: float) -> Vector2:
	var pulled := share * share * share
	var turn := TAU * (index + 0.5) / LevelRewards.PARTS.size() + SWIRL * pulled
	return Vector2.from_angle(turn) * START * (1.0 - pulled)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 1


func _build(medal: Medal) -> void:
	var side := medal.custom_minimum_size.x
	size = Vector2.ONE * side
	_burst = RewardBurst.grand(medal, SPREAD, RIM, STRIKE_SECONDS, SECONDS)
	add_child(_burst)
	for id in LevelRewards.PARTS:
		var part := TextureRect.new()
		part.texture = Keepsake.picture_of(id)
		part.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		part.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		part.size = Vector2.ONE * side * PART_SIDE
		part.pivot_offset = part.size / 2.0
		# Before the light, which is one step above this.
		part.z_index = 2
		add_child(part)
		_parts.append(part)


func _ready() -> void:
	_burst.struck.connect(_melt)
	_burst.tree_exited.connect(queue_free)
	_fly(0.0)
	create_tween().set_ignore_time_scale(true).tween_method(_fly, 0.0, 1.0, STRIKE_SECONDS)


func _fly(share: float) -> void:
	for i in _parts.size():
		var part := _parts[i]
		var pulled := share * share * share
		var from_middle := way(i, share) * _burst.size / 2.0
		part.position = (size - part.size) / 2.0 + from_middle
		part.rotation = TURN * (pulled - 1.0) * (1.0 if i % 2 == 0 else -1.0) * 0.5
		part.scale = Vector2.ONE * lerpf(1.0, LAST_SCALE, pulled)
		part.modulate = Color.WHITE.lerp(HOT, pulled)
		part.modulate.a = minf(1.0, share * STRIKE_SECONDS / APPEAR_SECONDS)


func _melt() -> void:
	struck.emit()
	for part in _parts:
		part.hide()
