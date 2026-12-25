"""The sunken library: a reading hall whose shelves reach up into the dark, and water behind its glass."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from masonry import *  # noqa: E402,F403

HIGH, LOW = 5.6, 0.86


def raise_walls(half_x, half_y):
    global HALF_X, HALF_Y, NORTH, WEST, SOUTH_INSIDE, SOUTH_OUTSIDE, EAST_INSIDE, EAST_OUTSIDE
    HALF_X, HALF_Y = half_x, half_y
    NORTH = Wall((0, HALF_Y, 0), (1, 0, 0), (0, -1, 0))
    WEST = Wall((-HALF_X, 0, 0), (0, 1, 0), (1, 0, 0))
    SOUTH_INSIDE = Wall((0, -HALF_Y, 0), (1, 0, 0), (0, 1, 0))
    SOUTH_OUTSIDE = Wall((0, -HALF_Y - 0.5, 0), (1, 0, 0), (0, -1, 0))
    EAST_INSIDE = Wall((HALF_X, 0, 0), (0, 1, 0), (-1, 0, 0))
    EAST_OUTSIDE = Wall((HALF_X + 0.5, 0, 0), (0, 1, 0), (1, 0, 0))


raise_walls(12.0, 8.0)
LEATHER = ("book_brown", "book_green", "book_blue", "book_plum", "book_ochre", "book_brown", "book_green")
MOSAIC = 3.1
chance = random.Random(19)


class Boxes:
    """Many plain boxes in few parts: one for each colour, every box with a shade of its own."""

    def __init__(self):
        self.verts, self.faces, self.tones = {}, {}, {}

    def add(self, colour, corners, tone=1.0):
        """corners: four at the bottom and the same four at the top."""
        verts = self.verts.setdefault(colour, [])
        first = len(verts)
        verts += [tuple(c) for c in corners]
        self.tones.setdefault(colour, []).extend([tone] * 8)
        sides = ((0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7))
        self.faces.setdefault(colour, []).extend(tuple(first + i for i in side) for side in sides)

    def on_wall(self, colour, wall, us, hs, ds, tone=1.0, lean=0.0):
        """lean moves the top along the wall."""
        (u0, u1), (h0, h1), (d0, d1) = us, hs, ds
        self.add(colour, [wall.at(u, h0, d) for u, d in ((u0, d0), (u1, d0), (u1, d1), (u0, d1))]
                 + [wall.at(u + lean, h1, d) for u, d in ((u0, d0), (u1, d0), (u1, d1), (u0, d1))], tone)

    def turned(self, colour, at, size, turn, tone=1.0):
        spin = Quaternion((0, 0, 1), turn)
        x, y = size[0] / 2, size[1] / 2
        self.add(colour, [Vector(at) + spin @ Vector((a, b, z)) for z in (0, size[2]) for a, b in ((-x, -y), (x, -y), (x, y), (-x, y))], tone)

    def build(self):
        for colour, verts in self.verts.items():
            part = mesh(colour, verts, self.faces[colour], sharp=20)
            colours = part.data.color_attributes["Color"].data
            for i, tone in enumerate(self.tones[colour]):
                r, g, b, a = colours[i].color
                colours[i].color = (r * tone, g * tone, b * tone, a)


def books(boxes, wall, begin, end, foot, room, depth, fullness=0.93):
    """A row of books: thick and thin, some lean, some are gone."""
    u = begin + 0.02
    while u < end - 0.07:
        if chance.random() > fullness:
            u += chance.uniform(0.08, 0.3)
            continue
        wide = chance.uniform(0.045, 0.115)
        tall = room * chance.uniform(0.62, 0.93)
        if u + wide > end - 0.02:
            break
        out = depth - chance.uniform(0.02, 0.09)
        lean = chance.uniform(-0.05, 0.05) if chance.random() < 0.12 else 0.0
        lean = max(begin - u, min(lean, end - u - wide))
        colour, tone = chance.choice(LEATHER), chance.uniform(0.6, 1.35)
        boxes.on_wall(colour, wall, (u, u + wide), (foot, foot + tall), (0.06, out), tone, lean)
        if chance.random() < 0.3 and lean == 0:
            for share in (0.18, 0.8):
                boxes.on_wall("dead_gold", wall, (u, u + wide), (foot + tall * share, foot + tall * share + 0.022), (out - 0.02, out + 0.004))
        u += wide + 0.006


def bookcase(boxes, wall, begin, end, tall, depth=0.5, rows=7):
    """Shelves between two uprights. The dark seems to have eaten the upper ones."""
    boxes.on_wall("library_wood", wall, (begin, end), (0, tall), (0.0, 0.05), 0.35)
    for u in (begin, end):
        boxes.on_wall("library_wood", wall, (u - 0.07, u + 0.07), (0, tall), (0.0, depth + 0.03), 1.1)
    boxes.on_wall("library_wood", wall, (begin - 0.1, end + 0.1), (0, 0.16), (0.0, depth + 0.07), 0.9)
    boxes.on_wall("library_wood", wall, (begin - 0.13, end + 0.13), (tall, tall + 0.16), (0.0, depth + 0.1), 1.3)
    boxes.on_wall("dead_gold", wall, (begin - 0.13, end + 0.13), (tall + 0.05, tall + 0.08), (0.0, depth + 0.112))
    step = (tall - 0.16) / rows
    for row in range(rows):
        foot = 0.16 + row * step
        if row:
            boxes.on_wall("library_wood", wall, (begin, end), (foot - 0.035, foot), (0.0, depth), 1.0)
        books(boxes, wall, begin + 0.07, end - 0.07, foot, step - 0.05, depth, 0.95 if row else 0.8)


def pilaster(wall, u, half=0.3):
    stones = Stones("library_pale", int(u * 10) + 400)
    for low, high, grow, out in ((0, 0.4, 0.09, 0.62), (0.4, 0.55, 0.04, 0.56), (4.2, 4.4, 0.05, 0.56), (4.4, 4.7, 0.12, 0.64)):
        w = half + grow
        stones.solid(wall.outline([(u - w, low), (u + w, low), (u + w, high), (u - w, high)], -0.02),
                     wall.outline([(u - w + 0.03, low + 0.01), (u + w - 0.03, low + 0.01), (u + w - 0.03, high - 0.01), (u - w + 0.03, high - 0.01)], out), 1 - 0.08 * low)
    stones.build()
    for off in (-0.17, 0.0, 0.17):
        tube("library_stone", wall.at(u + off, 0.55, 0.38 if off else 0.44), wall.at(u + off, 4.2, 0.38 if off else 0.44), 0.095, 0.085, 8)


def vault(stones, wall, begin, end):
    """The pointed arch over a bay."""
    half = (end - begin) / 2
    rise = min(half * 0.62, 0.95)
    outer = pointed(half - 0.1, 4.5, rise, 8)[1:-1]
    inner = pointed(half - 0.28, 4.5, rise - 0.2, 8)[1:-1]
    arch(stones, wall, ((begin + end) / 2, 0), inner, outer, -0.02, 0.3, 0.8)


def ladder(wall, u, tall):
    for k in (-1, 1):
        tube("wood", wall.at(u + 0.2 * k, 0.02, 1.02), wall.at(u + 0.2 * k, tall, 0.62), 0.028, 0.026, 6)
    for i in range(1, round(tall / 0.32)):
        share = i * 0.32 / tall
        tube("wood_dark", wall.at(u - 0.2, i * 0.32, 1.02 - 0.4 * share), wall.at(u + 0.2, i * 0.32, 1.02 - 0.4 * share), 0.02, 0.02, 5)


# The tall windows: wall, place along it, foot, half width, height.
WINDOWS = ((WEST, -3.1, 0.75, 1.0, 4.1), (WEST, 3.1, 0.75, 1.0, 4.1), (NORTH, 8.7, 0.95, 0.95, 3.9))
# Where the shelves stand: wall, begin, end.
CASES = ((NORTH, -11.45, -8.75), (NORTH, -7.85, -5.15), (NORTH, -4.25, -2.35),
         (WEST, -7.5, -5.0), (WEST, -1.2, 1.2), (WEST, 5.0, 6.9))
PILLARS = ((NORTH, -8.3), (NORTH, -4.7), (NORTH, -1.9), (NORTH, 1.9), (NORTH, 7.05), (NORTH, 10.4),
           (WEST, -4.55), (WEST, -1.65), (WEST, 1.65), (WEST, 4.55))
BAYS = ((NORTH, (-11.9, -8.3, -4.7, -1.9, 1.9)), (NORTH, (7.05, 10.4)), (WEST, (-4.55, -1.65, 1.65, 4.55)))
LADDERS = ((NORTH, -7.2, 3.9), (WEST, 0.5, 3.8))


def window_frame(stones, wall, u, low, half, tall):
    spring = tall - half * 1.3
    glass = pointed(half, spring, half * 1.3, 6)
    frame = pointed(half + 0.2, spring, half * 1.3 + 0.24, 6, -0.12)
    arch(stones, wall, (u, low), glass, frame, 0.0, 0.34, 1.2)
    stones.solid(wall.outline([(u - half - 0.3, low - 0.18), (u + half + 0.3, low - 0.18), (u + half + 0.3, low), (u - half - 0.3, low)], 0),
                 wall.outline([(u - half - 0.26, low - 0.15), (u + half + 0.26, low - 0.15), (u + half + 0.26, low - 0.03), (u - half - 0.26, low - 0.03)], 0.42), 1.3)
    pane("black", wall, shifted(glass, u, low), 0.05)
    # Iron bars hold the sea back.
    for k in (-1, 0, 1):
        x = u + k * half * 0.5
        top = low + spring + half * 1.3 * (1 - abs(k) * 0.42) - 0.02
        tube("dark_steel", wall.at(x, low, 0.15), wall.at(x, top, 0.15), 0.028, 0.028, 6)
    for i in range(1, 4):
        h = low + i * spring / 3.6
        tube("dark_steel", wall.at(u - half, h, 0.16), wall.at(u + half, h, 0.16), 0.024, 0.024, 6)
        for k in (-1, 0, 1):
            ball("dead_gold", wall.at(u + k * half * 0.5, h, 0.19), 0.045, n=6)


def glass():
    """Dark water stands behind the panes, paler towards the surface."""
    for wall, u, low, half, tall in WINDOWS:
        spring = tall - half * 1.3
        rows, columns = 11, 6
        shape = pointed(half - 0.02, spring, half * 1.3 - 0.02, 10, 0.02)
        def widest(h):
            """Half the width of the window at this height."""
            if h <= spring:
                return half - 0.02
            rim = [p for p in shape[1:-1] if p[0] >= 0]
            for (a, ha), (b, hb) in zip(rim, rim[1:]):
                if min(ha, hb) <= h <= max(ha, hb):
                    return a + (b - a) * (h - ha) / (hb - ha) if hb != ha else a
            return 0.0
        for r in range(rows):
            h0, h1 = tall * r / rows + 0.02, tall * (r + 1) / rows
            w0, w1 = widest(h0), widest(h1)
            for c in range(columns):
                s0, s1 = 2 * c / columns - 1 + 0.02, 2 * (c + 1) / columns - 1 - 0.02
                corners = [(s0 * w0, h0), (s1 * w0, h0)] + ([(s1 * w1, h1 - 0.02), (s0 * w1, h1 - 0.02)] if w1 > 0.03 else [((s0 + s1) / 2 * max(w1, 0.01), h1 - 0.02)])
                if w0 < 0.05:
                    continue
                height = r / rows + chance.uniform(-0.18, 0.18)
                colour = "glass_deep" if height < 0.42 else "glass_sea" if height < 0.8 else "glass_jade"
                pane(colour, wall, shifted(corners, u, low), 0.075)


def floor():
    box("mortar", (0, 0, -0.072), (2 * HALF_X, 2 * HALF_Y, 0.09), bevel=0)
    slabs = Slabs("library_tile", 3)
    shade = slab_shade(HALF_X, HALF_Y)
    side = 1.0
    for i in range(int(2 * HALF_X / side)):
        for j in range(int(2 * HALF_Y / side)):
            x, y = -HALF_X + i * side, -HALF_Y + j * side
            if math.hypot(x + side / 2, y + side / 2) < MOSAIC - 0.75:
                continue
            g = 0.014
            corners = [(x + g, y + g), (x + side - g, y + g), (x + side - g, y + side - g), (x + g, y + side - g)]
            high = -0.012 - chance.uniform(0.0, 0.016)
            tone = (1.2 if (i + j) % 2 else 0.8)
            slabs.solid([(*p, -0.07) for p in corners], [(*p, high) for p in corners], tone, 0.13, shade)
    # The heart of the hall: a compass of pale stone and gold.
    pale = Slabs("library_pale", 8)
    for r0, r1, count, tone, turn in ((0.0, 0.62, 8, 1.0, 0.0), (0.66, 1.7, 16, 0.62, 0.0), (1.78, 2.35, 24, 0.95, 0.06), (2.43, MOSAIC, 32, 0.6, 0.0)):
        for i in range(count):
            a0, a1 = turn + 2 * PI * i / count, turn + 2 * PI * (i + 1) / count
            gap = 0.012
            ring_of = [(r1 * math.cos(a0 + gap / r1), r1 * math.sin(a0 + gap / r1)), (r1 * math.cos(a1 - gap / r1), r1 * math.sin(a1 - gap / r1))]
            if r0:
                ring_of += [(r0 * math.cos(a1 - gap / r0), r0 * math.sin(a1 - gap / r0)), (r0 * math.cos(a0 + gap / r0), r0 * math.sin(a0 + gap / r0))]
            else:
                ring_of += [(0.02 * math.cos((a0 + a1) / 2), 0.02 * math.sin((a0 + a1) / 2))]
            pale.solid([(*p, -0.07) for p in ring_of], [(*p, -0.004) for p in ring_of], tone * (1.0 if i % 2 else 0.82), 0.1)
    pale.build()
    slabs.build()
    for r in (0.64, 1.74, 2.39, MOSAIC + 0.03):
        ring("dead_gold", (0, 0, -0.008), r, 0.03, scale=(1, 1, 0.4), n=64, sides=4)
    for i in range(8):
        a, long = i * PI / 4, (2.3 if i % 2 == 0 else 1.65)
        tip, left, right = ((r * math.cos(a + t), r * math.sin(a + t)) for r, t in ((long, 0), (0.7, 0.2), (0.7, -0.2)))
        spike = [tip, left, (0.66 * math.cos(a), 0.66 * math.sin(a)), right]
        verts = [(*p, z) for z in (-0.02, 0.003) for p in spike]
        mesh("dead_gold", verts, [(0, 1, 2, 3), (4, 5, 6, 7)] + [(k, (k + 1) % 4, (k + 1) % 4 + 4, k + 4) for k in range(4)])


def pile(boxes, at, count, turn=0.0):
    """Books that somebody stacked and never put back."""
    x, y, z = at
    for _ in range(count):
        thick = chance.uniform(0.05, 0.1)
        long, wide = chance.uniform(0.3, 0.42), chance.uniform(0.22, 0.3)
        angle = turn + chance.uniform(-0.5, 0.5)
        tone = chance.uniform(0.7, 1.3)
        boxes.turned("page", (x, y, z + 0.012), (long - 0.03, wide - 0.03, thick - 0.024), angle, chance.uniform(0.7, 1.0))
        colour = chance.choice(LEATHER)
        boxes.turned(colour, (x, y, z), (long, wide, 0.012), angle, tone)
        boxes.turned(colour, (x, y, z + thick - 0.012), (long, wide, 0.012), angle, tone)
        z += thick
    return z


# Candles on the walls, which the game lights one by one: wall, place along it, height, distance.
CANDLES = ((NORTH, -10.1, 0.0, 0.75), (NORTH, -6.5, 0.0, 0.75), (NORTH, 3.0, 0.0, 0.3), (NORTH, 11.3, 0.0, 0.3),
           (WEST, -6.3, 0.0, 0.75), (WEST, 7.45, 0.0, 0.3),
           (SOUTH_INSIDE, -7.0, LOW, -0.25), (SOUTH_INSIDE, 1.2, LOW, -0.25), (SOUTH_INSIDE, 8.2, LOW, -0.25),
           (EAST_INSIDE, -5.2, LOW, -0.25), (EAST_INSIDE, 0.6, LOW, -0.25), (EAST_INSIDE, 5.6, LOW, -0.25))
# What was saved from the water, on the low walls: wall, place along it, books.
PILES = ((SOUTH_INSIDE, -9.6, 2), (SOUTH_INSIDE, -3.2, 3), (SOUTH_INSIDE, 4.6, 2), (SOUTH_INSIDE, 11.0, 3), (EAST_INSIDE, -2.4, 3), (EAST_INSIDE, 3.2, 2))


def parapet(stones, inside, outside, half):
    inside.face(stones, -half, half, 0.0, LOW - 0.12, course=0.37)
    outside.face(stones, -half, half, -1.7, LOW - 0.12, tone=lambda _u, h: max(0.02, min(1.0, 0.75 + h * 0.5)))
    u = -half
    while u < half - 0.01:
        wide = chance.uniform(0.8, 1.3)
        if half - u - wide < 0.5:
            wide = half - u
        a, b = inside.at(u + 0.01, LOW - 0.12, 0.05), outside.at(u + wide - 0.01, LOW, 0.05)
        stones.block([min(p) for p in zip(a, b)], [max(p) for p in zip(a, b)], 1.25, 0.03)
        u += wide


def walls():
    stones, trim, boxes = Stones("library_stone", 5), Stones("library_pale", 6), Boxes()
    dark = lambda _u, h: 1.15 - 0.15 * h
    for wall, half in ((NORTH, HALF_X + 0.5), (WEST, HALF_Y)):
        wall.face(stones, -half, half, 0.0, HIGH, course=0.5, tone=dark, ragged=0.35)
        behind = [wall.at(u, h, d) for d in (-0.5, -0.02) for u, h in ((-half, -0.3), (half, -0.3), (half, HIGH - 0.35), (-half, HIGH - 0.35))]
        mesh("mortar", behind, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
    parapet(stones, SOUTH_INSIDE, SOUTH_OUTSIDE, HALF_X + 0.5)
    parapet(stones, EAST_INSIDE, EAST_OUTSIDE, HALF_Y)
    box("mortar", (0, -HALF_Y - 0.25, 0.05), (2 * HALF_X + 0.9, 0.46, 1.3), bevel=0)
    box("mortar", (HALF_X + 0.25, 0, 0.05), (0.46, 2 * HALF_Y - 0.1, 1.3), bevel=0)

    for i, (wall, begin, end) in enumerate(CASES):
        bookcase(boxes, wall, begin, end, 4.0 if i % 2 else 4.25)
    for wall, u in PILLARS:
        pilaster(wall, u)
    for window in WINDOWS:
        window_frame(trim, *window)
    for bays in BAYS:
        for begin, end in zip(bays[1], bays[1][1:]):
            vault(trim, bays[0], begin, end)
    for foot in LADDERS:
        ladder(*foot)

    for wall, u, count in PILES:
        pile(boxes, wall.at(u, LOW, -0.25), count, wall.turn())
    boxes.build()
    stones.build()
    trim.build()
    for wall, u, h, d in CANDLES:
        candles(wall.at(u, h, d), 4, chance, 0.12, False)


# --- things in the way ---------------------------------------------------------------------------

FALLEN = (3.6, 1.0, 0.84)


def fallen_case():
    """A bookcase that fell on its back, with its books still inside."""
    x, y, z = (side / 2 for side in FALLEN)
    boxes = Boxes()
    top = 2 * z
    boxes.turned("library_wood", (0, 0, 0), (2 * x, 2 * y, 0.08), 0, 0.5)
    for k in (-1, 1):
        boxes.turned("library_wood", (0, k * (y - 0.05), 0), (2 * x, 0.1, top - 0.1), 0, 1.15)
        boxes.turned("library_wood", (k * (x - 0.07), 0, 0), (0.14, 2 * y, top - 0.06), 0, 1.3)
        boxes.turned("dead_gold", (k * (x - 0.07), 0, top - 0.06), (0.15, 2 * y, 0.02), 0)
    for i in range(1, 5):
        boxes.turned("library_wood", (-x + i * 2 * x / 5, 0, 0), (0.05, 2 * y - 0.2, top - 0.16), 0, 1.0)
    for i in range(5):
        middle = -x + (i + 0.5) * 2 * x / 5
        side = -y + 0.14
        while side < y - 0.2:
            thick = chance.uniform(0.05, 0.11)
            if chance.random() < 0.88:
                tall = chance.uniform(0.38, 0.62)
                boxes.turned(chance.choice(LEATHER), (middle + chance.uniform(-0.04, 0.04), side + thick / 2, 0.08), (tall, thick, chance.uniform(0.44, 0.66)), chance.uniform(-0.05, 0.05), chance.uniform(0.6, 1.35))
            side += thick + 0.006
    boxes.build()
    lathe("dead_gold", [(0.09, 0), (0.06, 0.03), (0.0005, 0.045)], (x - 0.07, 0, top - 0.045), n=10)


STANDING = (0.5, 5.0, 1.6)


def standing_case():
    """A low, long bookcase. It falls over its front edge, which lies on the origin, towards +X."""
    thick, long, tall = STANDING
    boxes = Boxes()
    front = Wall((-thick, 0, 0), (0, 1, 0), (1, 0, 0))
    end = long / 2 - 0.13
    bookcase(boxes, front, -end, end, tall - 0.16, thick - 0.112, 3)
    for u in (-end / 3, end / 3):
        boxes.on_wall("library_wood", front, (u - 0.05, u + 0.05), (0, tall - 0.16), (0.0, thick - 0.08), 1.1)
    # Its back is what one sees once it has fallen.
    for i in range(8):
        u = -end + i * end / 4
        boxes.on_wall("library_wood", front, (u + 0.02, u + end / 4 - 0.02), (0.18, tall - 0.18), (-0.01, 0.0), chance.uniform(0.8, 1.2))
    boxes.build()


def desk():
    """A round reading table, heavy with books."""
    trim = Stones("library_pale", 31)
    around = lambda r, z: [(r * math.cos(2 * PI * i / 12), r * math.sin(2 * PI * i / 12), z) for i in range(12)]
    trim.solid(around(0.62, 0), around(0.56, 0.14), 0.9)
    trim.solid(around(0.3, 0.14), around(0.3, 0.62), 0.8)
    trim.build()
    lathe("library_wood", [(1.0, 0.66), (1.06, 0.7), (1.06, 0.78), (0.98, 0.8)], n=24)
    lathe("library_wood", [(0.32, 0.56), (0.7, 0.67)], n=16)
    ring("dead_gold", (0, 0, 0.74), 1.055, 0.022, n=28, sides=4)
    boxes = Boxes()
    for x, y, count, turn in ((-0.5, 0.35, 4, 0.3), (0.52, 0.32, 3, 1.2), (0.42, -0.55, 2, -0.4)):
        pile(boxes, (x, y, 0.8), count, turn)
    # One lies open where the reader left.
    for k in (-1, 1):
        boxes.turned("page", (-0.35 + 0.17 * k, -0.42, 0.81), (0.32, 0.44, 0.035), 0.12, 1.15)
    boxes.turned("book_plum", (-0.35, -0.42, 0.8), (0.72, 0.5, 0.012), 0.12)
    boxes.build()
    lathe("dead_gold", [(0.09, 0), (0.03, 0.03), (0.02, 0.14), (0.07, 0.17), (0.05, 0.18)], (0.02, 0.05, 0.8), n=10)
    lathe("wax", [(0.034, 0), (0.028, 0.14), (0.01, 0.135)], (0.02, 0.05, 0.97), n=7)


def candelabrum():
    """Unlit. A blow of light is all it needs."""
    lathe("dark_steel", [(0.3, 0), (0.29, 0.05), (0.12, 0.11), (0.05, 0.2)], n=12)
    ring("dead_gold", (0, 0, 0.055), 0.28, 0.016, n=16, sides=4)
    lathe("dark_steel", [(0.042, 0.14), (0.032, 0.6), (0.036, 1.18)], n=8)
    for z, r in ((0.42, 0.062), (0.8, 0.055), (1.14, 0.07)):
        ball("dead_gold", (0, 0, z), (r, r, r * 0.8), n=8)
    places = [(0.0, 0.0, 1.32)]
    for i in range(6):
        a = i * PI / 3
        x, y = 0.25 * math.cos(a), 0.25 * math.sin(a)
        places.append((x, y, 1.22))
        tube("dark_steel", (0, 0, 1.0), (x * 0.75, y * 0.75, 1.02), 0.02, 0.02, 5)
        tube("dark_steel", (x * 0.75, y * 0.75, 1.02), (x, y, 1.2), 0.02, 0.017, 5)
    tube("dark_steel", (0, 0, 1.18), (0, 0, 1.3), 0.026, 0.02, 6)
    for x, y, z in places:
        lathe("dead_gold", [(0.025, -0.02), (0.06, 0.0), (0.065, 0.02), (0.03, 0.014)], (x, y, z), n=9)
        lathe("wax", [(0.034, 0), (0.028, 0.02), (0.026, 0.15), (0.01, 0.14)], (x, y, z + 0.01), n=7)


def lamp():
    """A brass bowl on a bracket. The wall is behind it, along +Y."""
    lathe("dead_gold", [(0.04, -0.2), (0.1, -0.15), (0.18, -0.03), (0.2, 0.03), (0.165, 0.02)], (0, 0, 1.45), n=14)
    ring("gold", (0, 0, 1.47), 0.192, 0.012, n=16, sides=4)
    tube("dark_steel", (0, 0.28, 0.95), (0, 0.04, 1.24), 0.028, 0.024, 6)
    tube("dark_steel", (0, 0.28, 1.32), (0, 0.15, 1.36), 0.022, 0.02, 6)
    box("dark_steel", (0, 0.29, 1.15), (0.14, 0.03, 0.5), bevel=0.012)


def bowl():
    """The same bowl on a foot, for the low walls."""
    lathe("dead_gold", [(0.17, 0), (0.15, 0.04), (0.05, 0.09), (0.045, 0.17), (0.1, 0.22), (0.18, 0.33), (0.2, 0.39), (0.165, 0.38)], n=14)
    ring("gold", (0, 0, 0.385), 0.192, 0.012, n=16, sides=4)


# --- the way out ---------------------------------------------------------------------------------

DOOR = Wall((0, 0, 0), (1, 0, 0), (0, -1, 0))
DOOR_HALF, SPRING, RISE, FACE = 1.12, 1.3, 1.3, 0.25


def portal(is_hard):
    trim, boxes = Stones("library_pale", 11), Boxes()
    for step, (grow, front) in enumerate(((0.0, 0.42), (0.17, 0.5), (0.34, 0.58))):
        inner = pointed(DOOR_HALF + grow, SPRING, RISE + grow * 1.15, 7)
        outer = pointed(DOOR_HALF + grow + 0.18, SPRING, RISE + (grow + 0.18) * 1.15, 7)
        arch(trim, DOOR, (0, 0), inner, outer, FACE - 0.05, front, 1.0 + 0.12 * step)
    for k in (-1, 1):
        trim.block((k * 1.42 - 0.3, -0.62, 0), (k * 1.42 + 0.3, -0.2, 0.3), 1.1)
    trim.build()
    pane("black", DOOR, pointed(DOOR_HALF, SPRING, RISE, 7), FACE + 0.01, 0.02)
    # An open book over the door. Behind the hard one it is chained shut.
    if is_hard:
        boxes.on_wall("book_plum", DOOR, (-0.34, 0.34), (2.86, 3.36), (0.5, 0.72), 1.2)
        boxes.on_wall("page", DOOR, (-0.31, 0.31), (2.84, 3.33), (0.53, 0.69), 0.8)
        chain((-0.5, -0.76, 2.9), (0.5, -0.76, 3.32), 0.05, "dead_gold")
        chain((-0.5, -0.76, 3.32), (0.5, -0.76, 2.9), 0.05, "dead_gold")
        ball("glass_violet", (0, -0.78, 3.11), (0.09, 0.05, 0.09), n=9)
        ring("dead_gold", (0, -0.77, 3.11), 0.1, 0.022, (PI / 2, 0, 0), n=12)
    else:
        for k in (-1, 1):
            page = lambda u, v, k=k: (k * 0.46 * u, -0.6 - 0.1 * math.sin(PI * min(1, u * 1.1)), 2.84 + 0.05 * u + 0.5 * v)
            sheet("page", page, 6, 2, 0.05)
            for i in range(4):
                boxes.on_wall("wood_dark", DOOR, tuple(sorted((k * 0.1, k * (0.38 - 0.05 * (i % 2))))), (2.96 + i * 0.09, 2.975 + i * 0.09), (0.7, 0.735))
        boxes.on_wall("book_green", DOOR, (-0.5, 0.5), (2.8, 3.42), (0.5, 0.57), 1.1)
    boxes.build()


def gate():
    """Two leaves of bronze and dark wood."""
    points = pointed(DOOR_HALF - 0.02, SPRING, RISE - 0.02, 7)
    back, front = DOOR.outline(points, 0.3), DOOR.outline(points, 0.36)
    n = len(points)
    mesh("library_wood", [tuple(p) for p in back + front], [tuple(range(n)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)])
    boxes = Boxes()
    boxes.on_wall("dead_gold", DOOR, (-0.035, 0.035), (0.02, 2.5), (0.36, 0.4))
    for h in (0.3, 1.2, 2.0):
        half = 1.08 if h < 1.5 else 0.72
        boxes.on_wall("dark_steel", DOOR, (-half, half), (h, h + 0.12), (0.36, 0.395))
    for k in (-1, 1):
        for low, high in ((0.5, 1.12), (1.4, 1.92)):
            boxes.on_wall("library_wood", DOOR, tuple(sorted((k * 0.16, k * 0.62))), (low, high), (0.36, 0.385), 1.6)
    boxes.build()
    for k in (-1, 1):
        for h in (0.36, 1.26, 2.06):
            for u in ((0.2, 0.55, 0.95) if h < 1.5 else (0.2, 0.55)):
                ball("dead_gold", DOOR.at(k * u, h, 0.4), 0.035, n=6)
        ring("dead_gold", DOOR.at(k * 0.12, 1.12, 0.42), 0.07, 0.014, (PI / 2, 0, 0), n=10)


# --- far away ------------------------------------------------------------------------------------


class FarStones(Stones):
    CHIPPED = 0
    RINGS = ((0.0, 0.0, 1.0),)
    LONG = 100


DEEP = -9.0


def far_case(stones, boxes, wall, begin, end, top):
    """A tower of shelves, too far away to tell the books apart."""
    for u in (begin, end):
        stones.solid(wall.outline([(u - 0.35, DEEP), (u + 0.35, DEEP), (u + 0.35, top + 0.5), (u - 0.35, top + 0.5)], -0.6),
                     wall.outline([(u - 0.35, DEEP), (u + 0.35, DEEP), (u + 0.35, top + 0.5), (u - 0.35, top + 0.5)], 0.75), 1.1)
    stones.solid(wall.outline([(begin - 0.6, top), (end + 0.6, top), (end + 0.6, top + 0.35), (begin - 0.6, top + 0.35)], -0.6),
                 wall.outline([(begin - 0.6, top), (end + 0.6, top), (end + 0.6, top + 0.35), (begin - 0.6, top + 0.35)], 0.9), 1.4)
    boxes.on_wall("library_wood", wall, (begin + 0.35, end - 0.35), (DEEP, top), (-0.5, -0.1), 0.6)
    h = top - 0.95
    while h > DEEP + 5:
        boxes.on_wall("library_wood", wall, (begin + 0.35, end - 0.35), (h - 0.1, h), (-0.1, 0.55), 1.8)
        u = begin + 0.45
        while u < end - 0.7:
            wide = chance.uniform(0.2, 0.55)
            if chance.random() < 0.85:
                boxes.on_wall(chance.choice(LEATHER), wall, (u, u + wide - 0.02), (h, h + chance.uniform(0.5, 0.8)), (-0.1, 0.4), chance.uniform(0.9, 1.9))
            u += wide
        h -= 0.98


def deep():
    """The drowned stacks around the hall. In front of it they stay low, and turn their books to the eye."""
    stones, boxes = FarStones("library_pale", 3), Boxes()
    for wall, first, count, tops in (
        (Wall((0, HALF_Y + 6.5, 0), (1, 0, 0), (0, -1, 0)), -17, 7, (6.4, 7.4, 5.8)),
        (Wall((-HALF_X - 6.5, 0, 0), (0, 1, 0), (1, 0, 0)), -15, 6, (7.0, 6.0, 7.6)),
        (Wall((0, -HALF_Y - 6.5, 0), (1, 0, 0), (0, -1, 0)), -16, 7, (-0.9, -0.4, -1.3)),
        (Wall((HALF_X + 6.5, 0, 0), (0, 1, 0), (1, 0, 0)), -13, 5, (-0.6, -1.2, -0.4)),
    ):
        for i in range(count):
            begin = first + i * 5.0
            far_case(stones, boxes, wall, begin, begin + 3.7, tops[i % 3])
            if tops[0] > 0 and i % 2 == 0:
                lathe("glass_jade", [(0.0005, -0.3), (0.2, 0), (0.0005, 0.34)], wall.at(begin + 4.35, tops[i % 3] - 2.6, 0.8), n=6)
    boxes.build()
    stones.build()


def lay_out_sage_hall():
    """The largest hall: a tall window in the middle of the west wall, and nothing leans far into the room."""
    global WINDOWS, CASES, PILLARS, BAYS, LADDERS, CANDLES, PILES
    raise_walls(13.0, 9.0)
    chance.seed(23)
    WINDOWS = ((WEST, 0.0, 0.75, 1.15, 4.3), (WEST, -6.3, 0.75, 0.95, 4.0), (WEST, 6.3, 0.75, 0.95, 4.0), (NORTH, 9.15, 0.95, 1.05, 4.0))
    CASES = ((NORTH, -12.4, -9.45), (NORTH, -8.55, -5.35), (NORTH, -4.45, -2.35), (WEST, -4.4, -2.2), (WEST, 2.2, 4.4))
    PILLARS = ((NORTH, -9.0), (NORTH, -4.9), (NORTH, -1.9), (NORTH, 1.9), (NORTH, 7.05), (NORTH, 11.25),
               (WEST, -7.75), (WEST, -4.85), (WEST, -1.75), (WEST, 1.75), (WEST, 4.85), (WEST, 7.75))
    BAYS = ((NORTH, (-12.8, -9.0, -4.9, -1.9, 1.9)), (NORTH, (7.05, 11.25)), (WEST, (-7.75, -4.85, -1.75, 1.75, 4.85, 7.75)))
    LADDERS = ()
    CANDLES = ((NORTH, 3.0, 0.0, 0.3), (NORTH, 9.15, 0.0, 0.58), (NORTH, 12.3, 0.0, 0.3),
               (WEST, -8.45, 0.0, 0.3), (WEST, 0.0, 0.0, 0.58), (WEST, 8.45, 0.0, 0.3),
               (SOUTH_INSIDE, -7.6, LOW, -0.25), (SOUTH_INSIDE, 1.2, LOW, -0.25), (SOUTH_INSIDE, 8.9, LOW, -0.25),
               (EAST_INSIDE, -5.8, LOW, -0.25), (EAST_INSIDE, 0.6, LOW, -0.25), (EAST_INSIDE, 6.3, LOW, -0.25))
    PILES = ((SOUTH_INSIDE, -10.6, 3), (SOUTH_INSIDE, -3.2, 2), (SOUTH_INSIDE, 4.6, 3), (SOUTH_INSIDE, 11.9, 2), (EAST_INSIDE, -2.6, 2), (EAST_INSIDE, 3.4, 3))


HALL = (
    ("floor", floor, True), ("walls", walls, True), ("glass", glass, False), ("deep", deep, True),
    ("fallen_case", fallen_case, False), ("desk", desk, True), ("candelabrum", candelabrum, False), ("lamp", lamp, False), ("bowl", bowl, False),
    ("portal", lambda: portal(False), True), ("hard_portal", lambda: portal(True), True), ("gate", gate, False),
)
SAGE_HALL = (("sage_floor", floor, True), ("sage_walls", walls, True), ("sage_glass", glass, False))


def build_all(pieces):
    for name, build, has_stone in pieces:
        start(has_stone=has_stone)
        build()
        finish("dungeon/library_" + name)


# "-- added" builds only what came after the first hall, and leaves its models as they are.
if __name__ == "__main__":
    if "added" not in sys.argv:
        build_all(HALL)
    chance.seed(29)
    build_all((("standing_case", standing_case, False),))
    lay_out_sage_hall()
    build_all(SAGE_HALL)
