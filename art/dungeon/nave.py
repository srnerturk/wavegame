"""The hall as part of a cathedral: walls whose light the game kindles, their stained glass, and the
nave that stands around it in the mist."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from hall import *  # noqa: E402,F403
from hall import NORTH, ROSE, WEST, WINDOWS  # noqa: E402

GOLDEN = ("glass_amber", "glass_honey", "glass_amber", "glass_ruby")
VIOLET = ("glass_plum", "glass_lilac", "glass_plum", "glass_amber")
LEAD = 0.017
# How far the nave reaches down into the mist.
DEEP = -9.0
chance = random.Random(11)


def clipped(outline, near, far):
    """What of a convex outline lies closer to one point than to another."""
    middle = ((near[0] + far[0]) / 2, (near[1] + far[1]) / 2)
    way = (far[0] - near[0], far[1] - near[1])
    side = lambda p: (p[0] - middle[0]) * way[0] + (p[1] - middle[1]) * way[1]
    kept = []
    for a, b in zip(outline, outline[1:] + outline[:1]):
        sa, sb = side(a), side(b)
        if sa <= 0:
            kept.append(a)
        if sa * sb < 0:
            t = sa / (sa - sb)
            kept.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
    return kept


def shards(outline, count):
    """Breaks an outline into uneven pieces of about the same size, with room for the lead between them."""
    us, hs = [p[0] for p in outline], [p[1] for p in outline]
    anywhere = lambda: (chance.uniform(min(us), max(us)), chance.uniform(min(hs), max(hs)))
    seeds = [anywhere() for _ in range(count)]
    for _ in range(3):
        pieces = [piece for piece in (cell(outline, seeds, i) for i in range(len(seeds))) if len(piece) > 2]
        seeds = [(sum(p[0] for p in piece) / len(piece), sum(p[1] for p in piece) / len(piece)) for piece in pieces]
    for i, seed in enumerate(seeds):
        piece = cell(outline, seeds, i)
        reach = min(math.dist(p, seed) for p in piece)
        share = max(0.5, 1 - LEAD / max(reach, 0.01))
        yield seed, [(seed[0] + (u - seed[0]) * share, seed[1] + (h - seed[1]) * share) for u, h in piece]


def cell(outline, seeds, i):
    for j, other in enumerate(seeds):
        if j != i and len(outline) > 2:
            outline = clipped(outline, seeds[i], other)
    return outline


def glass():
    """Golden above and violet below, like dusk. No two panes are alike."""
    for wall, u, low, half, tall in WINDOWS:
        outline = shifted(pointed(half - 0.02, tall - half * 1.5, half * 1.5 - 0.02, 5, 0.02)[:-1], u, low)
        outline.append((u + half - 0.02, low + 0.02))
        for (_, h), piece in shards(outline, round(tall * 11)):
            dusk = (h - low) / tall + chance.uniform(-0.25, 0.25)
            pane(chance.choice(GOLDEN if dusk > 0.5 else VIOLET), wall, piece, 0.075)
    u, h, r = ROSE
    ring_of = [(u + r * 0.96 * math.cos(i * PI / 8), h + r * 0.96 * math.sin(i * PI / 8)) for i in range(16)]
    for (a, b), piece in shards(ring_of, 26):
        near = math.dist((a, b), (u, h)) < r * 0.45
        pane(chance.choice(GOLDEN if near else VIOLET), NORTH, piece, 0.075)


class FarStones(Stones):
    """Seen from afar through mist, a stone needs no rounded edges."""

    CHIPPED = 0
    RINGS = ((0.0, 0.0, 1.0),)
    LONG = 100


def column(x, y, top):
    lathe("stone_pale", [(0.62, DEEP), (0.62, top - 0.7), (0.5, top - 0.62), (0.5, top - 0.5), (0.8, top - 0.12), (0.8, top)], (x, y, 0), n=7, sharp=30)
    for i in range(4):
        a = PI / 4 + i * PI / 2
        tube("stone", (x + 0.6 * math.cos(a), y + 0.6 * math.sin(a), DEEP), (x + 0.6 * math.cos(a), y + 0.6 * math.sin(a), top - 0.7), 0.15, 0.15, 5)


def arcade(wall, begin, count, step, top, windows=False):
    """A row of columns with pointed arches that carry a ledge."""
    stones = FarStones("stone_pale", int(top * 10) + count)
    rise = step * 0.42
    spring = top - rise - 0.75
    for i in range(count + 1):
        column(*wall.at(begin + i * step, 0)[:2], spring + 0.1)
    for i in range(count):
        u = begin + (i + 0.5) * step
        half = step / 2
        inner = pointed(half - 0.75, spring, rise, 5)[1:-1]
        outer = pointed(half - 0.1, spring, rise + 0.6, 5)[1:-1]
        arch(stones, wall, (u, 0), inner, outer, -0.35, 0.35)
        if windows:
            for side in (-0.62, 0.62):
                outline = shifted(pointed(0.42, 3.6, 0.7, 4)[:-1], u + side, spring - 5.2)
                outline.append((u + side + 0.42, spring - 5.2))
                for (_, h), piece in shards(outline, 9):
                    pane(chance.choice(GOLDEN if h > spring - 3.2 + chance.uniform(-1, 1) else VIOLET), wall, piece, -0.5)
    long = count * step
    stones.solid(wall.outline([(begin - 0.8, top - 0.3), (begin + long + 0.8, top - 0.3), (begin + long + 0.8, top), (begin - 0.8, top)], -0.5),
                 wall.outline([(begin - 0.8, top - 0.3), (begin + long + 0.8, top - 0.3), (begin + long + 0.8, top), (begin - 0.8, top)], 0.5))
    stones.build()


def nave():
    """Before the low walls everything stays low, or it would hide the fight. Behind the tall ones it soars."""
    for s, top in ((5.5, 0.4), (11.5, 5.4)):
        arcade(Wall((0, -HALF_Y - 0.5 - s, 0), (1, 0, 0), (0, 1, 0)), -13, 6, 5.0, top - 0.6)
        arcade(Wall((HALF_X + 0.5 + s, 0, 0), (0, 1, 0), (-1, 0, 0)), -10, 5, 5.0, top - 0.6)
    arcade(Wall((0, HALF_Y + 6, 0), (1, 0, 0), (0, -1, 0)), -14, 6, 5.0, 6.5, windows=True)
    arcade(Wall((-HALF_X - 6, 0, 0), (0, 1, 0), (1, 0, 0)), -16, 6, 5.0, 6.5, windows=True)


if __name__ == "__main__":
    for name, build in (("walls", walls), ("glass", glass), ("nave", nave)):
        start(has_stone=True)
        build()
        finish("dungeon/" + name)
