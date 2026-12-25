"""The broken palace: a marble court that hangs above the clouds, with a balustrade that has gaps."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from masonry import *  # noqa: E402,F403
from far_town import turned  # noqa: E402
from nave import FarStones  # noqa: E402

HIGH = 5.4
# One piece of the balustrade. The game puts whole and broken ones together, see Parapet.
PIECE, RAIL, THICK = 2.0, 0.92, 0.5
chance = random.Random(41)


def flat(stones, wall, u0, u1, low, high, out, tone=1.0, cut=0.03, back=-0.02):
    stones.solid(wall.outline([(u0, low), (u1, low), (u1, high), (u0, high)], back),
                 wall.outline([(u0 + cut, low + cut), (u1 - cut, low + cut), (u1 - cut, high - cut), (u0 + cut, high - cut)], out), tone, 0.08)


# --- the court -----------------------------------------------------------------------------------

def floor():
    """Ivory and plum squares that stand on their corners, and a dead sun in the middle."""
    for x0, y0, x1, y1 in grounds():
        box("mortar", ((x0 + x1) / 2, (y0 + y1) / 2, -0.085), (x1 - x0, y1 - y0, 0.09), bevel=0)
    ivory, plum = Slabs("marble_tile", 3), Slabs("plum_tile", 4)
    shade = slab_shade(HALF_X, HALF_Y)
    # A pit has swallowed the sun.
    sun, half = 0.0 if PITS else 2.6, 1.0
    for i in range(-HALF_X - 2, HALF_X + 3):
        for j in range(-HALF_Y - 4, HALF_Y + 5):
            if (i + j) % 2:
                continue
            x, y = i * half, j * half
            # A diamond, cut where the court ends.
            corners = [(x + half - 0.02, y), (x, y + half - 0.02), (x - half + 0.02, y), (x, y - half + 0.02)]
            corners = within(corners, (-HALF_X, -HALF_Y, HALF_X, HALF_Y))
            if len(corners) < 3 or math.hypot(x, y) < sun - 0.5:
                continue
            stones = ivory if i % 2 else plum
            high = -0.012 - chance.uniform(0.0, 0.018)
            for part in around_pits(corners):
                stones.solid([(*p, -0.075) for p in part], [(*p, high) for p in part], 1.0, 0.16, shade)
    if PITS:
        ivory.build()
        plum.build()
        return
    pale = Slabs("marble_pale", 8)
    for r0, r1, count, tone in ((0.0, 0.7, 8, 0.8), (0.74, 1.5, 16, 0.5), (1.55, sun + 0.3, 28, 0.72)):
        for i in range(count):
            a0, a1 = 2 * PI * i / count, 2 * PI * (i + 1) / count
            gap = 0.012
            outline = [(r1 * math.cos(a), r1 * math.sin(a)) for a in (a0 + gap / r1, a1 - gap / r1)]
            inner = max(r0, 0.02)
            outline += [(inner * math.cos(a), inner * math.sin(a)) for a in ((a1 - gap / inner, a0 + gap / inner) if r0 else ((a0 + a1) / 2,))]
            pale.solid([(*p, -0.07) for p in outline], [(*p, -0.003) for p in outline], tone * (1.0 if i % 2 else 0.84), 0.1)
    for part in (ivory, plum, pale):
        part.build()
    for r in (0.72, 1.525, sun + 0.33):
        ring("dead_gold", (0, 0, -0.006), r, 0.03, scale=(1, 1, 0.4), n=56, sides=4)
    for i in range(16):
        a, long = i * PI / 8, (2.35 if i % 2 == 0 else 1.75)
        spike = [(r * math.cos(a + t), r * math.sin(a + t)) for r, t in ((long, 0), (0.8, 0.1), (0.8, -0.1))]
        mesh("dead_gold", [(*p, z) for z in (-0.02, 0.004) for p in spike], [(0, 1, 2), (3, 4, 5)] + [(k, (k + 1) % 3, (k + 1) % 3 + 3, k + 3) for k in range(3)])


def within(outline, area):
    """What of an outline lies inside an area (x0, y0, x1, y1)."""
    for axis, sign, most in ((0, 1, area[2]), (0, -1, -area[0]), (1, 1, area[3]), (1, -1, -area[1])):
        kept = []
        for a, b in zip(outline, outline[1:] + outline[:1]):
            da, db = most - sign * a[axis], most - sign * b[axis]
            if da >= 0:
                kept.append(a)
            if da * db < 0:
                t = da / (da - db)
                kept.append(tuple(p + (q - p) * t for p, q in zip(a, b)))
        outline = kept
        if len(outline) < 3:
            return []
    return outline


def around_pits(outline):
    """The parts of a tile that are left beside the pits."""
    if not any(len(within(outline, pit)) > 2 for pit in PITS):
        return [outline]
    parts = [within(outline, ground) for ground in grounds()]
    return [part for part in parts if size_of(part) > 0.02]


def size_of(outline):
    return abs(sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(outline, outline[1:] + outline[:1]))) / 2


def grounds():
    """The floor as areas (x0, y0, x1, y1). All pits of a court lie side by side."""
    if not PITS:
        return [(-HALF_X, -HALF_Y, HALF_X, HALF_Y)]
    y0, y1 = PITS[0][1], PITS[0][3]
    ends = [-HALF_X, *(x for pit in PITS for x in (pit[0], pit[2])), HALF_X]
    between = [(x0, y0, x1, y1) for x0, x1 in zip(ends[::2], ends[1::2])]
    return [(-HALF_X, -HALF_Y, HALF_X, y0), (-HALF_X, y1, HALF_X, HALF_Y), *between]


def lay_out(half_x, half_y, pits=(), has_west=True):
    """Every court has the same doors. Its walls, windows and banners follow from its size."""
    global HALF_X, HALF_Y, PITS, NORTH, WEST, WALLS, BAYS, WINDOWS, BANNERS, COLUMNS
    HALF_X, HALF_Y, PITS = half_x, half_y, pits
    NORTH = Wall((0, HALF_Y, 0), (1, 0, 0), (0, -1, 0))
    WEST = Wall((-HALF_X, 0, 0), (0, 1, 0), (1, 0, 0))
    WALLS = ((NORTH, HALF_X + 0.5), (WEST, HALF_Y))
    # Where the bays are: wall, middle, half width. The windows stand in some of them.
    BAYS = ((NORTH, -10.2, 1.25), (NORTH, -7.0, 1.25), (NORTH, -3.8, 1.25), (NORTH, 8.7, 1.1), (WEST, -5.4, 1.35), (WEST, -1.8, 1.35), (WEST, 1.8, 1.35), (WEST, 5.4, 1.35))
    WINDOWS = ((NORTH, -7.0), (NORTH, 8.7), (WEST, -1.8), (WEST, 5.4))
    BANNERS = ((NORTH, -10.2), (NORTH, -3.8), (WEST, -5.4), (WEST, 1.8))
    columns = ((NORTH, -11.7), (NORTH, -8.6), (NORTH, -5.4), (NORTH, -2.2), (NORTH, 2.2), (NORTH, 7.2), (NORTH, 10.2), (WEST, -7.2), (WEST, -3.6), (WEST, 0.0), (WEST, 3.6), (WEST, 7.2))
    COLUMNS = [(wall, u, (4.8, 4.8, 3.1, 4.8, 4.8, 4.8, 2.4, 4.8, 4.8, 3.4, 4.8, 4.8)[i]) for i, (wall, u) in enumerate(columns)]
    if (HALF_X, HALF_Y) != (12, 8):
        fill_the_walls()
    if not has_west:
        WALLS = WALLS[:1]
        BAYS, WINDOWS, BANNERS, COLUMNS = ([one for one in some if one[0] is NORTH] for some in (BAYS, WINDOWS, BANNERS, COLUMNS))


def fill_the_walls():
    """Bays between columns, beside the doors and along the whole west. Windows and banners take turns."""
    global BAYS, WINDOWS, BANNERS, COLUMNS
    BAYS, WINDOWS, BANNERS = [], [], []
    COLUMNS = [(NORTH, 2.2, 4.8)]
    for wall, begin, end in ((NORTH, -2.2, 0.3 - HALF_X), (NORTH, 7.2, HALF_X - 0.3), (WEST, HALF_Y - 0.8, 0.8 - HALF_Y)):
        count = max(1, round(abs(end - begin) / 3.3))
        step = (end - begin) / count
        COLUMNS.append((wall, begin, 4.8))
        for i in range(count):
            middle = begin + step * (i + 0.5)
            BAYS.append((wall, middle, min(1.35, abs(step) / 2 - 0.4)))
            (BANNERS if i % 2 else WINDOWS).append((wall, middle))
            COLUMNS.append((wall, begin + step * (i + 1), (4.8, 3.1, 4.8, 4.8, 2.4)[(i + count) % 5]))


SPRING, RISE, SILL = 2.7, 1.55, 0.75


def column(wall, u, tall):
    """A bundle of slim shafts. Some have broken off."""
    trim = Stones("marble_pale", int(u * 10) + 300)
    flat(trim, wall, u - 0.42, u + 0.42, 0, 0.32, 0.66, 1.05)
    flat(trim, wall, u - 0.35, u + 0.35, 0.32, 0.5, 0.58, 0.95)
    if tall > 4.4:
        flat(trim, wall, u - 0.33, u + 0.33, 4.15, 4.34, 0.56, 1.0)
        flat(trim, wall, u - 0.44, u + 0.44, 4.34, 4.66, 0.66, 1.15)
    trim.build()
    for off, out in ((-0.19, 0.33), (0.0, 0.42), (0.19, 0.33)):
        tube("marble_pale", wall.at(u + off, 0.5, out), wall.at(u + off, min(tall, 4.15) + (0.2 * off if tall < 4 else 0), out), 0.1, 0.092, 9)
    for h in (1.6, 2.9):
        if h < tall:
            for off, out in ((-0.19, 0.33), (0.0, 0.42), (0.19, 0.33)):
                ring("dead_gold", wall.at(u + off, h, out), 0.1, 0.022, n=10, sides=4)


def banner(wall, u):
    """Heavy cloth with the king's crown on it, torn at its hem."""
    half, top, long = 0.62, 4.2, 2.75
    tube("dead_gold", wall.at(u - half - 0.14, top + 0.04, 0.3), wall.at(u + half + 0.14, top + 0.04, 0.3), 0.035, 0.035, 8)
    for k in (-1, 1):
        ball("dead_gold", wall.at(u + k * (half + 0.16), top + 0.04, 0.3), 0.07, n=8)

    def cloth(narrow, out):
        def shape(s, t):
            ragged = 0.34 * abs(math.sin(9.4 * s + u)) * (t > 0.99)
            wave = 0.05 * math.sin(s * 9 + u) * (0.3 + t)
            return tuple(wall.at(u + (s * 2 - 1) * (half - narrow), top - (long - narrow * 1.2 - ragged) * t, out + wave))
        return shape

    sheet("bordeaux_dark", cloth(0.0, 0.27), 12, 8, 0.02)
    sheet("bordeaux", cloth(0.09, 0.3), 12, 8, 0.02)
    crown = [(-0.27, 0), (0.27, 0), (0.32, 0.34), (0.15, 0.17), (0.0, 0.42), (-0.15, 0.17), (-0.32, 0.34)]
    pane("dead_gold", wall, shifted(crown, u, 2.95), 0.36, 0.02)
    for k in (-1, 0, 1):
        ball("dead_gold", wall.at(u + 0.31 * k, 2.95 + (0.45 if k == 0 else 0.38), 0.37), 0.045, n=6)


def walls():
    stones, trim = Stones("marble", 5), Stones("marble_pale", 6)
    for wall, half in WALLS:
        # The storm took more of the wall the further it is from the door.
        for begin, end, high in ((-half, -half * 0.45, HIGH - 0.8), (-half * 0.45, half * 0.4, HIGH), (half * 0.4, half * 0.78, HIGH - 0.45), (half * 0.78, half, HIGH - 1.3)):
            wall.face(stones, begin, end, 0.0, high, course=0.5, tone=lambda _u, h: 1.1 - 0.1 * h, ragged=0.45)
            behind = [wall.at(u, h, d) for d in (-0.5, -0.02) for u, h in ((begin, -0.3), (end, -0.3), (end, high - 0.35), (begin, high - 0.35))]
            mesh("mortar", behind, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
        flat(trim, wall, -half, half, 0.0, 0.2, 0.16, 0.9)
    for wall, u, half in BAYS:
        inner = pointed(half - 0.16, SPRING, RISE - 0.2, 7)[1:-1]
        outer = pointed(half + 0.04, SPRING, RISE, 7)[1:-1]
        arch(trim, wall, (u, 0), inner, outer, -0.02, 0.26, 1.0)
        for k in (-1, 1):
            flat(trim, wall, u + k * (half - 0.06) - 0.1, u + k * (half - 0.06) + 0.1, SILL, SPRING, 0.24, 0.95)
        flat(trim, wall, u - half - 0.08, u + half + 0.08, SILL - 0.16, SILL, 0.36, 1.2)
    for wall, u in WINDOWS:
        half = next(h for w, m, h in BAYS if w is wall and m == u) - 0.2
        shape = pointed(half, SPRING - SILL, RISE - 0.26, 7)
        pane("black", wall, shifted(shape, u, SILL), 0.05)
        for off in (-half / 2, 0, half / 2):
            top = SPRING + (RISE - 0.4) * (1 - abs(off) / half) ** 0.6
            tube("marble_pale", wall.at(u + off, SILL, 0.14), wall.at(u + off, top, 0.14), 0.04, 0.034, 7)
    stones.build()
    trim.build()
    for place in COLUMNS:
        column(*place)
    for place in BANNERS:
        banner(*place)


def glass():
    """Panes of moonlight. The fight kindles them."""
    for wall, u in WINDOWS:
        half = next(h for w, m, h in BAYS if w is wall and m == u) - 0.22
        rows, columns = 9, 4
        for r in range(rows):
            for c in range(columns):
                h0, h1 = SILL + 0.03 + r * 0.36, SILL + (r + 1) * 0.36
                room = half if h1 < SPRING else half * max(0.0, 1 - ((h1 - SPRING) / (RISE - 0.26))) ** 0.6
                u0, u1 = -half + c * half / 2 + 0.05, -half + (c + 1) * half / 2 - 0.05
                u0, u1 = max(u0, -room), min(u1, room)
                if u1 - u0 < 0.06:
                    continue
                colour = chance.choice(("glass_lilac", "glass_lilac", "glass_plum", "glass_honey" if r > 5 else "glass_lilac"))
                pane(colour, wall, [(u + u0, h0), (u + u1, h0), (u + u1, h1), (u + u0, h1)], 0.075)


# --- the balustrade: one piece, with the court behind it at -Y and the deep ahead at +Y ---------------

def coping(stones, begin, end, tone=1.1):
    stones.block((begin, 0.0, 0.0), (end, THICK, 0.16), tone, 0.02)
    stones.block((begin, 0.03, RAIL - 0.17), (end, THICK - 0.03, RAIL), tone * 1.12, 0.03)


def corbels(stones):
    """What the balustrade rests on, beyond the end of the floor."""
    stones.block((-PIECE / 2 + 0.01, -0.02, -0.34), (PIECE / 2 - 0.01, THICK + 0.05, 0.0), 0.95, 0.0)
    for x in (-0.6, 0.1, 0.75):
        stones.solid([(x - 0.13, -0.02, -0.95), (x + 0.13, -0.02, -0.95), (x + 0.13, 0.05, -0.95), (x - 0.13, 0.05, -0.95)],
                     [(x - 0.15, -0.02, -0.34), (x + 0.15, -0.02, -0.34), (x + 0.15, THICK - 0.03, -0.34), (x - 0.15, THICK - 0.03, -0.34)], 0.9)


def baluster(x):
    lathe("marble_pale", [(0.09, 0), (0.09, 0.05), (0.05, 0.09), (0.105, 0.2), (0.1, 0.28), (0.05, 0.42), (0.045, 0.48), (0.085, 0.53), (0.085, 0.6)], (x, THICK / 2, 0.16), n=9)


def rail():
    stones = Stones("marble_pale", 12)
    coping(stones, -PIECE / 2, PIECE / 2)
    corbels(stones)
    stones.build()
    for i in range(5):
        baluster(-0.62 + i * 0.31)


def post():
    """Between two pieces, and at both ends."""
    stones = Stones("marble_pale", 13)
    stones.block((-0.2, -0.05, -0.4), (0.2, THICK + 0.08, 0.18), 1.05, 0.02)
    stones.block((-0.17, -0.02, 0.18), (0.17, THICK + 0.02, RAIL + 0.1), 1.15, 0.03)
    stones.build()
    ball("dead_gold", (0, THICK / 2, RAIL + 0.15), (0.1, 0.1, 0.09), n=8)


def broken():
    """Nothing is left of the balustrade, and the floor ends in teeth of very different length."""
    stones = Stones("marble_pale", 21)
    x = -PIECE / 2
    while x < PIECE / 2 - 0.05:
        wide = min(chance.uniform(0.16, 0.38), PIECE / 2 - x)
        out, deep = chance.uniform(-0.02, 0.62), chance.uniform(0.2, 0.42)
        left, right = out * chance.uniform(0.45, 1), out * chance.uniform(0.45, 1)
        if out > 0.06:
            stones.solid([(x + 0.01, -0.1, -deep), (x + wide - 0.01, -0.1, -deep), (x + wide - 0.01, -0.1, 0.0), (x + 0.01, -0.1, 0.0)],
                         [(x + 0.04, left, -deep * 0.55), (x + wide - 0.04, right, -deep * 0.55), (x + wide - 0.03, right, -0.02), (x + 0.03, left, -0.02)], 1.0)
        x += wide
    for x, y, size, turn in ((-0.55, 0.05, 0.2, 0.4), (0.2, -0.18, 0.15, 1.1), (0.72, 0.02, 0.11, 0.2)):
        place = [turned(x, y, turn, u * size, v * size, -0.02) for u, v in ((-1, -0.6), (1, -0.6), (1, 0.6), (-1, 0.6))]
        stones.solid(place, [(a * 0.96 + x * 0.04, b, size * 0.8) for a, b, _z in place], 1.2)
    stones.build()


def stump():
    """A cracked post beside a gap. The gap is on its +X side."""
    stones = Stones("marble_pale", 23)
    stones.block((-0.2, -0.05, -0.4), (0.16, THICK + 0.08, 0.18), 1.05, 0.02)
    stones.solid([(-0.17, -0.02, 0.18), (0.13, -0.02, 0.18), (0.13, THICK + 0.02, 0.18), (-0.17, THICK + 0.02, 0.18)],
                 [(-0.15, 0.0, 0.94), (0.02, 0.0, 0.62), (0.09, THICK - 0.02, 0.4), (-0.13, THICK, 0.8)], 1.15)
    stones.build()


def corner():
    """Where two balustrades meet: a pedestal that carries a stone beast."""
    stones = Stones("marble_pale", 25)
    stones.block((-0.42, -0.42, -0.9), (0.42, 0.42, 0.2), 0.95, 0.0)
    stones.block((-0.36, -0.36, 0.2), (0.36, 0.36, 1.05), 1.1, 0.04)
    stones.block((-0.44, -0.44, 1.05), (0.44, 0.44, 1.2), 1.2, 0.03)
    stones.build()
    gargoyle((0, 0, 1.2), PI / 4, 0.95)


# --- around it -----------------------------------------------------------------------------------

def rock(stones, wall, long, seed, narrows=1.0, rows=9):
    """The torn foundation below the court. It narrows until nothing is left."""
    deep = random.Random(seed)
    for row in range(rows):
        top, tall = -0.12 - row * 0.62, 0.62
        inward = (0.02 * row + 0.11 * row * row / 2) * narrows
        u = -long + inward * 0.8
        while u < long - inward * 0.8:
            wide = deep.uniform(0.7, 1.7)
            near = -inward + deep.uniform(-0.12, 0.16)
            drop = deep.uniform(0, 0.5) * (row > 4)
            edges = [(u, top - tall - drop), (u + wide - 0.03, top - tall - drop * 0.4), (u + wide - 0.03, top), (u, top)]
            stones.solid(wall.outline(edges, near - 1.2), wall.outline(edges, near), deep.uniform(0.6, 1.25) * (1.15 - 0.07 * row))
            u += wide


def island(x, y, top, size, seed, turn=0.0):
    """A piece of the palace that floats by itself: flat above, a torn root below."""
    stones, deep = FarStones("marble", seed), random.Random(seed)
    sides = 7
    outline = [(size * deep.uniform(0.75, 1.1) * math.cos(2 * PI * i / sides), size * deep.uniform(0.75, 1.1) * math.sin(2 * PI * i / sides)) for i in range(sides)]
    for share0, share1, z0, z1 in ((1.0, 0.92, 0, -0.5), (0.9, 0.62, -0.5, -1.5), (0.6, 0.3, -1.5, -2.6), (0.28, 0.06, -2.6, -4.0)):
        k = size / 2.2
        stones.solid([turned(x, y, turn, u * share1, v * share1, top + z1 * k) for u, v in outline],
                     [turned(x, y, turn, u * share0, v * share0, top + z0 * k) for u, v in outline], 1.15)
    stones.build()


def spire(x, y, foot, r, tall, broken_off=False):
    lathe("marble_pale", [(r * 1.15, foot), (r, foot + 0.3), (r * 0.94, foot + tall), (r * 1.2, foot + tall + 0.3), (r * 1.2, foot + tall + 0.6)], (x, y, 0), n=10, sharp=30)
    if not broken_off:
        lathe("plum_tile", [(r * 1.28, foot + tall + 0.6), (r * 0.7, foot + tall + 1.9), (r * 0.2, foot + tall + 3.6), (0.02, foot + tall + 4.4)], (x, y, 0), n=10, sharp=30)
        lathe("dead_gold", [(0.09, foot + tall + 4.3), (0.02, foot + tall + 5.0)], (x, y, 0), n=6)
    for a in (-PI / 2, 0, -PI / 4):
        for h in (0.35, 0.68):
            z = foot + tall * h
            out, across = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a))
            spot = [Vector((x + out[0] * r * 1.02 + across[0] * u, y + out[1] * r * 1.02 + across[1] * u, z + dh)) for u, dh in ((-0.13, 0), (0.13, 0), (0.13, 0.75), (-0.13, 0.75))]
            sheet("window_glow", lambda s, t, c=spot: tuple(c[0] + (c[1] - c[0]) * s + (c[3] - c[0]) * t), 1, 1, 0.012)


def stairs_to_nowhere(x, y, foot, turn, steps):
    stones = FarStones("marble_pale", steps)
    for i in range(steps):
        place = [turned(x, y, turn, u, v, foot + 0.03 + i * 0.24) for u, v in ((i * 0.42, -0.9), (i * 0.42 + 0.44, -0.9), (i * 0.42 + 0.44, 0.9), (i * 0.42, 0.9))]
        stones.solid([(a, b, z - 0.5) for a, b, z in place], place, 1.1)
    stones.build()


def far_palace():
    """Everything the court has lost. It drifts below the edge, or stands behind the high walls."""
    stones = FarStones("marble", 3)
    for wall, long, seed in ((Wall((0, -HALF_Y, 0), (1, 0, 0), (0, -1, 0)), HALF_X, 5), (Wall((HALF_X, 0, 0), (0, 1, 0), (1, 0, 0)), HALF_Y, 6)):
        rock(stones, wall, long, seed)
    # Of a pit one sees the two sides that face the eye.
    for i, (x0, y0, x1, y1) in enumerate(PITS):
        rock(stones, Wall(((x0 + x1) / 2, y1, 0), (1, 0, 0), (0, -1, 0)), (x1 - x0) / 2, 20 + i, 0.1)
        rock(stones, Wall((x0, (y0 + y1) / 2, 0), (0, 1, 0), (1, 0, 0)), (y1 - y0) / 2, 30 + i, 0.1)
    stones.build()
    # A larger court pushes everything around it further away.
    aside = lambda x, half: x + math.copysign(max(0, half), x)
    for i, (x, y, top, size) in enumerate(((-9.5, -14.6, -4.2, 2.3), (1.5, -17.8, -5.0, 3.0), (11.5, -14.4, -4.6, 1.7), (18.6, -9.6, -5.0, 2.7), (18.0, 1.8, -4.4, 2.0), (22.5, 8.0, -5.0, 2.8), (-3.5, -12.6, -3.9, 0.9), (16.6, 6.2, -3.8, 0.8))):
        island(aside(x, HALF_X - 12) if x > 12 else x, aside(y, HALF_Y - 8) if y < -12 else y, top, size, 60 + i, i * 0.7)
    spire(1.0, aside(-18.0, HALF_Y - 8), -5.0, 1.0, 1.5, True)
    spire(aside(19.0, HALF_X - 12), -9.8, -5.0, 0.9, 1.6, True)
    stairs_to_nowhere(-11.0, aside(-14.6, HALF_Y - 8), -4.2, 0.35, 7)
    stairs_to_nowhere(aside(17.0, HALF_X - 12), 1.8, -4.4, 1.2, 6)
    # Behind the high walls the rest of the palace still stands, crooked and far.
    for x, y, foot, r, tall, is_broken in ((-7.5, 14.5, -6.0, 1.7, 13.0, False), (-1.0, 18.5, -6.0, 2.1, 17.0, False), (5.5, 14.0, -6.0, 1.4, 11.0, False), (12.0, 17.5, -6.0, 1.8, 10.0, True), (-18.0, 7.5, -6.0, 1.6, 12.0, False), (-19.0, -1.5, -6.0, 1.9, 9.0, True), (-17.0, -8.5, -6.0, 1.3, 9.0, False)):
        spire(aside(x, HALF_X - 12) if x < -16 else x, aside(y, HALF_Y - 8) if y > 13 else y, foot, r, tall, is_broken)


# --- the way out ---------------------------------------------------------------------------------

DOOR = Wall((0, 0, 0), (1, 0, 0), (0, -1, 0))
DOOR_HALF, DOOR_SPRING, DOOR_RISE, FACE = 1.12, 1.3, 1.3, 0.25


def portal(is_hard):
    trim = Stones("marble_pale", 11)
    for step, (grow, front) in enumerate(((0.0, 0.42), (0.17, 0.5), (0.34, 0.58))):
        inner = pointed(DOOR_HALF + grow, DOOR_SPRING, DOOR_RISE + grow * 1.15, 7)
        outer = pointed(DOOR_HALF + grow + 0.18, DOOR_SPRING, DOOR_RISE + (grow + 0.18) * 1.15, 7)
        arch(trim, DOOR, (0, 0), inner, outer, FACE - 0.05, front, 1.0 + 0.1 * step)
    for k in (-1, 1):
        trim.block((k * 1.46 - 0.32, -0.66, 0), (k * 1.46 + 0.32, -0.2, 0.32), 1.1)
    trim.build()
    pane("black", DOOR, pointed(DOOR_HALF, DOOR_SPRING, DOOR_RISE, 7), FACE + 0.01, 0.02)
    high = DOOR_SPRING + DOOR_RISE + 0.62
    crown = [(-0.5, 0), (0.5, 0), (0.6, 0.55), (0.28, 0.3), (0.0, 0.72), (-0.28, 0.3), (-0.6, 0.55)]
    pane("dead_gold", DOOR, shifted(crown, 0, high), 0.42, 0.1)
    for u, h in ((-0.59, 0.6), (0.0, 0.78), (0.59, 0.6)):
        ball("glass_plum" if is_hard else "gold", DOOR.at(u, high + h, 0.47), 0.075, n=8)
    if is_hard:
        for k in (-1, 1):
            chain(DOOR.at(k * 1.5, high - 0.1, 0.62), DOOR.at(-k * 0.5, 1.0, 0.62), 0.06)


def gate():
    """Two gilded leaves. The game slides them away."""
    shape = pointed(DOOR_HALF - 0.02, DOOR_SPRING, DOOR_RISE - 0.03, 7)
    pane("wood_dark", DOOR, shape, FACE + 0.06, 0.06)
    for i in range(-3, 4):
        u = i * 0.3
        top = DOOR_SPRING + DOOR_RISE * (1 - abs(u) / DOOR_HALF) ** 0.62 - 0.12
        tube("dead_gold", DOOR.at(u, 0.05, FACE + 0.15), DOOR.at(u, top, FACE + 0.15), 0.026, 0.026, 6)
    for h in (0.45, 1.25):
        tube("dead_gold", DOOR.at(-DOOR_HALF + 0.05, h, FACE + 0.15), DOOR.at(DOOR_HALF - 0.05, h, FACE + 0.15), 0.034, 0.034, 6)
    ring("gold", DOOR.at(0, 1.25, FACE + 0.17), 0.3, 0.035, (PI / 2, 0, 0), n=20)


def brazier():
    """A gilded bowl on a marble foot, for the balustrade and beside the door."""
    lathe("marble_pale", [(0.2, 0), (0.18, 0.06), (0.075, 0.13), (0.07, 0.24), (0.13, 0.3)], n=12)
    lathe("dead_gold", [(0.1, 0.28), (0.2, 0.36), (0.26, 0.47), (0.22, 0.46), (0.1, 0.4)], n=14)
    for i in range(6):
        a = i * PI / 3
        lathe("dead_gold", [(0.03, 0), (0.0005, 0.1)], (0.245 * math.cos(a), 0.245 * math.sin(a), 0.45), n=5)


def candle_dish():
    """Half-burnt candles in a gilded dish. The game lights them."""
    lathe("dead_gold", [(0.1, 0), (0.17, 0.03), (0.2, 0.07), (0.17, 0.055), (0.02, 0.05)], n=12)
    candles((0, 0, 0.05), 4, random.Random(8), 0.1, lit=False)


def fallen_column():
    """Two drums of a column that lies across the court. It fills 3.4 by 1 metres."""
    for x0, x1, r in ((-1.68, -0.1, 0.42), (0.08, 1.45, 0.42)):
        lathe("marble_pale", [(r * 0.86, 0), (r, 0.05), (r, x1 - x0 - 0.06), (r * 0.8, x1 - x0)], (x0, 0, r), (0, PI / 2, 0), n=14, sharp=30)
        for h in (0.12, x1 - x0 - 0.14):
            ring("dead_gold", (x0 + h, 0, r), r, 0.028, (0, PI / 2, 0), n=18, sides=4)
    stones = Stones("marble_pale", 31)
    stones.block((1.3, -0.5, 0), (1.7, 0.5, 0.8), 1.15, 0.05)
    stones.build()


def standing_stump():
    """What is left of a column on its foot. It fills one square metre."""
    stones = Stones("marble_pale", 33)
    stones.block((-0.5, -0.5, 0), (0.5, 0.5, 0.24), 1.05, 0.03)
    stones.build()
    lathe("marble_pale", [(0.46, 0.24), (0.4, 0.34), (0.38, 0.42), (0.36, 1.1)], n=14, sharp=30)
    ring("dead_gold", (0, 0, 0.44), 0.385, 0.03, n=18, sides=4)
    for i in range(7):
        a = i * 2 * PI / 7
        lathe("marble_pale", [(0.15, 0), (0.1, 0.12 + 0.3 * abs(math.sin(i * 1.7))), (0.0005, 0.2 + 0.42 * abs(math.sin(i * 1.7)))], (0.2 * math.cos(a), 0.2 * math.sin(a), 1.05), n=5)


def wrecking_ball():
    """A studded iron ball just above the floor, and the chain that leads out of the picture."""
    ball("dark_steel", (0, 0, 0.8), 0.7, n=18)
    for z, r in ((0.8, 0.705), (1.12, 0.63), (0.48, 0.63)):
        ring("dead_gold", (0, 0, z), r, 0.035, n=28, sides=4)
    for row, count in ((0.8, 10), (1.28, 6), (0.32, 6)):
        r = math.sqrt(max(0.0, 0.7 ** 2 - (row - 0.8) ** 2))
        for i in range(count):
            a = 2 * PI * (i + 0.5) / count
            way = Vector((r * math.cos(a), r * math.sin(a), row - 0.8)).normalized()
            lathe("parade_steel", [(0.085, 0), (0.05, 0.06), (0.0005, 0.17)], tuple(Vector((0, 0, 0.8)) + way * 0.68), way.to_track_quat("Z", "Y").to_euler(), n=6)
    lathe("dead_gold", [(0.2, 1.42), (0.16, 1.56), (0.07, 1.62)], n=10)
    chain((0, 0, 1.6), (0, 0, 10.8), 0.11)


def mast():
    """Stands on a post of the balustrade and carries a pennant."""
    lathe("dead_gold", [(0.09, 0), (0.09, 0.05), (0.045, 0.1)], n=8)
    tube("dead_gold", (0, 0, 0.08), (0, 0, 2.0), 0.032, 0.026, 7)
    ball("dead_gold", (0, 0, 2.08), (0.07, 0.07, 0.09), n=8)
    ring("dead_gold", (0, 0, 1.92), 0.05, 0.014, n=8, sides=4)


def ledge():
    """A loose piece of the terrace, four metres square: the terrace behind it at +Y, the deep ahead at -Y."""
    size = 2.0
    box("mortar", (0, 0, -0.085), (2 * size, 2 * size, 0.09), bevel=0)
    ivory, plum = Slabs("marble_tile", 3), Slabs("plum_tile", 4)
    for i in range(-3, 4):
        for j in range(-3, 4):
            if (i + j) % 2:
                continue
            corners = within([(i + 0.98, j), (i, j + 0.98), (i - 0.98, j), (i, j - 0.98)], (-size, -size, size, size - 0.05))
            if len(corners) < 3:
                continue
            high = -0.014 - chance.uniform(0.0, 0.018)
            (ivory if i % 2 else plum).solid([(*p, -0.075) for p in corners], [(*p, high) for p in corners], 0.92, 0.2)
    ivory.build()
    plum.build()
    root = Stones("marble", 44)
    for row, share in enumerate((1.0, 0.94, 0.8, 0.5)):
        z, long = -0.13 - row * 0.5, size * share
        x = -long
        while x < long - 0.2:
            wide = min(chance.uniform(0.7, 1.4), long - x)
            root.block((x + 0.01, -long + chance.uniform(0, 0.12), z - 0.5 - chance.uniform(0, 0.3) * (row > 1)), (x + wide - 0.01, long - 0.02, z), 1.1 - 0.1 * row, 0.0)
            x += wide
    root.build()


DAIS_HALF, DAIS_BACK, DAIS_FRONT, STAIRS, DAIS_HIGH = 4.5, -2.5, 2.5, 3.0, 1.2


def throne_dais():
    """Where the throne stood before it walked away. Its back is at the west wall and its stairs lead east."""
    stones, tiles = Stones("marble_pale", 51), Slabs("marble_tile", 52)
    count, high = 6, DAIS_HIGH / 6
    for i in range(count):
        x1 = DAIS_FRONT + STAIRS - i * STAIRS / count
        y = -DAIS_HALF
        while y < DAIS_HALF - 0.01:
            wide = stones.random.uniform(1.0, 1.7)
            wide = DAIS_HALF - y if DAIS_HALF - y - wide < 0.8 else wide
            stones.block((x1 - STAIRS / count - 0.08, y + 0.008, max(0, (i - 1) * high)), (x1, y + wide - 0.008, (i + 1) * high - 0.004), 1.0 + 0.03 * i, 0.012)
            y += wide
    box("mortar", (0, 0, 0.56), (4.9, 8.9, 1.12), bevel=0)
    for k in (-1, 1):
        x = DAIS_BACK
        while x < DAIS_FRONT - 0.01:
            wide = min(1.25, DAIS_FRONT - x)
            stones.block((x + 0.01, k * DAIS_HALF - 0.09, 0), (x + wide - 0.01, k * DAIS_HALF + 0.09, DAIS_HIGH - 0.16), 0.9, 0.01)
            x += wide
        stones.block((DAIS_BACK, k * DAIS_HALF - 0.14, DAIS_HIGH - 0.16), (DAIS_FRONT, k * DAIS_HALF + 0.14, DAIS_HIGH), 1.15, 0.02)
    for i in range(-3, 4):
        for j in range(-5, 6):
            if (i + j) % 2 == 0:
                corners = within([(i + 0.98, j), (i, j + 0.98), (i - 0.98, j), (i, j - 0.98)], (DAIS_BACK, -DAIS_HALF + 0.14, DAIS_FRONT - 0.08, DAIS_HALF - 0.14))
                if len(corners) > 2:
                    tiles.solid([(*p, 1.1) for p in corners], [(*p, DAIS_HIGH - 0.012) for p in corners], 1.05)
    stones.build()
    tiles.build()
    # The carpet lies on every step, and is torn where the throne has dragged it along.
    way = [(-1.0, DAIS_HIGH)] + [p for i in reversed(range(count)) for p in ((DAIS_FRONT + STAIRS - (i + 1) * STAIRS / count + 0.012 * (i < count - 1), (i + 1) * high), (DAIS_FRONT + STAIRS - i * STAIRS / count + 0.012, (i + 1) * high))] + [(DAIS_FRONT + STAIRS + 0.012, 0.0), (DAIS_FRONT + STAIRS + 0.7, 0.0)]
    for colour, half, up in (("bordeaux_dark", 1.3, 0.006), ("bordeaux", 1.12, 0.012)):
        verts = [(x, k * half, z + up) for x, z in way for k in (-1, 1)]
        mesh(colour, verts, [(i, i + 1, i + 3, i + 2) for i in range(0, len(verts) - 2, 2)], thick=0.006)
    for r in (1.0, 1.25):
        ring("dead_gold", (-1.1, 0, DAIS_HIGH + 0.004), r, 0.03, scale=(1, 1, 0.4), n=40, sides=4)


COURT = (12, 8)
# Pits are (x0, y0, x1, y1).
PLANS = {
    "gallery": (15, 6), "bridge": (14, 9, ((-10, -3, -2, 3), (2, -3, 10, 3))), "throne": (14, 9),
    "yard": (11, 10), "ring": (11, 10, ((-4, -4, 4, 4),)), "terrace": (*COURT, (), False),
}
# These look like another plan's.
SHARED = {"throne_walls", "throne_glass", "ring_walls", "ring_glass", "terrace_floor"}
PARTS = {"floor": floor, "walls": walls, "glass": glass, "far": far_palace}
PIECES = {
    "rail": rail, "broken": broken, "stump": stump, "post": post, "corner": corner, "far": far_palace,
    "portal": lambda: portal(False), "hard_portal": lambda: portal(True), "gate": gate, "brazier": brazier,
    "candles": candle_dish, "fallen_column": fallen_column, "stump_column": standing_stump, "ball": wrecking_ball,
    "mast": mast, "ledge": ledge, "throne_dais": throne_dais,
}


def make(name, build):
    start(has_stone=True)
    build()
    finish("dungeon/palace_" + name)


if __name__ == "__main__":
    # Names after "--" build only those plans and pieces.
    wanted = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else ["floor", "walls", "glass", *PIECES, *PLANS]
    for name in wanted:
        lay_out(*PLANS.get(name, COURT))
        if name not in PLANS:
            make(name, {**PARTS, **PIECES}[name])
            continue
        for part, build in PARTS.items():
            if f"{name}_{part}" not in SHARED:
                chance.seed(41)
                make(f"{name}_{part}", build)
