class_name FallingIcicle
extends TimedHazard
## Ice that breaks loose high above and shatters on the ground.

const FALL_HEIGHT := 7.0
const FALL_SECONDS := 0.3

var _fall: Tween

@onready var _icicle: Node3D = $Icicle
@onready var _warning: DangerMark = $Warning
@onready var _ground_height := _icicle.position.y


func stand_at(height: float) -> void:
	super(height)
	_ground_height = _icicle.position.y


func _show_phase(phase: HazardCycle.Phase) -> void:
	_mark(_warning, phase)
	if _fall:
		_fall.kill()
	_icicle.hide()
	match phase:
		HazardCycle.Phase.WARNING:
			_fall = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
			_fall.tween_callback(_icicle.show).set_delay(warning_seconds - FALL_SECONDS)
			_fall.tween_property(_icicle, "position:y", _ground_height, FALL_SECONDS).from(
				_ground_height + FALL_HEIGHT).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		HazardCycle.Phase.OPEN:
			var shards := ShatterEffect.create(Vector2.ZERO, SpecialEffect.ICE)
			shards.position.y = _ground_height + 0.4
			add_child(shards)
