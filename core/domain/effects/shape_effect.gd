@abstract
class_name ShapeEffect
extends RefCounted
## Changes which beams a swing releases.

## Effects run in this order, whatever order the items were bought in.
enum Order { REACH, FORK, MIRROR }


@abstract func order() -> Order


@abstract func apply(swing: Swing, walls: WallProbe) -> Swing
