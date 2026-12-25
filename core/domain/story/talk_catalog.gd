class_name TalkCatalog
extends RefCounted
## Every talk of the story. The sentences themselves are in the texts.

const K := Talk.KNIGHT
const M := Talk.CANDLE_MAKER
const G := EnemyCatalog.EMBER_GOLEM
const C := EnemyCatalog.DAWNLESS_COMMANDER
const S := EnemyCatalog.SHADOW_SAGE
const WAYS_TO_GREET_AGAIN := 3
const SMALL_TALKS := 5

static var _greetings: Dictionary[StringName, Array] = {
	ChapterCatalog.FADING_CATHEDRAL: _series("cathedral_greeting", [[M, K, M, K], [M, K, M], [K, M, K], [M, K, M, K], [M, K, M]]),
	ChapterCatalog.FROZEN_RAMPARTS: _series("ramparts_greeting", [[K, M, K], [M, K, M], [M, K, M], [K, M, K, M]]),
	ChapterCatalog.SUNKEN_LIBRARY: _series("library_greeting", [[M, K, M], [K, M, K], [M, K, M], [K, M, K]]),
}
static var _chats: Dictionary[StringName, Array] = {
	ChapterCatalog.FADING_CATHEDRAL: _series("cathedral_chat", [
		[K, M, K, M], [K, M, K, M], [M, K, M], [K, M, K, M], [M, K, M, K], [M, K, M, K]]),
	ChapterCatalog.FROZEN_RAMPARTS: _series("ramparts_chat", [
		[K, M, K], [M, K, M], [K, M, K, M], [M, K, M, K], [K, M, K, M]]),
	ChapterCatalog.SUNKEN_LIBRARY: _series("library_chat", [
		[K, M, K, M], [M, K, M], [K, M, K, M], [K, M, K, M], [M, K, M]]),
}
## By boss.
static var _meetings: Dictionary[StringName, Talk] = {
	G: Talk.new(Story.GOLEM_RISES, [G, K, G, K, G, K]),
	C: Talk.new(Story.COMMANDER_RISES, [C, K, C, K, C, K]),
	S: Talk.new(Story.SAGE_RISES, [S, K, S, K, S, K]),
}
static var _farewells: Dictionary[StringName, Talk] = {
	G: Talk.new(Story.GOLEM_FALLS, [G, K, G, K, G, K]),
	C: Talk.new(Story.COMMANDER_FALLS, [C, K, C, K, C, C]),
	S: Talk.new(Story.SAGE_FALLS, [S, K, S, K, S, S]),
}
static var _greetings_again: Dictionary[StringName, Array] = {
	G: _words("ember_golem_again", G, WAYS_TO_GREET_AGAIN),
	C: _words("dawnless_commander_again", C, WAYS_TO_GREET_AGAIN),
	S: _words("shadow_sage_again", S, WAYS_TO_GREET_AGAIN),
}
static var _small_talk: Array[Talk] = _words("small_talk", M, SMALL_TALKS)


static func greetings(chapter: StringName) -> Array[Talk]:
	return _greetings.get(chapter, [] as Array[Talk])


static func chats(chapter: StringName) -> Array[Talk]:
	return _chats.get(chapter, [] as Array[Talk])


static func small_talk() -> Array[Talk]:
	return _small_talk


## Before the first fight with a boss.
static func meeting(boss: StringName) -> Talk:
	return _meetings[boss]


## After its first defeat.
static func farewell(boss: StringName) -> Talk:
	return _farewells[boss]


## What a boss calls out when both know each other.
static func greeting_again(boss: StringName, random: RandomSource) -> Talk:
	return _greetings_again[boss][random.pick_index(WAYS_TO_GREET_AGAIN)]


static func all() -> Array[Talk]:
	var talks: Array[Talk] = _small_talk.duplicate()
	talks.append_array(_meetings.values() + _farewells.values())
	for series: Array in _greetings.values() + _chats.values() + _greetings_again.values():
		talks.append_array(series)
	return talks


static func _series(id: String, speakers: Array) -> Array[Talk]:
	var talks: Array[Talk] = []
	for i in speakers.size():
		var names: Array[StringName] = []
		names.assign(speakers[i])
		talks.append(Talk.new("%s_%d" % [id, i + 1], names))
	return talks


static func _words(id: String, speaker: StringName, count: int) -> Array[Talk]:
	var talks: Array[Talk] = []
	for i in count:
		talks.append(Talk.new("%s_%d" % [id, i + 1], [speaker]).as_small_talk())
	return talks
