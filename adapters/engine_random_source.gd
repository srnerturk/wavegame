class_name EngineRandomSource
extends RandomSource
## Chance from Godot's generator. The same seed gives the same run.

var _generator := RandomNumberGenerator.new()


func _init(run_seed: int) -> void:
	_generator.seed = run_seed


func pick_index(count: int) -> int:
	return _generator.randi_range(0, count - 1)
