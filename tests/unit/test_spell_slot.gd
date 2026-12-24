extends GutTest

var slot: SpellSlot


func before_each() -> void:
	slot = SpellSlot.new()


func test_an_empty_slot_casts_nothing() -> void:
	assert_false(slot.is_ready)
	assert_false(slot.try_spend())


func test_a_new_spell_is_ready_at_once() -> void:
	slot.learn(Spell.find(Spell.ICE_WAVE))
	assert_true(slot.is_ready)
	assert_eq(slot.ratio, 1.0)


func test_a_spell_needs_twelve_seconds_to_return() -> void:
	slot.learn(Spell.find(Spell.ICE_WAVE))
	assert_true(slot.try_spend())
	assert_false(slot.try_spend())
	slot.tick(6.0)
	assert_almost_eq(slot.ratio, 0.5, 0.001)
	slot.tick(5.9)
	assert_false(slot.is_ready)
	slot.tick(0.11)
	assert_true(slot.try_spend())
