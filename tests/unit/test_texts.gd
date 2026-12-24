extends GutTest
## The game says everything in both languages.

const TEXTS := "res://content/text/strings.csv"

var _rows: Array[PackedStringArray] = []


func before_all() -> void:
	var file := FileAccess.open(TEXTS, FileAccess.READ)
	while not file.eof_reached():
		var row := file.get_csv_line()
		if not row[0].is_empty():
			_rows.append(row)


func test_there_is_a_column_for_every_language() -> void:
	assert_eq(Array(_rows[0]), ["keys"] + Array(Settings.LANGUAGES))


func test_no_text_is_missing() -> void:
	var seen := {}
	for row in _rows:
		assert_eq(row.size(), Settings.LANGUAGES.size() + 1, row[0])
		for text in row:
			assert_ne(text.strip_edges(), "", row[0])
		assert_false(seen.has(row[0]), "%s is there twice" % row[0])
		seen[row[0]] = true


func test_both_languages_leave_room_for_the_same_numbers() -> void:
	for row in _rows:
		assert_eq(row[2].count("%d"), row[1].count("%d"), row[0])


func test_both_languages_are_in_the_game() -> void:
	for language in Settings.LANGUAGES:
		var texts := TranslationServer.get_translation_object(language)
		assert_eq(texts.locale, language)
		assert_ne(texts.get_message("RETRY"), &"")
