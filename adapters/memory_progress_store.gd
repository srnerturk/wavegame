class_name MemoryProgressStore
extends ProgressStore
## Forgets everything with the run. For trials, tests and bots, where all of the game is open.

var _progress := Progress.complete()


func load_progress() -> Progress:
	return _progress


func save_progress(progress: Progress) -> void:
	_progress = progress
