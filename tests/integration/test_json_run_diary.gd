extends GutTest
## One line for every run, so that a broken line spoils no other.

var path := OS.get_temp_dir().path_join("isik_kilici_diary_%d.jsonl" % OS.get_process_id())


func after_each() -> void:
	DirAccess.remove_absolute(path)


func _record(sword: StringName) -> RunRecord:
	var record := RunRecord.new()
	record.chapter = ChapterCatalog.FROZEN_RAMPARTS
	record.sword = sword
	record.outcome = RunRecord.Outcome.DIED
	record.slain_by = EnemyCatalog.SNOW_WOLF
	record.items = [ItemCatalog.ECHO]
	record.criticals = 7
	var room := RunRecord.RoomRecord.new(3, &"frozen_yard", false)
	room.seconds = 31.26
	room.hearts_lost = {EnemyCatalog.SNOW_WOLF: 5}
	record.rooms = [room]
	return record


func _lines() -> PackedStringArray:
	return FileAccess.get_file_as_string(path).strip_edges().split("\n")


func test_every_run_adds_a_line() -> void:
	JsonRunDiary.new(path).write(_record(&"dawn"))
	JsonRunDiary.new(path).write(_record(&"whip"))
	assert_eq(_lines().size(), 2)
	assert_eq(JSON.parse_string(_lines()[0])["sword"], "dawn")
	assert_eq(JSON.parse_string(_lines()[1])["sword"], "whip")


func test_a_line_tells_all_of_the_run() -> void:
	JsonRunDiary.new(path).write(_record(&"dawn"))
	var line: Dictionary = JSON.parse_string(_lines()[0])
	assert_eq(line["chapter"], "frozen_ramparts")
	assert_eq(int(line["criticals"]), 7)
	assert_eq(line["game"], ProjectSettings.get_setting("application/config/version"))
	assert_eq(line["outcome"], "died")
	assert_eq(line["slain_by"], "snow_wolf")
	assert_eq(line["items"], ["echo"])
	assert_eq(line["rooms"], [{
		"number": 3.0, "layout": "frozen_yard", "is_boss": false, "seconds": 31.3,
		"gold": 0.0, "hearts_lost": {"snow_wolf": 5.0}}])
