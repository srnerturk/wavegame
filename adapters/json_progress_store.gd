class_name JsonProgressStore
extends ProgressStore
## Keeps progress in one JSON file. A file it cannot read is set aside, never overwritten.

const VERSION := 1
const BACKUP_SUFFIX := ".backup"
const DRAFT_SUFFIX := ".draft"

var _path: String


func _init(path: String) -> void:
	_path = path


func load_progress() -> Progress:
	if not FileAccess.file_exists(_path):
		return Progress.new()
	var progress := _parse(FileAccess.get_file_as_string(_path))
	if progress == null:
		DirAccess.rename_absolute(_path, _path + BACKUP_SUFFIX)
		return Progress.new()
	return progress


## Written beside the old file first: a crash halfway leaves the old one whole.
func save_progress(progress: Progress) -> void:
	var file := FileAccess.open(_path + DRAFT_SUFFIX, FileAccess.WRITE)
	if file == null:
		push_warning("Progress could not be saved: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify({
		"version": VERSION, "best_score": progress.best_score, "tallies": progress.tallies,
	}, "\t"))
	file.close()
	DirAccess.rename_absolute(_path + DRAFT_SUFFIX, _path)


## Returns null when the text is not progress of a version this game knows.
func _parse(text: String) -> Progress:
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return null
	var data: Dictionary = json.data
	var is_whole: bool = (
		data.get("version") is float and data["version"] <= VERSION
		and data.get("best_score") is float and data.get("tallies") is Dictionary
	)
	if not is_whole:
		return null
	var tallies: Dictionary[StringName, int] = {}
	for id: String in data["tallies"]:
		if not data["tallies"][id] is float:
			return null
		tallies[StringName(id)] = int(data["tallies"][id])
	return Progress.new(int(data["best_score"]), tallies)
