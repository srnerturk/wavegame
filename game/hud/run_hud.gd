class_name RunHud
extends CanvasLayer
## Everything the player reads while fighting.

const NOTICE_SECONDS := 1.5
const SPECIAL_TITLE_SECONDS := 1.2
const BOSS_TITLE_SECONDS := 2.2
## What a weapon throws, where it is not the weapon itself.
const SECOND_MOVES: Dictionary[StringName, Texture2D] = {&"dawn": preload("res://content/icons/crescent.png")}

const MOVE: Array[StringName] = [&"move_up", &"move_left", &"move_down", &"move_right"]
## What the player presses for each deed. An enemy is slain by getting away from its blow first.
const LESSON_ACTIONS: Dictionary[Lesson.Deed, Array] = {
	Lesson.Deed.MEET: MOVE,
	Lesson.Deed.DASH: [&"dash"],
	Lesson.Deed.FINISHER: [&"slash"],
	Lesson.Deed.SLAY: [&"dash"],
	Lesson.Deed.SECOND_MOVE: [&"throw"],
	Lesson.Deed.SPECIAL: [&"special"],
}

## A new player sees only what matters to them, and each seal from its lesson on.
var is_teaching := false:
	set(value):
		is_teaching = value
		for part: CanvasItem in [_score_row, _purse, _level, _route]:
			part.visible = not value

var _taught: Array[Lesson.Deed] = []

@onready var _score_row: Control = $ScoreRow
@onready var _purse: Control = $Purse
@onready var _score: CountLabel = %Score
@onready var _combo: ComboRose = $Combo
@onready var _hearts: HeartsHud = $Hearts
@onready var _balance: CountLabel = $Purse/Balance
@onready var _route: RouteRow = %Route
@onready var _level: Label = %Level
@onready var _curse: Label = $Curse
@onready var _powers: PowerRow = $Powers
@onready var _boss: BossBar = $Boss
@onready var _notice: Label = $Notice
@onready var _edge: EdgeFlash = $EdgeFlash
@onready var _special: SpecialSeal = $Special
@onready var _spell: SpellSeal = $Spell
@onready var _dash: CooldownSeal = $Dash
@onready var _throw: CooldownSeal = $Throw
@onready var _shots: ShotRing = $Shots
@onready var _unlocks: VBoxContainer = $Unlocks
@onready var _title: Label = $Title
@onready var _lesson: LessonPrompt = $Lesson


func _ready() -> void:
	_notice.modulate.a = 0.0
	_title.modulate.a = 0.0


func show_run(run: RunSession, combo_color: Color) -> void:
	_score.show_count(run.total_score)
	_balance.show_count(run.wallet.balance)
	_route.show_way(run.room_number, run.chapter.budgets.size(), run.is_boss_fight)
	_level.text = tr("LEVEL_NUMBER") % run.difficulty.level
	_powers.show_items(run.inventory.items)
	_powers.show_boons(run.boons.boons)
	_curse.visible = run.is_room_cursed and not run.is_boss_fight
	_boss.show_boss(run.fight.boss)
	_lesson.hangs_from = _boss.get_rect().end.y if _boss.visible else 0.0
	_hearts.show_hearts(run.hearts.current, run.hearts.maximum)
	_special.visible = _is_known(Lesson.Deed.SPECIAL, run)
	_special.show_charge(run.special_ratio, run.is_special_ready)
	_spell.show_spell(run.spells)
	_spell.visible = _spell.visible and not is_teaching
	_throw.visible = run.second_move != null and _is_known(Lesson.Deed.SECOND_MOVE, run)
	_throw.show_ratio(run.second_move_ratio)
	_combo.show_combo(run.fight.multiplier, run.fight.combo_time_left_ratio, combo_color)


## The second move belongs to the weapon, so its seal shows it.
func show_weapon(sword_id: StringName) -> void:
	var icon: TextureRect = $Throw/Icon
	icon.texture = SECOND_MOVES[sword_id] if SECOND_MOVES.has(sword_id) else ItemCard.picture_of(sword_id)


func show_power_at_work(id: StringName) -> void:
	_powers.show_at_work(id)


## Only for a weapon that has to be reloaded.
func show_shots(total: int, left: int, is_reloading: bool) -> void:
	_shots.visible = _throw.visible
	_shots.show_shots(total, left, is_reloading)


func show_dash(ratio: float) -> void:
	_dash.show_ratio(ratio)


func show_hit(outcome: Hearts.Outcome) -> void:
	_edge.flash(EdgeFlash.BLOCKED if outcome == Hearts.Outcome.BLOCKED else EdgeFlash.HURT)


func announce(key: String, seconds := NOTICE_SECONDS) -> void:
	_notice.text = key
	_notice.modulate.a = 1.0
	create_tween().tween_property(_notice, "modulate:a", 0.0, seconds).set_ease(Tween.EASE_IN)


func show_unlocked(goal: Goal) -> void:
	_unlocks.add_child(UnlockNotice.of_goal(goal))


## What a chest held. No item means gold.
func show_found(item: Item) -> void:
	_unlocks.add_child(UnlockNotice.of_find(item))


## The same lesson again only shows how far it is.
func show_lesson(lesson: Lesson, done: int) -> void:
	if lesson.deed not in _taught:
		_taught.append(lesson.deed)
	_lesson.present(LessonPrompt.Content.new(_actions_of(lesson.deed), lesson.text_key, done, lesson.times))


## The light runs over it. A lesson shown meanwhile waits for that.
func pass_lesson() -> void:
	_lesson.celebrate()


func hide_lesson() -> void:
	_lesson.dismiss()


## Shows a key once, for a moment, when something new can be done with it.
func show_key(action: StringName, text_key: String, seconds: float) -> void:
	_lesson.present(LessonPrompt.Content.new([action], text_key, 0, 1, seconds))


func announce_special(key: String) -> void:
	_show_title(key, SPECIAL_TITLE_SECONDS)


func announce_boss(key: String) -> void:
	_show_title(key, BOSS_TITLE_SECONDS)


func _show_title(key: String, seconds: float) -> void:
	_title.text = key
	_title.modulate.a = 1.0
	var tween := create_tween().set_ignore_time_scale(true)
	tween.tween_property(_title, "modulate:a", 0.0, seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)


## The boss waits behind the last lesson.
func _is_known(deed: Lesson.Deed, run: RunSession) -> bool:
	return not is_teaching or run.is_boss_fight or deed in _taught


func _actions_of(deed: Lesson.Deed) -> Array[StringName]:
	var actions: Array[StringName] = []
	actions.assign(LESSON_ACTIONS[deed])
	return actions
