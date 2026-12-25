"""The hall that every room stands in: a floor, two tall walls behind the fight and two low ones."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from masonry import *  # noqa: E402,F403

HALF_X, HALF_Y = 10.0, 7.0
HIGH, LOW = 5.0, 0.86
NORTH = Wall((0, HALF_Y, 0), (1, 0, 0), (0, -1, 0))
WEST = Wall((-HALF_X, 0, 0), (0, 1, 0), (1, 0, 0))
SOUTH_INSIDE = Wall((0, -HALF_Y, 0), (1, 0, 0), (0, 1, 0))
SOUTH_OUTSIDE = Wall((0, -HALF_Y - 0.5, 0), (1, 0, 0), (0, -1, 0))
EAST_INSIDE = Wall((HALF_X, 0, 0), (0, 1, 0), (-1, 0, 0))
EAST_OUTSIDE = Wall((HALF_X + 0.5, 0, 0), (0, 1, 0), (1, 0, 0))
chance = random.Random(7)


def floor():
    """Slabs lie in mortar, a little uneven, just above its bed."""
    box("mortar", (0, 0, -0.072), (20, 14, 0.09), bevel=0)
    slabs = Slabs("slab", 3)
    shade = slab_shade(HALF_X, HALF_Y)
    y = -HALF_Y
    while y < HALF_Y - 0.01:
        deep = min(chance.uniform(0.85, 1.25), HALF_Y - y)
        if HALF_Y - y - deep < 0.5:
            deep = HALF_Y - y
        x = -HALF_X
        while x < HALF_X - 0.01:
            wide = chance.uniform(0.8, 1.7)
            if HALF_X - x - wide < 0.6:
                wide = HALF_X - x
            edge = max(abs(x + wide / 2) / HALF_X, abs(y + deep / 2) / HALF_Y)
            high = -chance.uniform(0.0, 0.014)
            for piece in broken(x, y, wide, deep, 0.016):
                slabs.solid([(*p, -0.07) for p in piece], [(*p, high) for p in piece], 1.2 - 0.3 * edge**3, 0.17, shade)
            x += wide
        y += deep
    slabs.build()


def broken(x, y, wide, deep, gap):
    """The outline of a slab. Sometimes it is broken in two."""
    corners = [(x + gap, y + gap), (x + wide - gap, y + gap), (x + wide - gap, y + deep - gap), (x + gap, y + deep - gap)]
    if chance.random() >= 0.16:
        return [corners]
    s, t = chance.uniform(0.3, 0.7), chance.uniform(0.3, 0.7)
    a = Vector(corners[0]).lerp(Vector(corners[1]), s)
    b = Vector(corners[3]).lerp(Vector(corners[2]), t)
    return [[corners[0], a, b, corners[3]], [a, corners[1], corners[2], b]]


def fade(_u, h):
    """The top of the walls disappears into the dark."""
    return 1.15 - 0.17 * h


def tall_wall(stones, wall, half):
    wall.face(stones, -half, half, 0.0, HIGH, tone=fade, ragged=0.35)
    behind = [wall.at(u, h, d) for d in (-0.5, -0.02) for u, h in ((-half, -0.3), (half, -0.3), (half, HIGH - 0.35), (-half, HIGH - 0.35))]
    mesh("mortar", behind, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])


def low_wall(stones, inside, outside, half):
    """Seen from outside, it sinks into the dark below the floor."""
    inside.face(stones, -half, half, 0.0, LOW - 0.12, course=0.37)
    outside.face(stones, -half, half, -1.7, LOW - 0.12, tone=lambda _u, h: max(0.02, min(1.0, 0.75 + h * 0.5)))
    u = -half
    while u < half - 0.01:
        wide = chance.uniform(0.7, 1.2)
        if half - u - wide < 0.5:
            wide = half - u
        a, b = inside.at(u + 0.01, LOW - 0.12, 0.05), outside.at(u + wide - 0.01, LOW, 0.05)
        stones.block([min(p) for p in zip(a, b)], [max(p) for p in zip(a, b)], 1.25, 0.03)
        u += wide


def stump(stones, x, y, tall):
    """What is left of a pillar on the near side."""
    courses = 7
    step = (tall - 0.14 + 1.7) / courses
    for i in range(courses):
        low = -1.7 + i * step
        stones.block((x - 0.36, y - 0.36, low), (x + 0.36, y + 0.36, low + step - 0.012), max(0.02, 0.45 + low * 0.35), 0.015)
    stones.block((x - 0.42, y - 0.42, tall - 0.14), (x + 0.42, y + 0.42, tall), 1.3, 0.05)


def pillar(wall, u, sconce=True, beast=False):
    """A bundle of thin shafts, like the ones that carry a cathedral."""
    stones = Stones("stone_pale", int(u * 10) + 50)
    for low, high, half, out in ((0, 0.32, 0.42, 0.42), (0.32, 0.46, 0.36, 0.37), (3.55, 3.68, 0.36, 0.36), (3.68, 3.9, 0.42, 0.44)):
        stones.solid(wall.outline([(u - half, low), (u + half, low), (u + half, high), (u - half, high)], -0.02),
                     wall.outline([(u - half + 0.04, low), (u + half - 0.04, low), (u + half - 0.04, high), (u - half + 0.04, high)], out), 1 - 0.1 * low)
    stones.build()
    for off, out, r in ((-0.22, 0.1, 0.1), (0.22, 0.1, 0.1), (0, 0.2, 0.13)):
        tube("stone", wall.at(u + off, 0.44, out), wall.at(u + off, 3.58, out), r, r, 8)
    ring("stone_pale", wall.at(u, 2.0, 0.13), 0.3, 0.035, scale=(1, 1, 1.3), n=10, sides=4)
    if beast:
        gargoyle(wall.at(u, 3.9, 0.12), wall.turn(), 1.15)
    if sconce:
        arm = wall.at(u, 1.62, 0.3), wall.at(u, 1.52, 0.42)
        tube("dark_steel", *arm, 0.025, 0.025, 5)
        lathe("dark_steel", [(0.03, -0.1), (0.13, 0), (0.15, 0.04), (0.12, 0.03)], wall.at(u, 1.6, 0.40), n=8)
        candles(wall.at(u, 1.62, 0.40), 3, chance, 0.07)


def ribs(stones, wall, begin, end):
    """The pointed arch between two pillars."""
    half = (end - begin) / 2
    n = 8
    rise = half * 0.62
    spring = min(3.6, HIGH - 0.05 - rise)
    outer = pointed(half - 0.2, spring, rise, n)[1:-1]
    inner = pointed(half - 0.36, spring, rise - 0.2, n)[1:-1]
    arch(stones, wall, ((begin + end) / 2, 0), inner, outer, -0.02, 0.2, 0.8)


def lancet(stones, wall, u, low, half, tall, colours):
    """A narrow window with a pointed top and leaded glass."""
    spring = tall - half * 1.5
    glass = pointed(half, spring, half * 1.5, 5)
    frame = pointed(half + 0.13, spring, half * 1.5 + 0.17, 5, -0.12)
    arch(stones, wall, (u, low), glass, frame, 0.0, 0.2, 1.2)
    stones.solid(wall.outline([(u - half - 0.2, low - 0.14), (u + half + 0.2, low - 0.14), (u + half + 0.2, low), (u - half - 0.2, low)], 0),
                 wall.outline([(u - half - 0.17, low - 0.12), (u + half + 0.17, low - 0.12), (u + half + 0.17, low - 0.04), (u - half - 0.17, low - 0.04)], 0.28), 1.3)
    pane("black", wall, shifted(glass, u, low), 0.055)
    # Diamond panes, cut off by the arch.
    rows = max(3, round(spring / 0.3))
    step = spring / rows
    for row in range(rows):
        for column in range(2):
            a, b = u - half + column * half + 0.018, u - half + (column + 1) * half - 0.018
            lo, hi = low + row * step + 0.018, low + (row + 1) * step - 0.018
            pane(colours[(row * 2 + column + row // 2) % len(colours)], wall, [(a, lo), (b, lo), (b, hi), (a, hi)], 0.075)
    tip = [(p * 0.86, spring + 0.02 + (h - spring) * 0.86) for p, h in glass[1:-1]]
    pane(colours[1], wall, shifted(tip, u, low), 0.075)
    pane(colours[2], wall, [(u + 0.09 * math.cos(a), low + spring + 0.17 + 0.09 * math.sin(a)) for a in (i * PI / 4 for i in range(8))], 0.1)


def rose(stones, wall, u, h, r):
    """A round window with petals of glass."""
    n = 16
    circle = lambda size: [(size * math.cos(2 * PI * i / n), size * math.sin(2 * PI * i / n)) for i in range(n + 1)]
    arch(stones, wall, (u, h), circle(r), circle(r + 0.17), 0.0, 0.22, 1.2)
    pane("black", wall, shifted(circle(r)[:-1], u, h), 0.055)
    for i in range(8):
        a = i * PI / 4
        petal = [(0.3, -0.16), (0.62, -0.31), (0.9, -0.14), (0.9, 0.14), (0.62, 0.31), (0.3, 0.16)]
        turned = [(r * (p * math.cos(a) - q * math.sin(a)), r * (p * math.sin(a) + q * math.cos(a))) for p, q in petal]
        pane("glass_violet" if i % 2 else "glass_blue", wall, shifted(turned, u, h), 0.075)
    pane("glass_pale", wall, [(u + r * 0.22 * math.cos(i * PI / 4), h + r * 0.22 * math.sin(i * PI / 4)) for i in range(8)], 0.09)


def banner(wall, u, top, half, long):
    """Matte cloth. Its red is far darker than any warning."""
    tube("dark_steel", wall.at(u - half - 0.1, top, 0.16), wall.at(u + half + 0.1, top, 0.16), 0.025, 0.025, 5)

    def cloth(s, t):
        point = 0.32 * (1 - abs(s * 2 - 1)) * (t > 0.99)
        return tuple(wall.at(u + (s * 2 - 1) * half, top - long * t - point, 0.14 + 0.03 * math.sin(s * 7 + t * 3)))

    sheet("wine_dark", cloth, 6, 6, 0.015)
    sun = [(u + (0.16 if i % 2 else 0.27) * half * 1.6 * math.cos(i * PI / 8), top - long * 0.42 + (0.16 if i % 2 else 0.27) * half * 1.6 * math.sin(i * PI / 8)) for i in range(16)]
    pane("rag", wall, sun, 0.185, 0.012)


# Candles that somebody left along the far walls, where nobody can step on them.
CANDLES = ((NORTH, -6.2, 5), (NORTH, 8.6, 5), (WEST, 5.6, 4))


def walls():
    stones = Stones("stone", 5)
    trim = Stones("stone_pale", 6)
    tall_wall(stones, NORTH, HALF_X + 0.5)
    tall_wall(stones, WEST, HALF_Y)
    low_wall(stones, SOUTH_INSIDE, SOUTH_OUTSIDE, HALF_X + 0.5)
    low_wall(stones, EAST_INSIDE, EAST_OUTSIDE, HALF_Y)
    # The low walls are hollow, and a chipped corner would let light through.
    box("mortar", (0, -HALF_Y - 0.25, 0.05), (2 * HALF_X + 0.9, 0.46, 1.3), bevel=0)
    box("mortar", (HALF_X + 0.25, 0, 0.05), (0.46, 2 * HALF_Y - 0.1, 1.3), bevel=0)
    glass = ("glass_violet", "glass_blue", "glass_pale", "glass_blue", "glass_violet")

    # North: a great window, the door under a rose, room for the hard door, and a banner.
    north = (-9.45, -6.9, -2.1, 2.1, 7.7)
    for u, beast in zip(north, (False, True, False, False, True)):
        pillar(NORTH, u, sconce=u != -9.45, beast=beast)
    for begin, end in zip(north, north[1:]):
        ribs(trim, NORTH, begin, end)
    for u, tall in ((-5.55, 2.5), (-4.5, 3.0), (-3.45, 2.5)):
        lancet(trim, NORTH, u, 1.25, 0.36, tall, glass)
    rose(trim, NORTH, 0, 3.95, 0.62)
    banner(NORTH, -8.2, 3.3, 0.5, 1.9)
    banner(NORTH, 8.85, 3.5, 0.42, 1.8)
    for u in (3.0, 6.95):
        chain(NORTH.at(u, 4.4, 0.16), NORTH.at(u, chance.uniform(2.1, 2.9), 0.16), 0.055)

    west = (-6.5, -2.4, 2.4, 6.4)
    for u, beast in zip(west, (True, False, True, False)):
        pillar(WEST, u, sconce=abs(u) < 6, beast=beast)
    for begin, end in zip(west, west[1:]):
        ribs(trim, WEST, begin, end)
    for u in (-5.0, -3.95, 3.85, 4.9):
        lancet(trim, WEST, u, 1.55, 0.34, 2.4, glass)
    banner(WEST, 0, 3.75, 0.62, 2.0)
    for u in (-1.55, 1.55):
        chain(WEST.at(u, 4.5, 0.14), WEST.at(u, 2.6, 0.14), 0.055)

    for x in (-HALF_X - 0.25, -3.4, 3.4, HALF_X + 0.25):
        stump(trim, x, -HALF_Y - 0.25, chance.uniform(0.96, 1.03))
    for y in (-2.3, 2.3, HALF_Y - 0.05):
        stump(trim, HALF_X + 0.25, y, chance.uniform(0.96, 1.03))
    stones.build()
    trim.build()
    for wall, u, count in CANDLES:
        candles(wall.at(u, 0, 0.22), count, chance, 0.13)


for name, build in (("floor", floor), ("walls", walls)):
    start(has_stone=True)
    build()
    finish("dungeon/" + name)
