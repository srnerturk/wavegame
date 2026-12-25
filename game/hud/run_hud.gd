class_name RunHud
extends CanvasLayer
## Everything the player reads while fighting.

const NOTICE_SECONDS := 1.5
const SPECIAL_TITLE_SECONDS := 1.2
const BOSS_TITLE_SECONDS := 2.2
## What a weapon throws, where it is not the weapon itself.
const SECOND_MOVES: Dictionary[StringName, Texture2D] = {&"dawn": preload("res://content/icons/crescent.png")}

@onready var _score: CountLabel = %Score
@onready var _combo: ComboRose = $Combo
@onready var _hearts: HeartsHud = $Hearts
@onready var _balance: CountLabel = $Purse/Balance
@onready var _route: RouteRow = %Route
@onready var _level: Label = %Level
@onready var _curse: Label = $Curse
@onready var _boss: BossBar = $Boss
@onready var _notice: Label = $Notice
@onready var _edge: EdgeFlash = $EdgeFlash
@onready var _special: SpecialSeal = $Special
@onready var _spell: SpellSeal = $Spell
@onready var _dash: CooldownSeal = $Dash
@onready var _throw: CooldownSeal = $Throw
@onready var _unlocks: VBoxContainer = $Unlocks
@onready var _title: Label = $Title


func _ready() -> void:
	_notice.modulate.a = 0.0
	_title.modulate.a = 0.0


func show_run(run: RunSession, combo_color: Color) -> void:
	_score.show_count(run.total_score)
	_balance.show_count(run.wallet.balance)
	_route.show_way(run.room_number, run.chapter.budgets.size(), run.is_boss_fight)
	_level.text = tr("LEVEL_NUMBER") % run.difficulty.level
	_curse.visible = run.is_room_cursed and not run.is_boss_fight
	_boss.show_boss(run.fight.boss)
	_hearts.show_hearts(run.hearts.current, run.hearts.maximum)
	_special.show_charge(run.special_ratio, run.is_special_ready)
	_spell.show_spell(run.spells)
	_throw.visible = run.second_move != null
	_throw.show_ratio(run.second_move_ratio)
	_combo.show_combo(run.fight.multiplier, run.fight.combo_time_left_ratio, combo_color)


## The second move belongs to the weapon, so its seal shows it.
func show_weapon(sword_id: StringName) -> void:
	var icon: TextureRect = $Throw/Icon
	icon.texture = SECOND_MOVES[sword_id] if SECOND_MOVES.has(sword_id) else ItemCard.picture_of(sword_id)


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


func announce_special(key: String) -> void:
	_show_title(key, SPECIAL_TITLE_SECONDS)


func announce_boss(key: String) -> void:
	_show_title(key, BOSS_TITLE_SECONDS)


func _show_title(key: String, seconds: float) -> void:
	_title.text = key
	_title.modulate.a = 1.0
	var tween := create_tween().set_ignore_time_scale(true)
	tween.tween_property(_title, "modulate:a", 0.0, seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
