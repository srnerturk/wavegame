class_name SharedLight
## The knight's own effects share one amount of light, so that together they never drown a warning. Whoever comes
## first shines in full; everybody after that takes a share of the room that is left. What hurts the knight never
## asks here.
## Light is measured as brightness times the square metres it covers: an ordinary slash pours about 5.

const GROUP := &"shared_light"
## Above this the floor turns white around the knight, and red with it.
const MOST := 50.0
## One effect alone leaves room for others, however mighty it is.
const LARGEST := 30.0
## Below this nobody would see it any more.
const FAINTEST := 0.08
## What only adorns an effect is left out below this.
const ADORNED := 0.5
## How bright the light of a beam is on average.
const BEAM_BRIGHTNESS := 0.4

const _POURED := &"poured_light"


## How bright this effect may be, from 0 to 1. Zero means that it should not show at all.
## The effect has to be in the tree. It gives its room back after these seconds, or when it is gone.
static func claim(effect: Node, light: float, seconds: float, least := 0.0) -> float:
	var share := maxf(1.0 - poured(effect.get_tree()) / MOST, least)
	if share < FAINTEST:
		return 0.0
	effect.set_meta(_POURED, minf(light, LARGEST) * share)
	effect.add_to_group(GROUP)
	effect.create_tween().tween_callback(effect.remove_from_group.bind(GROUP)).set_delay(seconds)
	return share


## All the light that is shining now.
static func poured(tree: SceneTree) -> float:
	var sum := 0.0
	for effect in tree.get_nodes_in_group(GROUP):
		sum += effect.get_meta(_POURED)
	return sum


static func of_beam(beam: Beam, brightness := 1.0) -> float:
	return area_of(beam) * BEAM_BRIGHTNESS * brightness


static func of_circle(radius: float, brightness: float) -> float:
	return PI * radius * radius * brightness


static func area_of(beam: Beam) -> float:
	var size := BeamMesh.size_of(beam)
	var halves := 1
	if beam is LineBeam:
		halves = 2
	elif beam is TwinBeam:
		halves = 4
	return size.x * size.y * halves
