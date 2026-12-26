class_name ElementSwing
extends BoonEffect
## Every beam of a mighty blow carries the element: the weapon's own, those that forked off it and the one that
## came back from a wall. The weapon's own burns highest. Place it nowhere: it finds the ground by itself.

var _element: Boon.Element
var _swing: Swing
var _relief: Relief
var _reflection_delay: float


func _init(element: Boon.Element, swing: Swing, relief: Relief, reflection_delay: float) -> void:
	_element = element
	_swing = swing
	_relief = relief
	_reflection_delay = reflection_delay


func _ready() -> void:
	_dress(_swing.main, ElementBlade.new(_element, _swing.main))
	for placed in _swing.beams:
		if placed != _swing.main:
			_dress(placed, ElementBlade.new(_element, placed).as_weaker(_swing.beams.size() - 1))
	_end_after(_reflection_delay + ElementBlade.SECONDS)


## Whatever begins elsewhere has come back from a wall, a moment later.
func _dress(placed: PlacedBeam, blade: ElementBlade) -> void:
	blade.position = _relief.on_ground(placed.origin)
	if placed.origin == _swing.main.origin or _reflection_delay == 0.0:
		add_child(blade)
	else:
		create_tween().tween_callback(add_child.bind(blade)).set_delay(_reflection_delay)
