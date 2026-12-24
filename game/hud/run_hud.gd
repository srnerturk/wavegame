class_name RunHud
extends CanvasLayer
## Everything the player reads while fighting.

const POP_SCALE := 1.4
const POP_SECONDS := 0.2
const NOTICE_SECONDS := 1.5
const SPECIAL_TITLE_SECONDS := 1.2
const BOSS_TITLE_SECONDS := 2.2

var _shown_multiplier := 1

@onready var _score: Label = $Score
@onready var _multiplier: Label = $Multiplier
@onready var _time_left: ProgressBar = $TimeLeft
@onready var _hearts: HeartsHud = $Hearts
@onready var _wallet: Label = $Wallet/Balance
@onready var _room: Label = $Room
@onready var _boss: BossBar = $Boss
@onready var _notice: Label = $Notice
@onready var _edge: EdgeFlash = $EdgeFlash
@onready var _help: Label = $Help
@onready var _special: SpecialSeal = $Special
@onready var _special_hint: Label = $SpecialHint
@onready var _spell: SpellSeal = $Spell
@onready var _dash: CooldownSeal = $Dash
@onready var _unlocks: VBoxContainer = $Unlocks
@onready var _title: Label = $Title


func _ready() -> void:
	_notice.modulate.a = 0.0
	_title.modulate.a = 0.0


func show_run(run: RunSession, combo_color: Color) -> void:
	_score.text = str(run.total_score)
	_wallet.text = str(run.wallet.balance)
	_room.text = "" if run.is_boss_fight else tr("ROOM_NUMBER") % [run.room_number, run.chapter.budgets.size()]
	if run.is_room_cursed and not run.is_boss_fight:
		_room.text += " · " + tr("CURSED")
	_boss.show_boss(run.fight.boss)
	_hearts.show_hearts(run.hearts.current, run.hearts.maximum)
	_special.show_charge(run.special_ratio, run.is_special_ready)
	_spell.show_spell(run.spells)
	_special_hint.visible = run.is_special_ready
	_help.visible = run.room_number == 1
	_show_combo(run.fight.multiplier, run.fight.combo_time_left_ratio, combo_color)


func show_dash(ratio: float) -> void:
	_dash.show_ratio(ratio)


func show_hit(outcome: Hearts.Outcome) -> void:
	_edge.flash(EdgeFlash.BLOCKED if outcome == Hearts.Outcome.BLOCKED else EdgeFlash.HURT)


func announce(key: String) -> void:
	_notice.text = key
	_notice.modulate.a = 1.0
	create_tween().tween_property(_notice, "modulate:a", 0.0, NOTICE_SECONDS).set_ease(Tween.EASE_IN)


func show_unlocked(goal: Goal) -> void:
	_unlocks.add_child(UnlockNotice.of_goal(goal))


## What a chest held. No item means gold.
func show_found(item: Item) -> void:
	_unlocks.add_child(UnlockNotice.of_find(item))


func announce_special(key: String) -> void:
	_show_title(key, SPECIAL_TITLE_SECONDS)


func announce_boss(key: String) -> void:
	_show_title(key, BOSS_TITLE_SECONDS)


func _show_title(key: String, seconds: float) -> void:
	_title.text = key
	_title.modulate.a = 1.0
	var tween := create_tween().set_ignore_time_scale(true)
	tween.tween_property(_title, "modulate:a", 0.0, seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)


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
