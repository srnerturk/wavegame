extends GutTest
## Who says what, in which order, and how the candle maker's story goes on from run to run.

const CHAPTERS := [
	ChapterCatalog.FADING_CATHEDRAL, ChapterCatalog.FROZEN_RAMPARTS, ChapterCatalog.SUNKEN_LIBRARY,
	ChapterCatalog.BROKEN_PALACE]
const FIRST_ROOM := 1
const LATER_ROOM := 4
## Longer ones do not fit into a bubble.
const LONGEST_LINE := 80

var progress: Progress
var random: ScriptedRandom


func before_each() -> void:
	progress = Progress.new()
	random = ScriptedRandom.new([1])


func _next(chapter: StringName, room: int) -> Talk:
	return CandleMakerVisits.next_talk(chapter, room, progress, random)


func test_he_waits_in_three_rooms() -> void:
	var rooms := range(1, 9).filter(CandleMakerVisits.waits_in)
	assert_eq(rooms, [1, 4, 6])


func test_he_greets_in_the_first_room_and_chats_later(chapter: StringName = use_parameters(CHAPTERS)) -> void:
	assert_same(_next(chapter, FIRST_ROOM), TalkCatalog.greetings(chapter)[0])
	assert_same(_next(chapter, LATER_ROOM), TalkCatalog.chats(chapter)[0])


func test_a_talk_comes_again_until_it_was_heard_to_the_end() -> void:
	var first: Talk = _next(CHAPTERS[0], LATER_ROOM)
	assert_same(_next(CHAPTERS[0], LATER_ROOM), first)
	progress.remember_seen(first.id)
	assert_same(_next(CHAPTERS[0], LATER_ROOM), TalkCatalog.chats(CHAPTERS[0])[1])


func test_when_all_is_told_only_a_few_words_are_left(room: int = use_parameters([FIRST_ROOM, LATER_ROOM])) -> void:
	for talk in TalkCatalog.greetings(CHAPTERS[0]) + TalkCatalog.chats(CHAPTERS[0]):
		progress.remember_seen(talk.id)
	var words := _next(CHAPTERS[0], room)
	assert_same(words, TalkCatalog.small_talk()[1])
	assert_eq(words.lines.size(), 1)
	assert_false(words.is_story)


func test_every_boss_has_something_to_say() -> void:
	for chapter in ChapterCatalog.all() + [ChapterCatalog.prologue()]:
		assert_same(TalkCatalog.meeting(chapter.boss).lines[0].speaker, chapter.boss)
		assert_gt(TalkCatalog.farewell(chapter.boss).lines.size(), 1)
	for chapter in ChapterCatalog.all():
		assert_eq(TalkCatalog.greeting_again(chapter.boss, random).lines.size(), 1)


## In the middle of the fight, and in every one of them.
func test_the_king_and_the_knight_talk_while_they_fight() -> void:
	for talk: Talk in [TalkCatalog.king_stands(), TalkCatalog.king_sees()]:
		assert_eq(talk.lines.map(func(line: Talk.Line) -> StringName: return line.speaker),
			[EnemyCatalog.CROWNED_KING, Talk.KNIGHT])
		assert_false(talk.is_story)


## The candle maker tells about the page in his chats.
func test_the_sage_answers_where_the_last_piece_is_and_why_he_tore_the_page() -> void:
	var speakers := TalkCatalog.farewell(EnemyCatalog.SHADOW_SAGE).lines.map(
		func(line: Talk.Line) -> StringName: return line.speaker)
	assert_eq(speakers.slice(3), [Talk.KNIGHT, EnemyCatalog.SHADOW_SAGE, EnemyCatalog.SHADOW_SAGE, EnemyCatalog.SHADOW_SAGE])


func test_the_candle_maker_has_the_last_word() -> void:
	var talk := TalkCatalog.last_words()
	assert_eq(talk.lines.size(), 5)
	assert_eq(talk.lines.back().speaker, Talk.CANDLE_MAKER)


func test_the_scenes_that_are_told_once_are_talks() -> void:
	for scene in Story.SCENES:
		assert_true(TalkCatalog.all().any(func(talk: Talk) -> bool: return talk.id == scene), scene)


func test_no_talk_is_there_twice() -> void:
	var ids := {}
	for talk in TalkCatalog.all():
		assert_false(ids.has(talk.id), talk.id)
		ids[talk.id] = true


func test_every_line_is_written_and_fits_into_a_bubble() -> void:
	for language in Settings.LANGUAGES:
		var texts := TranslationServer.get_translation_object(language)
		for talk in TalkCatalog.all():
			for line in talk.lines:
				var text := String(texts.get_message(line.text))
				assert_ne(text, "", line.text)
				assert_lte(text.length(), LONGEST_LINE, text)
				assert_ne(String(texts.get_message(line.speaker_name)), "", line.speaker_name)


func test_after_the_prologue_he_greets_with_something_new() -> void:
	var greetings := TalkCatalog.greetings(ChapterCatalog.FADING_CATHEDRAL)
	assert_same(TalkCatalog.introduction(), greetings[0])
	assert_eq(greetings.map(func(talk: Talk) -> StringName: return talk.id), [
		&"cathedral_greeting_1", &"cathedral_greeting_new_1", &"cathedral_greeting_2",
		&"cathedral_greeting_3", &"cathedral_greeting_4", &"cathedral_greeting_5"])
	progress.remember_seen(greetings[0].id)
	assert_eq(_next(ChapterCatalog.FADING_CATHEDRAL, FIRST_ROOM).id, &"cathedral_greeting_new_1")
