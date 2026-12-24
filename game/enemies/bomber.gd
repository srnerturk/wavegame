class_name Bomber
extends Enemy
## Gets close, blinks, and takes everyone around with it unless it is slain first.

signal exploded

const TRIGGER_DISTANCE := 1.6
const BLAST_RADIUS := 2.0
const FUSE_SECONDS := 1.0
const BLINK_SECONDS := 0.1
const FUSE_TINT := Color(1.0, 0.3, 0.05, 0.75)

var _fuse_seconds := 0.0
var _is_lit := false

@onready var _warning: DangerMark = $Warning


func _ready() -> void:
	super()
	_warning.cover_circle(BLAST_RADIUS)
	_warning.hide()


func _act(delta: float) -> void:
	if not _is_lit:
		_approach(delta)
		if _offset_to_prey().length() <= TRIGGER_DISTANCE:
			_is_lit = true
			_start_attack()
		return
	_fuse_seconds += delta
	_warning.show()
	_warning.progress = _fuse_seconds / FUSE_SECONDS
	if fmod(_fuse_seconds, BLINK_SECONDS * 2.0) < BLINK_SECONDS:
		_set_tint(FUSE_TINT)
	else:
		_clear_tint()
	if _fuse_seconds >= FUSE_SECONDS:
		set_physics_process(false)
		exploded.emit()


func _strikes_within(seconds: float) -> bool:
	return (
		_is_lit
		and _fuse_seconds + seconds >= FUSE_SECONDS
		and _offset_to_prey().length() <= BLAST_RADIUS
	)
