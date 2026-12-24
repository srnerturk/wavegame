class_name BossBar
extends Control
## The name of the boss and how much of it is left, with a dark sun where each new stage begins.

const MARK := preload("res://content/interface/eclipse.png")
const MARK_SIZE := Vector2(64, 64)
## What is lost stays pale for a moment, then drains away.
const TRAIL_DELAY := 0.35
const TRAIL_SECONDS := 0.4

var _boss: ArenaSession.Combatant
var _draining: Tween

@onready var health: ProgressBar = $Health
@onready var _trail: ProgressBar = $Trail
@onready var _name: Label = $Name


func _ready() -> void:
	hide()


## Hidden as long as there is no boss.
func show_boss(boss: ArenaSession.Combatant) -> void:
	visible = boss != null and boss.health_ratio > 0.0
	if boss != _boss:
		_boss = boss
		_name.text = "ENEMY_" + boss.kind.id.to_upper()
		_mark_stages(boss.stages.thresholds)
		health.value = boss.health_ratio
		_trail.value = boss.health_ratio
	if visible and not is_equal_approx(health.value, boss.health_ratio):
		health.value = boss.health_ratio
		_drain()


func _drain() -> void:
	if _draining:
		_draining.kill()
	_draining = create_tween()
	_draining.tween_property(_trail, "value", health.value, TRAIL_SECONDS).set_delay(TRAIL_DELAY)


func _mark_stages(thresholds: Array[float]) -> void:
	for threshold in thresholds:
		var mark := TextureRect.new()
		mark.texture = MARK
		mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mark.z_index = 1
		mark.anchor_left = threshold
		mark.anchor_right = threshold
		mark.anchor_top = 0.5
		mark.anchor_bottom = 0.5
		mark.offset_left = -MARK_SIZE.x / 2.0
		mark.offset_right = MARK_SIZE.x / 2.0
		mark.offset_top = -MARK_SIZE.y / 2.0
		mark.offset_bottom = MARK_SIZE.y / 2.0
		health.add_child(mark)
