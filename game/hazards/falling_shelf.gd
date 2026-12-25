class_name FallingShelf
extends TimedHazard
## A bookcase that topples over its long side into the lane before it, along +X, and is raised again.

const FALLEN := -PI / 2.0
## Until it falls it only trembles.
const TREMBLE := -0.05
const FALL_SECONDS := 0.32
const LIE_SECONDS := 0.45
const RISE_SECONDS := 1.1
const PAGE := Color(0.62, 0.57, 0.42)
const DUST := Color(0.3, 0.36, 0.31)
## Where along the lane pages and dust fly up.
const BURSTS: Dictionary[float, Color] = {-1.8: PAGE, -0.6: DUST, 0.6: PAGE, 1.8: DUST}
const FRONT := 1.1

var _motion: Tween

@onready var _case: Node3D = $Case
@onready var _warning: DangerMark = $Warning


func _show_phase(phase: HazardCycle.Phase) -> void:
	_mark(_warning, phase)
	if _motion:
		_motion.kill()
	match phase:
		HazardCycle.Phase.WARNING:
			_topple()
		HazardCycle.Phase.OPEN:
			_case.rotation.z = FALLEN
			_scatter_pages()
		HazardCycle.Phase.CLOSED:
			if _case.rotation.z != 0.0:
				_rise()


func _topple() -> void:
	_motion = _move()
	_motion.tween_property(_case, "rotation:z", TREMBLE, warning_seconds - FALL_SECONDS).set_trans(Tween.TRANS_BOUNCE)
	_motion.tween_property(_case, "rotation:z", FALLEN, FALL_SECONDS).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


func _rise() -> void:
	_motion = _move()
	_motion.tween_interval(LIE_SECONDS)
	_motion.tween_property(_case, "rotation:z", 0.0, RISE_SECONDS).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)


func _move() -> Tween:
	return create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)


func _scatter_pages() -> void:
	for along in BURSTS:
		var burst := ShatterEffect.create(Vector2.RIGHT, BURSTS[along])
		burst.position = Vector3(FRONT, 0.3, along)
		add_child(burst)
