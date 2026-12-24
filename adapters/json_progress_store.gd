class_name JsonProgressStore
extends ProgressStore
## Keeps progress in one JSON file. A file it cannot read is set aside, never overwritten.

const VERSION := 1

var _file: JsonFile


func _init(path: String) -> void:
	_file = JsonFile.new(path)


func load_progress() -> Progress:
	if not _file.exists():
		return Progress.new()
	var progress := _parse(_file.read(VERSION))
	if progress == null:
		_file.set_aside()
		return Progress.new()
	return progress


func save_progress(progress: Progress) -> void:
	_file.write({
		"version": VERSION, "best_score": progress.best_score, "tallies": progress.tallies,
	})


## Returns null when the data is not progress.
func _parse(data: Dictionary) -> Progress:
	if not (data.get("best_score") is float and data.get("tallies") is Dictionary):
		return null
	var tallies: Dictionary[StringName, int] = {}
	for id: String in data["tallies"]:
		if not data["tallies"][id] is float:
			return null
		tallies[StringName(id)] = int(data["tallies"][id])
	return Progress.new(int(data["best_score"]), tallies)
