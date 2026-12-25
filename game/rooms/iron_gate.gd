class_name IronGate
extends Node3D
## Two iron leaves between low walls. Whoever stands before them sees what comes next, but cannot get there yet.

const OPEN_SECONDS := 1.1
## The leaves come to rest along the walls beside them, in nobody's way.
const SWING := deg_to_rad(172.0)

var is_open: bool:
	get:
		return _is_open

var _is_open := false

@onready var _bar: StaticBody3D = $Bar
@onready var _leaves: Dictionary[Node3D, float] = {$EastLeaf: -SWING, $WestLeaf: SWING}


## The way is free at once. The leaves follow, heavy at first.
func open() -> void:
	_is_open = true
	_bar.free()
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	for leaf in _leaves:
		tween.tween_property(leaf, "rotation:y", _leaves[leaf], OPEN_SECONDS).as_relative()
