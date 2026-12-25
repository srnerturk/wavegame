extends GutTest
## Whatever is in the file, the game opens.

var folder := OS.get_temp_dir().path_join("isik_kilici_test_%d" % OS.get_process_id())
var path := folder.path_join("progress.json")

var store: JsonProgressStore


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	_clean()
	store = JsonProgressStore.new(path)


func after_all() -> void:
	_clean()
	DirAccess.remove_absolute(folder)


func _clean() -> void:
	for file in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))


func _write(text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _assert_starts_anew_and_keeps(text: String) -> void:
	var progress := store.load_progress()
	assert_eq(progress.best_score, 0)
	assert_eq(progress.unlocked_items().size(), 10)
	assert_eq(FileAccess.get_file_as_string(path + JsonFile.BACKUP_SUFFIX), text)


func test_what_was_saved_comes_back() -> void:
	var progress := Progress.new()
	progress.offer_score(41_250)
	progress.advance(GoalCatalog.find(GoalCatalog.SLAYER), 640)
	progress.advance(GoalCatalog.find(GoalCatalog.BOSS_MET), 1)
	store.save_progress(progress)
	var loaded := JsonProgressStore.new(path).load_progress()
	assert_eq(loaded.best_score, 41_250)
	assert_eq(loaded.tallies, progress.tallies)
	assert_true(loaded.is_unlocked(&"spear"))


func test_saving_again_replaces_the_file() -> void:
	var progress := Progress.new()
	for score in [100, 200]:
		progress.offer_score(score)
		store.save_progress(progress)
	assert_eq(store.load_progress().best_score, 200)
	assert_eq(DirAccess.get_files_at(folder).size(), 1)


func test_without_a_file_it_starts_anew() -> void:
	assert_eq(store.load_progress().best_score, 0)
	assert_eq(DirAccess.get_files_at(folder).size(), 0)


func test_a_damaged_file_is_kept_aside(
	text: String = use_parameters([
		"", "{\"version\": 1, \"best", "[1, 2]", "{\"best_score\": 5}",
		"{\"version\": 1, \"best_score\": \"many\", \"tallies\": {}}",
		"{\"version\": 1, \"best_score\": 5, \"tallies\": [3]}",
		"{\"version\": 1, \"best_score\": 5, \"tallies\": {\"slayer\": null}}",
		"{\"version\": 1, \"best_score\": 5, \"tallies\": {}, \"seen_scenes\": [4]}",
	])
) -> void:
	_write(text)
	_assert_starts_anew_and_keeps(text)


func test_a_file_from_a_newer_game_is_kept_aside() -> void:
	var text := "{\"version\": 99, \"best_score\": 5, \"tallies\": {}}"
	_write(text)
	_assert_starts_anew_and_keeps(text)


func test_scenes_already_seen_come_back() -> void:
	var progress := Progress.new()
	progress.remember_seen(Story.GOLEM_RISES)
	store.save_progress(progress)
	assert_eq(store.load_progress().seen_scenes, [Story.GOLEM_RISES] as Array[StringName])


## There were spells once, and the first of them left a mark.
func test_a_file_from_the_days_of_the_spells_opens() -> void:
	_write('{"version": 1, "best_score": 900, "tallies": {}, "seen_scenes": ["prologue", "spell_key_shown"]}')
	var progress := store.load_progress()
	assert_eq(progress.best_score, 900)
	assert_true(progress.has_seen(Story.PROLOGUE))


func test_a_file_from_before_the_story_keeps_what_was_achieved() -> void:
	_write('{"version": 1, "best_score": 900, "tallies": {}}')
	var progress := store.load_progress()
	assert_eq(progress.best_score, 900)
	assert_false(progress.has_seen(Story.GOLEM_RISES))


func test_opened_levels_are_kept() -> void:
	var progress := Progress.new()
	progress.beat_level(ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS), 3)
	store.save_progress(progress)
	var loaded := JsonProgressStore.new(path).load_progress()
	assert_eq(loaded.open_level(ChapterCatalog.find(ChapterCatalog.FROZEN_RAMPARTS)), 4)
	assert_eq(loaded.open_level(ChapterCatalog.first()), 1)


func test_the_last_level_and_the_look_of_the_knight_are_kept() -> void:
	var progress := Progress.new()
	progress.beat_level(ChapterCatalog.first(), Difficulty.HIGHEST)
	progress.wear(&"look_ember")
	store.save_progress(progress)
	var loaded := JsonProgressStore.new(path).load_progress()
	assert_eq(loaded.beaten_level(ChapterCatalog.first()), Difficulty.HIGHEST)
	assert_eq(loaded.look, &"look_ember")


func test_wax_and_candles_are_kept() -> void:
	var progress := Progress.new()
	progress.earn_wax(40)
	progress.light(StrengthCatalog.HEART)
	store.save_progress(progress)
	var loaded := JsonProgressStore.new(path).load_progress()
	assert_eq(loaded.wax, 10)
	assert_eq(loaded.strengths.step_of(StrengthCatalog.HEART), 1)


func test_a_file_from_before_the_levels_opens() -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string('{"version": 1, "best_score": 70, "tallies": {"boss_slain": 1}}')
	file.close()
	var progress := store.load_progress()
	assert_eq(progress.best_score, 70)
	assert_eq(progress.open_level(ChapterCatalog.first()), 2)
