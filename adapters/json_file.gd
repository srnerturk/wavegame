class_name JsonFile
extends RefCounted
## One JSON file. What cannot be read is set aside, and a crash never leaves half a file.

const BACKUP_SUFFIX := ".backup"
const DRAFT_SUFFIX := ".draft"

var _path: String


func _init(path: String) -> void:
	_path = path


func exists() -> bool:
	return FileAccess.file_exists(_path)


## Empty when the file holds anything else than a JSON object of a version this game knows.
func read(newest_version: int) -> Dictionary:
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(_path)) != OK or not json.data is Dictionary:
		return {}
	var data: Dictionary = json.data
	var is_known: bool = data.get("version") is float and data["version"] <= newest_version
	return data if is_known else {}


## Written beside the old file first: a crash halfway leaves the old one whole.
func write(data: Dictionary) -> void:
	var file := FileAccess.open(_path + DRAFT_SUFFIX, FileAccess.WRITE)
	if file == null:
		push_warning("%s could not be saved: %s" % [_path, error_string(FileAccess.get_open_error())])
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	DirAccess.rename_absolute(_path + DRAFT_SUFFIX, _path)


func set_aside() -> void:
	DirAccess.rename_absolute(_path, _path + BACKUP_SUFFIX)
