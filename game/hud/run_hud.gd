class_name RunHud
extends CanvasLayer
## Everything the player reads while fighting.

const POP_SCALE := 1.4
const POP_SECONDS := 0.2
const NOTICE_SECONDS := 1.5
const SPECIAL_READY := Color(1.0, 0.95, 0.55)
const SPECIAL_CHARGING := Color(0.6, 0.65, 0.8)
const SPECIAL_TITLE_SECONDS := 1.2

var _shown_multiplier := 1

@onready var _score: Label = $Score
@onready var _multiplier: Label = $Multiplier
@onready var _time_left: ProgressBar = $TimeLeft
@onready var _hearts: HeartsHud = $Hearts
@onready var _wallet: Label = $Wallet
@onready var _room: Label = $Room
@onready var _notice: Label = $Notice
@onready var _edge: EdgeFlash = $EdgeFlash
@onready var _special: ProgressBar = $Special
@onready var _special_hint: Label = $SpecialHint
@onready var _special_title: Label = $SpecialTitle


func _ready() -> void:
	_notice.modulate.a = 0.0
	_special_title.modulate.a = 0.0


func show_run(run: RunSession, combo_color: Color) -> void:
	_score.text = str(run.total_score)
	_wallet.text = tr("WALLET") % run.wallet.balance
	_room.text = tr("ROOM_NUMBER") % [run.room_number, RunRoute.BUDGETS.size()]
	_hearts.show_hearts(run.hearts.current, run.hearts.maximum)
	_show_special(run.special_ratio, run.is_special_ready)
	_show_combo(run.fight.multiplier, run.fight.combo_time_left_ratio, combo_color)


func show_hit(outcome: Hearts.Outcome) -> void:
	_edge.flash(EdgeFlash.BLOCKED if outcome == Hearts.Outcome.BLOCKED else EdgeFlash.HURT)


func announce(key: String) -> void:
	_notice.text = key
	_notice.modulate.a = 1.0
	create_tween().tween_property(_notice, "modulate:a", 0.0, NOTICE_SECONDS).set_ease(Tween.EASE_IN)


func announce_special(key: String) -> void:
	_special_title.text = key
	_special_title.modulate.a = 1.0
	var tween := create_tween().set_ignore_time_scale(true)
	tween.tween_property(_special_title, "modulate:a", 0.0, SPECIAL_TITLE_SECONDS).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)


func _show_special(ratio: float, is_ready: bool) -> void:
	_special.value = ratio
	_special.modulate = SPECIAL_READY if is_ready else SPECIAL_CHARGING
	_special_hint.modulate = _special.modulate
	_special_hint.text = "SPECIAL_READY" if is_ready else "SPECIAL_CHARGING"


func _show_combo(multiplier: int, time_left_ratio: float, color: Color) -> void:
	_multiplier.text = "x%d" % multiplier
	_multiplier.modulate = color
	_time_left.value = time_left_ratio
	_time_left.visible = multiplier > 1
	if multiplier > _shown_multiplier:
		_pop()
	_shown_multiplier = multiplier


func _pop() -> void:
	_multiplier.pivot_offset = _multiplier.size / 2.0
	_multiplier.scale = Vector2.ONE * POP_SCALE
	create_tween().tween_property(_multiplier, "scale", Vector2.ONE, POP_SECONDS)
