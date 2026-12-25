extends GutTest
## Which boons there are, what a run holds of them, and which three the candle maker shows.

const Move := Boon.Move
const Element := Boon.Element


func _own(ids: Array[StringName]) -> BoonSet:
	var owned := BoonSet.new()
	for id in ids:
		owned.add(BoonCatalog.find(id))
	return owned


func _ids(boons: Array[Boon]) -> Array:
	return boons.map(func(boon: Boon) -> StringName: return boon.id)


func _moves(boons: Array[Boon]) -> Array:
	return boons.map(func(boon: Boon) -> Move: return boon.move)


func _swing(kind: Swing.Kind, is_finisher := false) -> Swing:
	return Swing.new([PlacedBeam.new(ArcBeam.new(3.0, 90.0, 10, is_finisher), Vector2.ZERO, Vector2.RIGHT)], kind)


func test_every_move_has_a_boon_of_every_element() -> void:
	assert_eq(BoonCatalog.basic().size(), 12)
	assert_eq(BoonCatalog.rare().size(), 4)
	assert_eq(BoonCatalog.all().size(), 16)
	var boon := BoonCatalog.find(&"throw_ice")
	assert_eq(boon.move, Move.THROW)
	assert_eq(boon.element, Element.ICE)
	assert_false(boon.is_rare)
	assert_true(BoonCatalog.find(BoonCatalog.EMBER_HEART).is_rare)
	assert_null(BoonCatalog.find(&"nothing"))


func test_a_set_knows_what_sits_on_a_move() -> void:
	var owned := _own([&"dash_fire", BoonCatalog.STILL_SNOW])
	assert_true(owned.has(&"dash_fire"))
	assert_false(owned.has(&"dash_ice"))
	assert_eq(owned.on(Move.DASH).id, &"dash_fire")
	assert_null(owned.on(Move.THROW))
	assert_null(owned.on(Move.NONE), "a rare one sits on no move")


func test_two_of_an_element_are_a_pair() -> void:
	var owned := _own([&"dash_fire", &"throw_ice"])
	assert_false(owned.is_paired(Element.FIRE))
	owned.add(BoonCatalog.find(&"special_fire"))
	assert_true(owned.is_paired(Element.FIRE))
	assert_false(owned.is_paired(Element.ICE))
	assert_false(_own([BoonCatalog.STILL_SNOW, BoonCatalog.EMBER_HEART]).is_paired(Element.NONE))


func test_every_blow_belongs_to_the_move_it_came_from() -> void:
	var owned := _own([&"finisher_fire", &"dash_ice", &"throw_spark", &"special_fire"])
	assert_eq(owned.behind(_swing(Swing.Kind.SLASH, true)).id, &"finisher_fire")
	assert_eq(owned.behind(_swing(Swing.Kind.DASH)).id, &"dash_ice")
	for kind: Swing.Kind in [Swing.Kind.THROWN, Swing.Kind.LANDING, Swing.Kind.PULL]:
		assert_eq(owned.behind(_swing(kind)).id, &"throw_spark")
	assert_eq(owned.behind(_swing(Swing.Kind.SPECIAL)).id, &"special_fire")


func test_ordinary_blows_and_echoes_carry_nothing() -> void:
	var owned := _own([&"finisher_fire"])
	assert_null(owned.behind(_swing(Swing.Kind.SLASH)))
	assert_null(owned.behind(_swing(Swing.Kind.ECHO, true)))


func test_three_different_moves_are_offered() -> void:
	for pick in 5:
		var options := BoonOffer.pick(BoonCatalog.basic(), BoonSet.new(), ScriptedRandom.new([pick, 1, 3]))
		assert_eq(options.size(), 3)
		for move: Move in _moves(options):
			assert_eq(_moves(options).count(move), 1)


func test_a_move_that_is_taken_is_not_offered_again() -> void:
	var owned := _own([&"finisher_fire", &"dash_ice"])
	for pick in 6:
		var options := BoonOffer.pick(BoonCatalog.basic(), owned, ScriptedRandom.new([pick]))
		assert_does_not_have(_moves(options), Move.FINISHER)
		assert_does_not_have(_moves(options), Move.DASH)


## Two moves are left by then, but a choice among three stays one.
func test_the_third_choice_fills_up_with_another_element() -> void:
	var options := BoonOffer.pick(BoonCatalog.basic(), _own([&"finisher_fire", &"dash_ice"]), ScriptedRandom.new())
	assert_eq(options.size(), 3)
	assert_eq(_ids(options).filter(func(id: StringName) -> bool: return _ids(options).count(id) > 1), [])


func test_a_rare_one_takes_one_of_the_three_places() -> void:
	var options := BoonOffer.pick(BoonCatalog.all(), BoonSet.new(), ScriptedRandom.new([0]))
	assert_eq(options.size(), 3)
	assert_eq(options.filter(func(boon: Boon) -> bool: return boon.is_rare).size(), 1)


func test_a_rare_one_does_not_come_every_time() -> void:
	var options := BoonOffer.pick(BoonCatalog.all(), BoonSet.new(), ScriptedRandom.new([1]))
	assert_eq(options.filter(func(boon: Boon) -> bool: return boon.is_rare).size(), 0)


func test_an_owned_rare_one_does_not_come_back() -> void:
	var owned := _own([BoonCatalog.EMBER_HEART])
	var known: Array[Boon] = BoonCatalog.basic()
	known.append(BoonCatalog.find(BoonCatalog.EMBER_HEART))
	assert_does_not_have(_ids(BoonOffer.pick(known, owned, ScriptedRandom.new([0]))), BoonCatalog.EMBER_HEART)


func test_only_open_ones_are_offered() -> void:
	var options := BoonOffer.pick([BoonCatalog.find(&"dash_fire")], BoonSet.new(), ScriptedRandom.new())
	assert_eq(_ids(options), [&"dash_fire"])
	assert_eq(BoonOffer.pick([], BoonSet.new(), ScriptedRandom.new()).size(), 0)
