class_name BossBar
extends VBoxContainer
## The name of the boss and how much of it is left, with a notch where each new stage begins.

const NOTCH_WIDTH := 6.0
const NOTCH_COLOR := Color(0.85, 0.72, 0.42)

var _boss: ArenaSession.Combatant

@onready var health: ProgressBar = $Health
@onready var _name: Label = $Name


func _ready() -> void:
	hide()


func _mark_stages(thresholds: Array[float]) -> void:
	for threshold in thresholds:
		var notch := ColorRect.new()
		notch.color = NOTCH_COLOR
		notch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		notch.anchor_left = threshold
		notch.anchor_right = threshold
		notch.anchor_bottom = 1.0
		notch.offset_left = -NOTCH_WIDTH / 2.0
		notch.offset_right = NOTCH_WIDTH / 2.0
		health.add_child(notch)


## Hidden as long as there is no boss.
func show_boss(boss: ArenaSession.Combatant) -> void:
	visible = boss != null and boss.health_ratio > 0.0
	if boss != _boss:
		_boss = boss
		_name.text = "ENEMY_" + boss.kind.id.to_upper()
		_mark_stages(boss.stages.thresholds)
	if visible:
		health.value = boss.health_ratio
