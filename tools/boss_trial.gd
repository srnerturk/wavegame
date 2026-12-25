class_name BossTrial
## Leads a run that has just begun straight to its boss. For tests, bots and pictures: the game itself has no such way.

const ITEMS := 6


static func begin(run: Run) -> void:
	var items := ItemCatalog.all()
	items.shuffle()
	for item: Item in items.slice(0, ITEMS):
		run._session.inventory.add(item)
	run._session.spells.learn(Spell.all().pick_random())
	run._session.skip_to_boss()
	run._enter_room()
