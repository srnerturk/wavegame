class_name JsonRunDiary
extends RunDiary
## Adds one line of JSON to a file on this computer for every run. Nothing is sent anywhere.

const VERSION := 1

var _path: String


func _init(path: String) -> void:
	_path = path


func write(record: RunRecord) -> void:
	var is_new := not FileAccess.file_exists(_path)
	var file := FileAccess.open(_path, FileAccess.WRITE if is_new else FileAccess.READ_WRITE)
	if file == null:
		push_warning("%s could not be saved: %s" % [_path, error_string(FileAccess.get_open_error())])
		return
	file.seek_end()
	file.store_line(JSON.stringify(_describe(record)))


func _describe(record: RunRecord) -> Dictionary:
	return {
		"version": VERSION, "date": Time.get_datetime_string_from_system(),
		"game": ProjectSettings.get_setting("application/config/version"),
		"chapter": record.chapter, "level": record.level, "sword": record.sword,
		"outcome": (RunRecord.Outcome.find_key(record.outcome) as String).to_lower(),
		"slain_by": record.slain_by, "score": record.score, "criticals": record.criticals, "items": record.items,
		"rooms": record.rooms.map(_describe_room),
	}


func _describe_room(room: RunRecord.RoomRecord) -> Dictionary:
	return {
		"number": room.number, "layout": room.layout, "is_boss": room.is_boss,
		"seconds": snappedf(room.seconds, 0.1), "gold": room.gold, "hearts_lost": room.hearts_lost,
	}
