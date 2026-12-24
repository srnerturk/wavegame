class_name CandleLight
extends OmniLight3D
## Light that wavers a little, like a flame.

const WAVER := 0.12

var _seconds := randf() * 100.0

@onready var _energy := light_energy


func _process(delta: float) -> void:
	_seconds += delta
	var waver := sin(_seconds * 7.3) * 0.5 + sin(_seconds * 12.7 + 1.3) * 0.3 + sin(_seconds * 23.1) * 0.2
	light_energy = _energy * (1.0 + WAVER * waver)
