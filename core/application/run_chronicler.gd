class_name RunChronicler
extends RefCounted
## Writes down where a run went and what hurt the player on the way.

var _run: RunSession
var _diary: RunDiary
var _record := RunRecord.new()
## Null between two rooms.
var _room: RunRecord.RoomRecord
var _last_source := &""
var _is_written := false


func _init(run: RunSession, sword_id: StringName, diary: RunDiary) -> void:
	_run = run
	_diary = diary
	_record.chapter = run.chapter.id
	_record.level = run.difficulty.level
	_record.sword = sword_id
	run.player_hurt.connect(_on_player_hurt)
	run.room_survived.connect(_close_room)
	run.critical_landed.connect(func() -> void: _record.criticals += 1)
	run.ended.connect(_on_run_ended)


func tick(delta: float) -> void:
	if _run.state == RunSession.State.FIGHTING:
		_current_room().seconds += delta


## The player goes away. Not worth a line before the first room is won.
func leave() -> void:
	if not _record.rooms.is_empty() and _record.rooms[0] != _room:
		_write(RunRecord.Outcome.LEFT)


func _on_player_hurt(source: StringName, hearts: int) -> void:
	var lost := _current_room().hearts_lost
	lost[source] = lost.get(source, 0) + hearts
	_last_source = source


func _on_run_ended() -> void:
	if not _run.did_win:
		_record.slain_by = _last_source
	_write(RunRecord.Outcome.WON if _run.did_win else RunRecord.Outcome.DIED)


func _current_room() -> RunRecord.RoomRecord:
	if _room == null:
		_room = RunRecord.RoomRecord.new(_run.room_number, _run.layout, _run.is_boss_fight)
		_record.rooms.append(_room)
	return _room


func _close_room() -> void:
	_current_room().gold = _run.wallet.balance
	_room = null


func _write(outcome: RunRecord.Outcome) -> void:
	if _is_written:
		return
	_is_written = true
	if _room:
		_close_room()
	_record.outcome = outcome
	_record.score = _run.total_score
	for item in _run.inventory.items:
		_record.items.append(item.id)
	_diary.write(_record)
