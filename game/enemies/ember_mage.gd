class_name EmberMage
extends RangedEnemy
## Sets the ground under its prey on fire.

const CAST_SECONDS := 3.5
const FIRE_PATCH_SCENE := preload("res://game/enemies/fire_patch.tscn")

## The first spell comes soon after it finds its place.
var _seconds_until_cast := 0.8


func _act(delta: float) -> void:
	_seconds_until_cast = maxf(0.0, _seconds_until_cast - delta)
	if _take_position(delta) and _seconds_until_cast == 0.0:
		_seconds_until_cast = CAST_SECONDS
		_body.play(ATTACK)
		var patch: FirePatch = FIRE_PATCH_SCENE.instantiate()
		patch.prey = prey
		patch.position = prey.global_position
		threat_released.emit(patch)
