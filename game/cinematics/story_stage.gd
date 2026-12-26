class_name StoryStage
extends Node3D
## Tells the scenes of the story, each only the first time, and lets the player go on or skip them.
## Whatever comes after a scene is called when it is over, skipped or already known.

signal heard(sound: StringName)

## By chapter.
const TALES: Dictionary[StringName, ChapterTale] = {
	ChapterCatalog.CRYPT: preload("res://content/story/crypt.tres"),
	ChapterCatalog.FADING_CATHEDRAL: preload("res://content/story/fading_cathedral.tres"),
	ChapterCatalog.FROZEN_RAMPARTS: preload("res://content/story/frozen_ramparts.tres"),
	ChapterCatalog.SUNKEN_LIBRARY: preload("res://content/story/sunken_library.tres"),
	ChapterCatalog.BROKEN_PALACE: preload("res://content/story/broken_palace.tres"),
}
const PICTURES := preload("res://game/cinematics/picture_scene.tscn")
## How high above the floor their words appear.
const BOSS_HEIGHTS: Dictionary[StringName, float] = {
	EnemyCatalog.GRAVEDIGGER: 2.9, EnemyCatalog.EMBER_GOLEM: 3.4, EnemyCatalog.DAWNLESS_COMMANDER: 3.0,
	EnemyCatalog.SHADOW_SAGE: 3.2, EnemyCatalog.CROWNED_KING: 3.2,
}
const KNIGHT_HEIGHT := 2.1
const SCORE_DB := -5.0
const SCORE_FADE_SECONDS := 0.5
const PROMPT := preload("res://game/cinematics/skip_prompt.tscn")

@export var camera: IsoCamera
@export var camera_shake: CameraShake
@export var special_stage: SpecialStage
@export var hud: RunHud
@export var player: Player

var is_telling: bool:
	get:
		return _prompt != null

var _progress: Progress
var _store: ProgressStore
var _prompt: SkipPrompt
var _then: Callable
## Clears away whatever is on stage now.
var _leave: Callable
## What a key does now: the next picture, the next sentence, the next step of a scene.
var _go_on: Callable
var _conversation: Conversation
## What is said in the middle of the fight.
var _calls: Conversation
var _boss: Boss
var _boss_kind: StringName
var _have_met := false
## The music that joins a finale and the pictures after it.
var _score: AudioStreamPlayer


func prepare(progress: Progress, store: ProgressStore) -> void:
	_progress = progress
	_store = store


## A chapter without a tale is only played.
func tell_opening(chapter: StringName, then: Callable) -> void:
	if not TALES.has(chapter):
		then.call()
		return
	_take_stage(then)
	_show_pictures(TALES[chapter].opening)


## The boss may enter when it rises. It talks before it fights.
func tell_entrance(chapter: StringName, room: Room, rise: Callable, then: Callable) -> void:
	var tale: ChapterTale = TALES.get(chapter)
	if tale == null or not _is_new(tale.entrance_id):
		_have_met = tale != null
		rise.call()
		then.call()
		return
	_begin(tale.entrance_id, func() -> void:
		if _boss:
			_boss.talk(false)
		then.call())
	var scene: BossEntrance = tale.entrance.instantiate()
	scene.prepare(room, camera_shake, special_stage)
	scene.rising.connect(rise)
	scene.heard.connect(heard.emit)
	scene.over.connect(func() -> void:
		scene.focus.global_position = (_boss.global_position + player.global_position) / 2.0
		_boss.talk(true)
		_let_talk(TalkCatalog.meeting(_boss_kind), Speaker.new(_boss, BOSS_HEIGHTS[_boss_kind]), _end))
	_leave = scene.leave
	# There is nobody to talk to until the boss has come.
	_go_on = func() -> void:
		if _boss or not scene.has_risen:
			scene.advance()
	add_child(scene)
	camera.target = scene.focus


## Who has met the knight before only calls out to it.
func boss_arrived(boss: Boss, kind: StringName) -> void:
	_boss = boss
	_boss_kind = kind
	boss.tree_exiting.connect(_hush)
	if boss is CrownedKing:
		var king := boss as CrownedKing
		king.stood_up.connect(func() -> void: _call_out(TalkCatalog.king_stands()))
		king.light_flowed_back.connect(
			func() -> void: _call_out(TalkCatalog.king_sees()), CONNECT_ONE_SHOT)
	if _have_met:
		_call_out(TalkCatalog.greeting_again(kind, EngineRandomSource.new(randi())))


## Its light rises where the boss fell, and still speaks with its voice. Who only gave up speaks for himself.
func tell_ending(chapter: Chapter, room: Room, place: Vector3, then: Callable) -> void:
	if not TALES.has(chapter.id):
		then.call()
		return
	var tale := TALES[chapter.id]
	if not _begin(tale.ending_id, then):
		return
	var scene := _farewell(tale, room)
	scene.position = place
	scene.heard.connect(heard.emit)
	scene.risen.connect(func() -> void:
		_let_talk(TalkCatalog.farewell(chapter.boss), Speaker.new(scene.focus, scene.voice_height), func() -> void:
			_go_on = scene.advance
			_prompt.wait_again()
			_play_score(tale.finale_music)
			scene.fly()))
	scene.over.connect(func() -> void:
		camera.target = player
		scene.leave()
		if tale.ending == null:
			_end()
			return
		_show_pictures(tale.ending, _end if tale.mouths.is_empty() else _say_last_words))
	_leave = scene.leave
	_go_on = scene.advance
	add_child(scene)
	camera.target = scene.focus


func _play_score(music: AudioStream) -> void:
	if music == null:
		return
	_score = AudioStreamPlayer.new()
	_score.stream = music
	_score.volume_db = SCORE_DB
	_score.bus = &"Music"
	add_child(_score)
	_score.play()


func _end_score() -> void:
	if _score == null:
		return
	var farewell := _score.create_tween()
	farewell.tween_property(_score, "volume_db", Soundboard.SILENT_DB, SCORE_FADE_SECONDS)
	farewell.tween_callback(_score.queue_free)
	_score = null


func _farewell(tale: ChapterTale, room: Room) -> BossFarewell:
	if is_instance_valid(_boss) and _boss.gives_up:
		return LastWords.create(_boss)
	if tale.finale == null:
		return ShardRise.create(player.sword_place())
	var scene: GivenLight = tale.finale.instantiate()
	scene.prepare(player, room, special_stage)
	return scene


## Over the last picture, which stays until they are done.
func _say_last_words() -> void:
	var mouths := TALES[ChapterCatalog.BROKEN_PALACE].mouths
	var speakers: Dictionary[StringName, Speaker] = {}
	for who in mouths:
		speakers[who] = PicturedSpeaker.new(mouths[who])
	_converse(TalkCatalog.last_words(), speakers, _end)


## The fight goes on meanwhile, and new words take the place of old ones.
func _call_out(talk: Talk) -> void:
	_hush()
	_calls = Conversation.create(talk, {
		_boss_kind: Speaker.new(_boss, BOSS_HEIGHTS[_boss_kind]), Talk.KNIGHT: Speaker.new(player, KNIGHT_HEIGHT),
	}, false)
	add_child(_calls)


func _hush() -> void:
	if is_instance_valid(_calls):
		_calls.queue_free()


func _let_talk(talk: Talk, other: Speaker, then: Callable) -> void:
	_converse(talk, {
		talk.lines[0].speaker: other, Talk.KNIGHT: Speaker.new(player, KNIGHT_HEIGHT),
	}, then)


func _converse(talk: Talk, speakers: Dictionary[StringName, Speaker], then: Callable) -> void:
	_conversation = Conversation.create(talk, speakers, true)
	_conversation.over.connect(func() -> void:
		_conversation = null
		then.call())
	_go_on = _conversation.advance
	_prompt.wait_again()
	add_child(_conversation)


func _is_new(scene: StringName) -> bool:
	return not _progress.has_seen(scene)


## Goes straight on when the scene is known, and returns whether it is to be told.
func _begin(scene: StringName, then: Callable) -> bool:
	if not _is_new(scene):
		then.call()
		return false
	_progress.remember_seen(scene)
	_store.save_progress(_progress)
	_take_stage(then)
	return true


func _take_stage(then: Callable) -> void:
	_then = then
	_prompt = PROMPT.instantiate()
	_prompt.advanced.connect(func() -> void: _go_on.call())
	_prompt.skipped.connect(_end)
	add_child(_prompt)
	hud.hide()
	Music.play(MusicPlayer.Mood.SILENT)


func _show_pictures(reel: StoryReel, then := _end) -> void:
	var scene: PictureScene = PICTURES.instantiate()
	scene.reel = reel
	scene.over.connect(then)
	_leave = scene.leave
	_go_on = scene.advance
	add_child(scene)


func _end() -> void:
	_prompt.queue_free()
	_prompt = null
	if _conversation:
		_conversation.queue_free()
		_conversation = null
	_end_score()
	_leave.call()
	camera.target = player
	hud.show()
	_then.call()
