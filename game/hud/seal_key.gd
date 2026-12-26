class_name SealKey
extends KeyPicture
## The key under a seal, on whatever the player holds in their hands.

@export var action: StringName


func _ready() -> void:
	is_small = true
	Pointer.device_changed.connect(_follow_device)
	_follow_device()


func _follow_device() -> void:
	show_keys([action], Pointer.is_pad_used)
