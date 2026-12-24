extends GutTest
## Screens come and go softly, without making anybody wait.

const SHOP := "res://game/shop/reward_screen.tscn"

var stage: Node
var screen: CanvasLayer


func before_each() -> void:
	stage = Node.new()
	add_child_autofree(stage)
	screen = load(SHOP).instantiate()
	stage.add_child(screen)


func after_each() -> void:
	get_tree().paused = false


func _center() -> Control:
	return screen.get_node("Center")


func test_a_screen_fades_in_even_while_the_game_is_paused() -> void:
	get_tree().paused = true
	screen.show()
	assert_lt(_center().modulate.a, 0.1)
	# The clock of the tests stands still in a pause, this one does not.
	await get_tree().create_timer(Backdrop.SECONDS + 0.1, true).timeout
	assert_eq(_center().modulate.a, 1.0)


func test_a_closed_screen_is_gone_at_once_and_leaves_a_shade_that_fades() -> void:
	assert_eq(stage.get_child_count(), 1, "one that was never open leaves nothing")
	screen.show()
	await wait_seconds(Backdrop.SECONDS + 0.1)
	screen.hide()
	assert_false(screen.visible)
	assert_eq(stage.get_child_count(), 2)
	await wait_seconds(Backdrop.SECONDS + 0.1)
	assert_eq(stage.get_child_count(), 1)
