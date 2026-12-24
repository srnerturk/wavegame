"""The Frozen Ramparts: snowed-in castle yards under the open sky. Three plans share one style: a
terrace with stairs on both sides, one with a grand flight in the middle, and a level yard.
The keep stands behind the fight, a battlement runs along the west, and two low walls on the near side."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from masonry import *  # noqa: E402,F403

HALF_X, HALF_Y = 15.0, 10.0
EDGE = 3.0  # where the terrace begins
FOOT = -1.0  # where the stairs begin
STEPS = 16
chance = random.Random(11)

NORTH = Wall((0, HALF_Y, 0), (1, 0, 0), (0, -1, 0))
WEST = Wall((-HALF_X, 0, 0), (0, 1, 0), (1, 0, 0))
SOUTH = Wall((0, -HALF_Y - 0.5, 0), (1, 0, 0), (0, -1, 0))
EAST = Wall((HALF_X + 0.5, 0, 0), (0, 1, 0), (1, 0, 0))
SOUTH_INSIDE = Wall((0, -HALF_Y, 0), (1, 0, 0), (0, 1, 0))
EAST_INSIDE = Wall((HALF_X, 0, 0), (0, 1, 0), (-1, 0, 0))
FRONT = Wall((0, EDGE, 0), (1, 0, 0), (0, -1, 0))


def lay_out(rise, stairs=()):
    """How high the terrace lies, and from where to where each flight of stairs reaches."""
    global RISE, STAIRS, FRONTS, KEEP, WEST_TOP
    RISE, STAIRS = rise, stairs
    KEEP, WEST_TOP = rise + 4.6, rise + 1.5
    ends = [-HALF_X, *(x for flight in stairs for x in flight), HALF_X]
    FRONTS = [(a, b) for a, b in zip(ends[::2], ends[1::2]) if b > a] if rise else []


def between(stones, wall, u0, u1, h0, h1, d0, d1, tone=1.0, cut=0.03):
    """An upright block against a wall."""
    a, b = wall.at(u0, h0, d0), wall.at(u1, h1, d1)
    stones.block([min(p) for p in zip(a, b)], [max(p) for p in zip(a, b)], tone, cut)


def snow_on(wall, u0, u1, h, d0, d1, thick=0.09):
    """A soft cap of snow that hangs a little over the edge."""
    n = max(2, round((u1 - u0) / 0.35))

    def heap(s, t):
        across = d0 + (d1 - d0) * t
        round_off = math.sin(PI * min(1, max(0, t))) ** 0.5
        ends = min(1, min(s, 1 - s) * n * 0.7 + 0.35)
        high = thick * round_off * ends * (0.8 + 0.35 * math.sin(s * n * 1.7 + u0 * 3))
        return tuple(wall.at(u0 + (u1 - u0) * s, h + high, across))

    sheet("snow", heap, n, 4, 0.012)


def icicles(wall, u0, u1, h, d, longest=0.6, odds=0.6):
    u = u0
    while u < u1:
        if chance.random() < odds:
            long = longest * chance.uniform(0.3, 1.0)
            lathe("icicle", [(0.045 * (0.6 + long), 0.02), (0.02, -long * 0.6), (0.0005, -long)], wall.at(u, h, d), n=5)
        u += chance.uniform(0.12, 0.34)


def drift(x, y, wide, deep, tall, turn=0.0):
    """Snow the wind has piled up. It leans against something."""
    def heap(s, t):
        a, r = 2 * PI * s, t
        rag = 1 + 0.13 * math.sin(3 * a + x) + 0.07 * math.sin(7 * a + y)
        u, v = r * rag * wide * math.cos(a), r * rag * deep * math.sin(a)
        return (x + u * math.cos(turn) - v * math.sin(turn), y + u * math.sin(turn) + v * math.cos(turn), 0.004 + tall * (1 - r * r) ** 1.5)
    return heap


def pile(x, y, base, wide, deep, tall, turn=0.0, colour="snow"):
    heap = drift(x, y, wide, deep, tall, turn)
    sheet(colour, lambda s, t: (heap(s, t)[0], heap(s, t)[1], base + heap(s, t)[2]), 18, 5, 0.004)


def pave(stones, low, high, top):
    y = low[1]
    while y < high[1] - 0.01:
        deep = min(chance.uniform(0.9, 1.35), high[1] - y)
        if high[1] - y - deep < 0.5:
            deep = high[1] - y
        x = low[0]
        while x < high[0] - 0.01:
            wide = chance.uniform(0.9, 1.9)
            if high[0] - x - wide < 0.6:
                wide = high[0] - x
            edge = max(abs(x + wide / 2) / HALF_X, abs(y + deep / 2) / HALF_Y)
            stones.block((x + 0.012, y + 0.012, top - 0.1), (x + wide - 0.012, y + deep - 0.012, top - chance.uniform(0, 0.014)), 1.15 - 0.4 * edge**3)
            x += wide
        y += deep


def ground():
    box("black", (0, 0, -0.2), (2 * HALF_X + 1, 2 * HALF_Y + 1, 0.2), bevel=0)
    if RISE:
        box("black", (0, (EDGE + HALF_Y) / 2, RISE / 2 - 0.06), (2 * HALF_X - 0.1, HALF_Y - EDGE - 0.1, RISE - 0.08), bevel=0)
    slabs = Stones("flagstone", 3)
    pave(slabs, (-HALF_X, -HALF_Y), (HALF_X, EDGE), 0)
    pave(slabs, (-HALF_X, EDGE), (HALF_X, HALF_Y), RISE)
    slabs.build()
    steps = Stones("rampart_pale", 4)
    trodden = Stones("snow_worn", 8)
    deep = (EDGE - FOOT) / STEPS
    for left, right in STAIRS:
        for i in range(1, STEPS):
            y = FOOT + i * deep
            ends = [0, chance.uniform(1.2, 2.8), right - left]
            if right - left > 5:
                ends.insert(2, chance.uniform(4, 5.5))
            for a, b in zip(ends, ends[1:]):
                steps.block((left + a + 0.008, y, -0.05), (left + b - 0.008, y + deep, i * RISE / STEPS - 0.01), 0.7 + 0.4 * i / STEPS, 0.006)
            # Snow stays where nobody treads: along both sides.
            for near, far in ((0.15, chance.uniform(0.45, 0.95)), (right - left - chance.uniform(0.6, 1.1), right - left - 0.05)):
                trodden.block((left + near, y + 0.02, i * RISE / STEPS - 0.02), (left + far, y + deep, i * RISE / STEPS + 0.004), 1.3, 0.01)
    if STAIRS:
        steps.build()
        trodden.build()


def fade(_u, h):
    return 1.2 - 0.11 * h


def merlons(stones, wall, u0, u1, base, high, d0, d1, wide=0.95, gap=0.6, snow=True):
    count = max(1, round((u1 - u0 + gap) / (wide + gap)))
    step = (u1 - u0 + gap) / count
    for i in range(count):
        a = u0 + i * step
        b = a + step - gap
        between(stones, wall, a, b, base, base + high, d0, d1, 1.15)
        if snow:
            snow_on(wall, a - 0.04, b + 0.04, base + high, d0 - 0.04, d1 + 0.05, 0.11)


def buttress(stones, wall, u, foot, top, half=0.36):
    """Steps back twice. Snow lies on both slopes."""
    middle = foot + (top - foot) * 0.55
    for low, high, out in ((foot, foot + 0.35, 0.62), (foot + 0.35, middle, 0.5), (middle, top, 0.28)):
        between(stones, wall, u - half - (0.08 if out > 0.6 else 0), u + half + (0.08 if out > 0.6 else 0), low, high, -0.02, out, 1.12 - 0.07 * low)
    for h, near, far in ((middle, 0.26, 0.52), (top, -0.02, 0.32)):
        snow_on(wall, u - half - 0.03, u + half + 0.03, h, near, far, 0.13)
        icicles(wall, u - half, u + half, h + 0.01, far, 0.4, 0.75)


def slit(stones, wall, u, low, tall=1.1, lit=False):
    """A narrow window. Somebody still keeps a light behind a few of them."""
    shape = pointed(0.15, tall - 0.28, 0.28, 4)
    arch(stones, wall, (u, low), shape, pointed(0.29, tall - 0.28, 0.44, 4, -0.1), 0.0, 0.14, 1.25)
    pane("window_glow" if lit else "black", wall, shifted(shape, u, low), 0.06)
    snow_on(wall, u - 0.3, u + 0.3, low - 0.1, 0.02, 0.2, 0.06)


def torn_banner(u, top, half, long):
    tube("dark_steel", NORTH.at(u - half - 0.12, top, 0.22), NORTH.at(u + half + 0.12, top, 0.22), 0.028, 0.028, 5)

    def cloth(s, t):
        rag = (0.10 + 0.22 * abs(math.sin(s * 11 + u))) * (t > 0.99)
        return tuple(NORTH.at(u + (s * 2 - 1) * half * (1 - 0.06 * t), top - long * t + rag, 0.2 + 0.05 * math.sin(s * 6 + t * 4)))

    sheet("wine_dark", cloth, 8, 6, 0.015)
    pane("rag", NORTH, [(u + (0.13 if i % 2 else 0.23) * math.cos(i * PI / 8), top - long * 0.4 + (0.13 if i % 2 else 0.23) * math.sin(i * PI / 8)) for i in range(16)], 0.262, 0.012)
    snow_on(NORTH, u - half - 0.1, u + half + 0.1, top + 0.02, 0.16, 0.28, 0.05)


def tower(x, y, r, foot, top, lit=()):
    """Eight sides, a crown of merlons, and a hood of snow."""
    turn = PI / 8
    ring_at = lambda size, z: [(x + size * math.cos(turn + i * PI / 4), y + size * math.sin(turn + i * PI / 4), z) for i in range(8)]
    stones = Stones("rampart", int(abs(x) * 10 + top))
    trim = Stones("rampart_pale", int(abs(x) * 7 + top))
    courses = round((top - foot) / 0.42)
    tall = (top - foot) / courses
    for i in range(courses):
        z = foot + i * tall
        for k in range(8):
            a, b = turn + k * PI / 4 + 0.012, turn + (k + 1) * PI / 4 - 0.012
            half = (k + i) % 2
            cuts = [0, 0.5, 1] if half else [0, 1]
            for s, t in zip(cuts, cuts[1:]):
                p = [Vector((x + r * math.cos(c), y + r * math.sin(c), 0)) for c in (a, b)]
                q0, q1 = p[0].lerp(p[1], s + 0.01), p[0].lerp(p[1], t - 0.01)
                middle = Vector((x, y, 0))
                inner = [q0.lerp(middle, 0.12), q1.lerp(middle, 0.12)]
                out = (inner[1], inner[0], q0, q1)
                stones.solid([(v.x, v.y, z + 0.008) for v in out], [(v.x, v.y, z + tall - 0.008) for v in out], max(0.03, min(1.2, fade(0, z) if z > 0 else 0.8 + z * 0.45)))
    stones.solid(ring_at(r * 0.9, foot), ring_at(r * 0.9, top), 0.5)
    trim.solid(ring_at(r, top), ring_at(r * 1.16, top + 0.28), 1.1)
    trim.solid(ring_at(r * 1.16, top + 0.28), ring_at(r * 1.16, top + 0.5), 1.1)
    for k in range(8):
        a = turn + (k + 0.5) * PI / 4
        side = Wall((x + r * 1.07 * math.cos(a), y + r * 1.07 * math.sin(a), 0), (-math.sin(a), math.cos(a), 0), (math.cos(a), math.sin(a), 0))
        corners = [side.at(u, 0, d) for d in (-0.22, 0) for u in (-0.26 * r, 0.26 * r)]
        order = [corners[0], corners[1], corners[3], corners[2]]
        trim.solid([(v.x, v.y, top + 0.5) for v in order], [(v.x, v.y, top + 0.95) for v in order], 1.2)
        snow_on(side, -0.28 * r, 0.28 * r, top + 0.95, -0.26, 0.05, 0.1)
        if math.sin(a) < 0.3:
            icicles(side, -0.3 * r, 0.3 * r, top + 0.24, 0.03, 0.55, 0.6)
    pile(x, y, top + 0.45, r * 1.0, r * 1.0, 0.3)
    stones.build()
    trim.build()
    for a, h in lit:
        flat = Wall((x + r * 0.925 * math.cos(a), y + r * 0.925 * math.sin(a), 0), (-math.sin(a), math.cos(a), 0), (math.cos(a), math.sin(a), 0))
        frame = Stones("rampart_pale", 77)
        slit(frame, flat, 0, h, 1.0, True)
        frame.build()


def low_battlement(stones, trim, wall, inside, begin, end, foot):
    """The camera looks over it. From outside it sinks into the dark."""
    top = foot + 0.52
    wall.face(stones, begin, end, -1.8, top, course=0.4, tone=lambda _u, h: max(0.02, min(1.0, 0.75 + h * 0.5)))
    if foot + 0.1 < top:
        inside.face(stones, begin, end, foot, top, course=0.4)
    between(trim, wall, begin, end, top - 0.02, top + 0.08, -0.5, 0.05, 1.15)
    merlons(trim, wall, begin + 0.15, end - 0.15, top + 0.08, 0.3, -0.42, -0.02, 0.8, 0.75)
    icicles(wall, begin, end, top, 0.06, 0.45, 0.45)


def rail(trim, x):
    """Runs beside the stairs, with posts at both ends."""
    n = 5
    for i in range(n):
        a, b = i / n, (i + 1) / n
        y0, y1 = FOOT + (EDGE - FOOT) * a, FOOT + (EDGE - FOOT) * b
        low, high = RISE * a, RISE * b
        trim.solid([(x - 0.13, y0, -0.05), (x + 0.13, y0, -0.05), (x + 0.13, y0, low + 0.34), (x - 0.13, y0, low + 0.34)],
                   [(x - 0.13, y1 - 0.01, -0.05), (x + 0.13, y1 - 0.01, -0.05), (x + 0.13, y1 - 0.01, high + 0.34), (x - 0.13, y1 - 0.01, high + 0.34)], 0.8 + 0.3 * a)
    sheet("snow", lambda s, t: (x + (t - 0.5) * 0.34, FOOT + (EDGE - FOOT) * s, RISE * s + 0.34 + 0.09 * math.sin(PI * t) ** 0.5), 12, 4, 0.012)
    for y, foot in ((FOOT - 0.02, 0), (EDGE + 0.02, RISE)):
        trim.block((x - 0.24, y - 0.24, foot - 0.3), (x + 0.24, y + 0.24, foot + 0.62), 1.05, 0.02)
        trim.block((x - 0.3, y - 0.3, foot + 0.62), (x + 0.3, y + 0.3, foot + 0.74), 1.2, 0.03)
        pile(x, y, foot + 0.73, 0.3, 0.3, 0.16)


def lantern(wall, u, h, d=0.62):
    """Pale light in an iron cage."""
    tube("dark_steel", wall.at(u, h + 0.5, 0.25), wall.at(u, h + 0.5, d), 0.03, 0.03, 5)
    x, y, z = wall.at(u, h, d)
    lathe("dark_steel", [(0.13, 0), (0.15, 0.04), (0.1, 0.05)], (x, y, z), n=6)
    lathe("dark_steel", [(0.17, 0.32), (0.02, 0.48)], (x, y, z), n=6)
    lathe("candle", [(0.0005, 0.04), (0.075, 0.1), (0.085, 0.2), (0.0005, 0.32)], (x, y, z), n=6)
    for i in range(4):
        a = i * PI / 2 + PI / 4
        tube("dark_steel", (x + 0.13 * math.cos(a), y + 0.13 * math.sin(a), z), (x + 0.13 * math.cos(a), y + 0.13 * math.sin(a), z + 0.34), 0.014, 0.014, 4)


def keep(stones, trim):
    NORTH.face(stones, -HALF_X - 0.5, HALF_X + 0.5, RISE, KEEP, tone=fade)
    box("black", (0, HALF_Y + 0.27, KEEP / 2), (2 * HALF_X + 1, 0.5, KEEP - 0.1), bevel=0)
    u = -HALF_X
    while u < HALF_X:  # corbels under the walkway
        between(trim, NORTH, u, u + 0.26, KEEP - 0.5, KEEP - 0.12, -0.02, 0.36, 0.75)
        u += 0.75
    between(trim, NORTH, -HALF_X - 0.5, HALF_X + 0.5, KEEP - 0.12, KEEP + 0.16, -0.5, 0.46, 0.9)
    merlons(trim, NORTH, -HALF_X - 0.3, HALF_X + 0.3, KEEP + 0.16, 0.62, 0.06, 0.42, 1.1, 0.8)
    icicles(NORTH, -HALF_X, HALF_X, KEEP - 0.1, 0.46, 0.75, 0.6)
    for u in (-11.4, -7.1, 7.4, 11.4):
        buttress(trim, NORTH, u, RISE, KEEP - 0.55)
    for u, lit in ((-12.9, False), (-9.9, True), (-8.5, False), (-4.3, False), (4.1, True), (8.7, False), (10.1, False), (12.9, True)):
        slit(trim, NORTH, u, RISE + 2.0, 1.15, lit)
    torn_banner(-5.6, RISE + 3.4, 0.55, 2.1)
    torn_banner(6.35, RISE + 3.6, 0.3, 1.3)
    for x in (-2.55, 2.55):
        tower(x, HALF_Y + 0.35, 0.98, RISE - 0.05, KEEP + 0.55, [(-PI / 2, RISE + 2.6)])
    # A heavy brow of snow over the gate.
    between(trim, NORTH, -1.65, 1.65, RISE + 3.32, RISE + 3.5, -0.02, 0.62, 1.1)
    snow_on(NORTH, -1.7, 1.7, RISE + 3.5, -0.02, 0.68, 0.2)
    icicles(NORTH, -1.5, 1.5, RISE + 3.34, 0.62, 0.5, 0.75)


def west_wall(stones, trim):
    WEST.face(stones, -HALF_Y, HALF_Y, 0, WEST_TOP, tone=lambda _u, h: 1.15 - 0.1 * h)
    box("black", (-HALF_X - 0.27, 0, WEST_TOP / 2), (0.5, 2 * HALF_Y, WEST_TOP - 0.1), bevel=0)
    between(trim, WEST, -HALF_Y - 0.5, HALF_Y, WEST_TOP - 0.05, WEST_TOP + 0.1, -0.5, 0.12, 0.95)
    merlons(trim, WEST, -HALF_Y - 0.3, HALF_Y - 0.4, WEST_TOP + 0.1, 0.6, -0.4, 0.02, 1.05, 0.75)
    icicles(WEST, -HALF_Y, HALF_Y, WEST_TOP - 0.04, 0.12, 0.6, 0.55)
    for u, foot in ((-7.2, 0), (-2.6, 0), (6.2, RISE)):
        buttress(trim, WEST, u, foot, WEST_TOP - 0.35)


def walls():
    stones = Stones("rampart", 5)
    trim = Stones("rampart_pale", 6)
    keep(stones, trim)
    west_wall(stones, trim)
    for left, right in FRONTS:
        FRONT.face(stones, left, right, 0, RISE - 0.16, tone=lambda _u, h: 0.6 + 0.25 * h)
        x = left + 0.3
        while x < right - 0.31:
            wide = min(1.12, right - 0.3 - x)
            trim.block((x + 0.01, EDGE - 0.12, RISE - 0.16), (x + wide - 0.01, EDGE + 0.3, RISE + 0.012), 1.3, 0.02)
            x += wide
        x = left + 0.4
        while x < right - 1:
            wide = chance.uniform(0.8, 2.6)
            snow_on(FRONT, x, min(x + wide, right - 0.4), RISE - 0.03, -0.16, 0.16, 0.08)
            x += wide + chance.uniform(0.2, 1.1)
        icicles(FRONT, left + 0.4, right - 0.4, RISE - 0.13, 0.13, 0.7, 0.62)

    low_battlement(stones, trim, SOUTH, SOUTH_INSIDE, -HALF_X - 0.5, HALF_X + 0.5, 0)
    climbs_east = any(right == HALF_X for _left, right in STAIRS)
    low_battlement(stones, trim, EAST, EAST_INSIDE, -HALF_Y, FOOT if climbs_east else EDGE, 0)
    low_battlement(stones, trim, EAST, EAST_INSIDE, EDGE, HALF_Y, RISE)
    for i in range(4 if climbs_east else 0):
        foot = RISE * (i + 0.5) / 4
        EAST.face(stones, FOOT + i, FOOT + i + 1, -1.8, foot + 0.5, course=0.4, tone=lambda _u, h: max(0.02, min(1.0, 0.75 + h * 0.5)))
        between(trim, EAST, FOOT + i, FOOT + i + 1, foot + 0.4, foot + 0.6, -0.5, 0.05, 1.15)
        snow_on(EAST, FOOT + i, FOOT + i + 1, foot + 0.6, -0.5, 0.08, 0.1)
    for flight in STAIRS:
        for x in flight:
            if abs(x) < HALF_X:
                rail(trim, x)
    stones.build()
    trim.build()
    tower(-HALF_X - 0.35, HALF_Y + 0.35, 1.25, 0, KEEP + 0.9, [(-PI / 4, RISE + 3.0)])
    tower(HALF_X + 0.45, HALF_Y + 0.4, 1.15, -1.8, KEEP + 0.2)
    tower(-HALF_X - 0.45, -HALF_Y - 0.45, 1.1, -1.8, WEST_TOP - 0.2, [(-PI / 4, 1.2)])

    # Drifts lean on the walls, where nobody walks.
    for wall, begin, end, base in ((NORTH, -14.5, -3.6, RISE), (NORTH, 3.6, 14.5, RISE), (WEST, -9.7, FOOT - 0.4, 0), (WEST, EDGE + 0.5, 9.5, RISE), *((FRONT, a + 0.5, b - 0.5, 0) for a, b in FRONTS)):
        u = begin
        while u < end:
            wide = chance.uniform(0.7, 1.9)
            x, y, _ = wall.at(u, 0, 0.04)
            pile(x, y, base, wide, chance.uniform(0.28, 0.42), chance.uniform(0.16, 0.42), 0 if wall is not WEST else PI / 2)
            u += wide * chance.uniform(0.9, 1.9)
    for wall, u, h in ((NORTH, -11.4, RISE + 1.55), (NORTH, 11.4, RISE + 1.55), (WEST, -7.2, 1.5), (WEST, 6.2, RISE + 1.1)):
        lantern(wall, u, h)


def frozen_guard():
    """A soldier who still waits for morning. Fills a circle of 0.8."""
    trim = Stones("rampart_pale", 21)
    turn = PI / 8
    around = lambda r, z: [(r * math.cos(turn + i * PI / 4), r * math.sin(turn + i * PI / 4), z) for i in range(8)]
    trim.solid(around(0.84, 0), around(0.81, 0.24), 1.0)
    trim.solid(around(0.68, 0.24), around(0.62, 0.42), 1.15)
    trim.build()
    pile(0, 0, 0.23, 0.76, 0.76, 0.1)
    pile(0.1, 0.12, 0.4, 0.5, 0.46, 0.14)
    lathe("rampart_pale", [(0.4, 0.4), (0.36, 0.7), (0.27, 1.15), (0.33, 1.4), (0.2, 1.55), (0.1, 1.6)], n=10)
    lathe("rampart", [(0.42, 0.42), (0.40, 0.8), (0.31, 1.2)], (0, 0.05, 0), n=7)
    for k in (-1, 1):
        ball("rampart_pale", (k * 0.32, 0, 1.4), (0.16, 0.17, 0.14), n=8)
        tube("rampart_pale", (k * 0.36, -0.03, 1.34), (k * 0.27, -0.27, 1.12), 0.085, 0.075, 7)
        tube("rampart_pale", (k * 0.27, -0.27, 1.12), (k * 0.05, -0.37, 1.2), 0.075, 0.06, 7)
        ball("snow", (k * 0.32, 0.01, 1.49), (0.16, 0.16, 0.09), n=8)
    ball("rampart_pale", (0, -0.02, 1.76), (0.2, 0.22, 0.24), n=10)
    box("black", (0, -0.21, 1.78), (0.24, 0.06, 0.035), bevel=0)
    ball("snow", (0, 0.02, 1.93), (0.18, 0.19, 0.1), n=9)
    # Both hands rest on the sword that stands before them.
    box("dark_steel", (0, -0.4, 0.8), (0.1, 0.03, 0.78), bevel=0.01)
    box("dark_steel", (0, -0.4, 1.2), (0.4, 0.06, 0.06), bevel=0.015)
    tube("dark_steel", (0, -0.4, 1.2), (0, -0.4, 1.42), 0.03, 0.03, 6)
    for a, size in ((0.5, 0.62), (1.4, 0.42), (2.5, 0.75), (3.6, 0.5), (5.6, 0.55)):
        lathe("icicle", [(0.12, 0.2), (0.1, 0.2 + size * 0.6), (0.0005, 0.2 + size)], (0.6 * math.cos(a), 0.6 * math.sin(a), 0), (0.16 * math.sin(a), -0.16 * math.cos(a), 0), n=5)


DAIS = (7.0, 5.0, 1.2)
DAIS_STAIRS = 3.0  # as long as they are wide


def dais():
    """A stone platform in the middle of a yard, with stairs in the west and in the east."""
    wide, deep, high = DAIS
    half_x, half_y = wide / 2, deep / 2
    box("black", (0, 0, high / 2 - 0.05), (wide - 0.1, deep - 0.1, high - 0.08), bevel=0)
    slabs, stones, trim, trodden = Stones("flagstone", 31), Stones("rampart", 32), Stones("rampart_pale", 33), Stones("snow_worn", 34)
    pave(slabs, (-half_x + 0.05, -half_y + 0.05), (half_x - 0.05, half_y - 0.05), high)
    sides = (
        Wall((0, -half_y, 0), (1, 0, 0), (0, -1, 0)), Wall((0, half_y, 0), (1, 0, 0), (0, 1, 0)),
        Wall((half_x, 0, 0), (0, 1, 0), (1, 0, 0)), Wall((-half_x, 0, 0), (0, 1, 0), (-1, 0, 0)),
    )
    for i, wall in enumerate(sides):
        half = half_x if i < 2 else half_y
        for a, b in ((-half, half),) if i < 2 else ((-half, -DAIS_STAIRS / 2), (DAIS_STAIRS / 2, half)):
            wall.face(stones, a, b, 0, high - 0.14, depth=0.04, tone=lambda _u, h: 0.75 + 0.25 * h)
            between(trim, wall, a, b, high - 0.14, high + 0.012, -0.22, 0.08, 1.25)
            snow_on(wall, a + 0.1, b - 0.1, high - 0.02, -0.14, 0.12, 0.06)
            icicles(wall, a + 0.1, b - 0.1, high - 0.12, 0.09, 0.5, 0.6)
    steps, length = 12, DAIS_STAIRS / 12
    for k in (-1, 1):
        for i in range(1, steps):
            xs = sorted((k * (half_x + DAIS_STAIRS - i * length), k * (half_x + DAIS_STAIRS - (i + 1) * length)))
            top = i * high / steps
            trim.block((xs[0], -DAIS_STAIRS / 2, -0.05), (xs[1], DAIS_STAIRS / 2, top - 0.01), 0.75 + 0.35 * i / steps, 0.006)
            for y0, y1 in ((-1.42, -chance.uniform(0.95, 1.15)), (chance.uniform(0.95, 1.15), 1.42)):
                trodden.block((xs[0] + 0.01, y0, top - 0.02), (xs[1] - 0.01, y1, top + 0.004), 1.3, 0.01)
        for y in (-1, 1):
            for x, foot in ((half_x, high), (half_x + DAIS_STAIRS, 0)):
                at = Vector((k * x, y * (DAIS_STAIRS / 2 + 0.05), foot))
                trim.block((at.x - 0.2, at.y - 0.2, foot - 0.3), (at.x + 0.2, at.y + 0.2, foot + 0.5), 1.1, 0.03)
                pile(at.x, at.y, foot + 0.49, 0.24, 0.24, 0.14)
    for part in (slabs, stones, trim, trodden):
        part.build()


def falling_icicle():
    """Its longest point ends at the ground."""
    for x, y, r, foot, tall in ((0, 0, 0.17, 0, 1.7), (0.17, 0.05, 0.1, 0.55, 1.1), (-0.14, 0.1, 0.11, 0.4, 1.2), (0.0, -0.16, 0.08, 0.8, 0.85)):
        lathe("ice", [(0.0005, 0), (r * 0.55, tall * 0.45), (r, tall * 0.92), (r * 0.7, tall)], (x, y, foot), n=6, sharp=5)
    ball("snow", (0, 0, 1.7), (0.26, 0.24, 0.1), n=8)


PLANS = {"ramparts": (1.6, ((-15, -11), (11, 15))), "stairs": (1.6, ((-4, 4),)), "yard": (0,)}

if __name__ == "__main__":
    for name, plan in PLANS.items():
        lay_out(*plan)
        for part, build in (("ground", ground), ("walls", walls)):
            chance.seed(11)
            start()
            build()
            finish(f"dungeon/{name}_{part}")
    for path, build in (("frozen_guard", frozen_guard), ("dais", dais), ("falling_icicle", falling_icicle)):
        start()
        build()
        finish("dungeon/" + path)
