class_name ForgedSeal
extends TextureProgressBar
## Something the player can do. Light runs around its groove, and the seal shines once it is ready.

const WAITING := Color(0.42, 0.42, 0.5)
const HALO_ALPHA := 0.5
const FLARE_ALPHA := 1.0
const FLARE_SECONDS := 0.5

## The colour of its light.
@export var light := Color.WHITE

@onready var _halo: CanvasItem = $Halo
@onready var _icon: TextureRect = $Icon


func _ready() -> void:
	tint_progress = light
	_show_ready(value >= 1.0)


func _show_ready(is_ready: bool) -> void:
	if is_ready and not _halo.visible:
		_halo.modulate = Color(light, FLARE_ALPHA)
		create_tween().tween_property(_halo, "modulate:a", HALO_ALPHA, FLARE_SECONDS)
	_halo.visible = is_ready
	_icon.self_modulate = Color.WHITE if is_ready else WAITING
