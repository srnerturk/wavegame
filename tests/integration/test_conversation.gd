extends GutTest
## Talks are shown in bubbles over those who speak.

const SCREEN := Vector2(1920, 1080)

var screen: SubViewport
var body: Node3D
var speakers: Dictionary[StringName, Speaker]

var _language := TranslationServer.get_locale()


func before_each() -> void:
	screen = SubViewport.new()
	screen.size = SCREEN
	screen.own_world_3d = true
	add_child_autofree(screen)
	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 0.0, 20.0)
	screen.add_child(camera)
	camera.make_current()
	body = Node3D.new()
	screen.add_child(body)
	speakers = {}
	for id: StringName in [Talk.KNIGHT, Talk.CANDLE_MAKER, EnemyCatalog.GRAVEDIGGER] + ChapterCatalog.all().map(func(c: Chapter) -> StringName: return c.boss):
		speakers[id] = Speaker.new(body, 1.0)


func after_each() -> void:
	TranslationServer.set_locale(_language)


func _begin(talk: Talk, waits_for_reader: bool) -> Conversation:
	var conversation := Conversation.create(talk, speakers, waits_for_reader)
	watch_signals(conversation)
	screen.add_child(conversation)
	return conversation


func _said(conversation: Conversation) -> String:
	return conversation._bubble._line.text


func test_it_waits_for_the_reader() -> void:
	var talk := TalkCatalog.meeting(EnemyCatalog.EMBER_GOLEM)
	var conversation := _begin(talk, true)
	for line in talk.lines:
		assert_eq(_said(conversation), line.text)
		assert_signal_not_emitted(conversation, "over")
		conversation.advance()
	assert_signal_emit_count(conversation, "over", 1)
	await wait_process_frames(2)
	assert_false(is_instance_valid(conversation))


func test_it_goes_on_by_itself() -> void:
	var talk := TalkCatalog.small_talk()[0]
	var conversation := _begin(talk, false)
	assert_true(await wait_for_signal(
		conversation.over, Conversation.seconds_for(tr(talk.lines[0].text)) + 1.0))


func test_every_bubble_holds_its_words_and_stays_on_the_screen() -> void:
	var places := [Vector3.ZERO, Vector3(-30.0, 14.0, 0.0), Vector3(30.0, -14.0, 0.0)]
	var picture := Rect2(Vector2.ZERO, SCREEN)
	for language in Settings.LANGUAGES:
		TranslationServer.set_locale(language)
		for talk in TalkCatalog.all():
			for line in talk.lines:
				var bubble := SpeechBubble.create(line, speakers[line.speaker])
				screen.add_child(bubble)
				assert_lte(bubble._text.get_line_count(), 3, line.text)
				var inside := Rect2(Vector2.ZERO, bubble.size)
				for label: Label in [bubble._name, bubble._text]:
					assert_true(inside.encloses(Rect2(label.position, label.size)), "%s: %s in %s" % [line.text, label.size, bubble.size])
				for place: Vector3 in places:
					body.position = place
					bubble._follow()
					assert_true(picture.encloses(Rect2(bubble.position, bubble.size)), line.text)
				bubble.free()


func test_the_tail_points_at_the_one_who_speaks() -> void:
	var bubble := SpeechBubble.create(TalkCatalog.small_talk()[0].lines[0], speakers[Talk.CANDLE_MAKER])
	screen.add_child(bubble)
	var mouth := screen.get_camera_3d().unproject_position(Vector3.UP)
	assert_almost_eq(bubble.position + bubble._tip, mouth, Vector2.ONE)
	assert_gt(Geometry2D.triangulate_polygon(bubble._outline()).size(), 0, "it can be drawn")
	bubble.free()


func test_whoever_is_only_drawn_can_speak_too() -> void:
	var line := TalkCatalog.last_words().lines[0]
	var bubble := SpeechBubble.create(line, PicturedSpeaker.new(Vector2(0.75, 0.5)))
	screen.add_child(bubble)
	assert_almost_eq(
		bubble.position + bubble._tip, SCREEN * Vector2(0.75, 0.5), Vector2(SpeechBubble.CORNER + 1.0, 1.0))
	bubble.free()


## Where they are in the last picture once the camera has come closer, in shares of the screen.
const DRAWN_FACES: Array[Rect2] = [Rect2(0.38, 0.085, 0.12, 0.245), Rect2(0.635, 0.37, 0.17, 0.32)]


func test_the_last_words_hide_no_face(language: String = use_parameters(["tr", "en"])) -> void:
	TranslationServer.set_locale(language)
	var mouths := StoryStage.TALES[ChapterCatalog.BROKEN_PALACE].mouths
	for line in TalkCatalog.last_words().lines:
		var bubble := SpeechBubble.create(line, PicturedSpeaker.new(mouths[line.speaker]))
		screen.add_child(bubble)
		for face in DRAWN_FACES:
			assert_false(
				Rect2(bubble.position, bubble.size).intersects(Rect2(face.position * SCREEN, face.size * SCREEN)), line.text)
		bubble.free()


func test_the_words_are_still_inside_a_moment_later() -> void:
	TranslationServer.set_locale("tr")
	var line := TalkCatalog.meeting(EnemyCatalog.DAWNLESS_COMMANDER).lines[5]
	var bubble := SpeechBubble.create(line, speakers[line.speaker])
	screen.add_child(bubble)
	await wait_process_frames(3)
	var drawn := bubble._text.get_line_count() * bubble._text.get_line_height()
	assert_gt(bubble._text.get_line_count(), 1)
	assert_lte(bubble._text.position.x + bubble._text.size.x, bubble.size.x)
	assert_lte(bubble._text.position.y + drawn, bubble.size.y)
	bubble.free()
