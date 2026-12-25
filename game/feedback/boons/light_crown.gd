class_name LightCrown
extends BoonEffect
## A crown of light grows over the knight's helmet and falls to gold dust.

const SHADER := preload("res://game/feedback/boons/light_crown.gdshader")
const GROW_SECONDS := 0.35
const STAY_SECONDS := 0.55
const FADE_SECONDS := 0.45
const HEIGHT := 2.3
const SINK := 0.25
const TALL := 0.55
const RADIUS := 0.36
const TURN := 0.9

var _bearer: Player
var _crown: MeshInstance3D


func _init(bearer: Player) -> void:
	_bearer = bearer


func _ready() -> void:
	_follow()
	var side := CylinderMesh.new()
	side.height = TALL
	side.bottom_radius = RADIUS
	# Open like a flower.
	side.top_radius = RADIUS * 1.3
	side.cap_top = false
	side.cap_bottom = false
	side.rings = 1
	var material := SpecialEffect.shader_material(SHADER, SpecialEffect.GOLD)
	_crown = _add_mesh(side, material, SINK)
	var tween := create_tween()
	tween.tween_property(_crown, "position:y", 0.0, GROW_SECONDS).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	SpecialEffect.tween_parameter(create_tween(), material, &"grown", 0.0, 1.0, GROW_SECONDS)
	tween.tween_callback(_add_star.bind(SpecialEffect.GOLD, 2.4, Vector3.UP * TALL * 0.5))
	tween.tween_interval(STAY_SECONDS)
	SpecialEffect.tween_parameter(tween, material, &"fade", 0.0, 1.0, FADE_SECONDS)
	tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	_follow()
	_crown.rotation.y += TURN * delta


func _follow() -> void:
	global_position = _bearer.global_position + Vector3.UP * HEIGHT
