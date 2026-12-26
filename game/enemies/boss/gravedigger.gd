class_name Gravedigger
extends Boss
## The boss of the prologue. He has buried the knight too often, and all he can do is in his attacks.

const IRON := &"blade"
## The iron of the shovel, seen from its middle.
const IRON_ROOT := -0.4
const IRON_TIP := 0.45
## How long the iron glows, from the start of a clip until just after it lands.
const GLOWING_SECONDS: Dictionary[StringName, float] = {&"slam": 0.8, &"slash_1": 0.6, &"slash_2": 0.55}

var _trail := BladeTrail.new()


func _ready() -> void:
	super()
	add_child(_trail)
	var iron := Node3D.new()
	_body.carry(iron, IRON)
	_trail.follow_edge(iron, IRON_ROOT, IRON_TIP)
	_trail.colour(BeamEffect.HOSTILE_RIM, BeamEffect.HOSTILE_CORE)


func perform(action: StringName) -> void:
	super(action)
	_trail.glow(GLOWING_SECONDS.get(action, 0.0))
