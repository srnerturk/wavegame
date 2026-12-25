"""Pictures for the cards: every item, the heart, the points and the chapters. Drawn here, never in the game."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403
from studio import blurred, light_up  # noqa: E402
from items import swords  # noqa: E402

import numpy  # noqa: E402

# Names after "--" draw only those cards.
ONLY = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ICONS = os.path.join(ROOT, "content", "icons")
SIZE = 256
VIEW = Vector((0.9, -3.0, 1.25)).normalized()
FROM_ABOVE = Vector((0.7, -2.0, 2.3)).normalized()
GLOW = 1.15
COLD, WARM, VIOLET = (0.25, 0.6, 1.0), (1.0, 0.62, 0.2), (0.5, 0.25, 1.0)


def star(points, outer, inner, turn=PI / 2):
    return [((inner if i % 2 else outer) * math.cos(turn + i * PI / points), (inner if i % 2 else outer) * math.sin(turn + i * PI / points)) for i in range(points * 2)]


def crystal(colour, at, radius, tall, turn=(0, 0, 0), n=6):
    lathe(colour, [(0.0005, -tall * 0.3), (radius * 0.8, -tall * 0.12), (radius, tall * 0.28), (radius * 0.55, tall * 0.55), (0.0005, tall * 0.7)], at, turn, n=n, sharp=5)


def flame(at, size, colour="light"):
    lathe(colour, [(0.0005, 0), (0.07, 0.07), (0.075, 0.13), (0.035, 0.25), (0.0005, 0.36)], at, (0, 0, 0), (size,) * 3, n=8)


def bolt(at, size, turn=(0, 0, 0)):
    outline = [(0.02, 0.5), (-0.2, -0.02), (-0.03, -0.02), (-0.1, -0.5), (0.2, 0.1), (0.03, 0.1), (0.16, 0.5)]
    plate("light", [(x * size, z * size) for x, z in outline], 0.07 * size, at, turn)


def skull(at, size):
    x, y, z = at
    ball("bone", at, (0.27 * size, 0.27 * size, 0.25 * size), n=14)
    box("bone", (x, y - 0.13 * size, z - 0.22 * size), (0.27 * size, 0.2 * size, 0.17 * size), bevel=0.035 * size)
    for k in (-1, 1):
        ball("black", (x + k * 0.105 * size, y - 0.215 * size, z - 0.03 * size), (0.075 * size, 0.06 * size, 0.075 * size), n=10)
    lathe("black", [(0.035 * size, 0), (0.0005, 0.08 * size)], (x, y - 0.25 * size, z - 0.15 * size), n=4)
    for i in range(5):
        box("black", (x + (i - 2) * 0.05 * size, y - 0.232 * size, z - 0.25 * size), (0.012 * size, 0.012, 0.09 * size), bevel=0)



def slanted(make):
    """A weapon lying across the card, where a long one has the most room."""
    make()
    for part in parts():
        part.data.transform(Matrix.Rotation(PI / 4, 4, "Y") @ part.matrix_world)
        part.matrix_world = Matrix()


# --- one function for every card, named after the item's id --------------------------------------


def mirror_shard():
    """A cracked hand mirror."""
    ring("gold", (0, 0, 0.2), 0.42, 0.06, (PI / 2, 0, 0), (1, 1.15, 1), n=24, sides=6)
    lathe("black", [(0.4, -0.02), (0.4, 0.02)], (0, 0.02, 0.2), (PI / 2, 0, 0), (1, 1.15, 1), n=24)
    middle = (0.06, 0.05)
    edges = [(0.4 * math.cos(a), 0.46 * math.sin(a)) for a in (0.2, 1.1, 1.9, 2.9, 3.9, 4.7, 5.5)]
    for i, (a, b) in enumerate(zip(edges, edges[1:] + edges[:1])):
        if i == 5:
            continue
        shard = [middle, a, b]
        c = [sum(p[k] for p in shard) / 3 for k in (0, 1)]
        plate("silver" if i % 2 else "ice_pale", [(c[0] + (x - c[0]) * 0.9, c[1] + (z - c[1]) * 0.9) for x, z in shard], 0.03, (0, -0.03, 0.2), (0.05 * (i % 3 - 1), 0, 0), 0)
    plate("silver", [(0, 0), (0.2, 0.06), (0.06, 0.27)], 0.03, (0.42, -0.16, -0.5), (0, 0.3, -0.3), 0)
    tube("gold", (0, 0, -0.3), (0, 0, -0.38), 0.075, 0.05, 10)
    tube("dark_leather", (0, 0, -0.38), (0, 0, -0.78), 0.05, 0.06, 10)
    ball("gold", (0, 0, -0.84), 0.075, n=10)


def forked_light():
    """A three-armed candlestick whose flames are pure light."""
    lathe("gold", [(0.3, -0.6), (0.27, -0.53), (0.1, -0.47), (0.05, -0.38), (0.05, 0.1)], n=16)
    ball("gold", (0, 0, -0.18), (0.09, 0.09, 0.06), n=10)
    ball("gold", (0, 0, 0.0), (0.085, 0.085, 0.06), n=10)
    for k in (-1, 0, 1):
        x, top = k * 0.42, 0.22 if k else 0.36
        if k:
            spots = [(0, -0.08), (k * 0.2, -0.13), (k * 0.36, -0.04), (x, top - 0.1)]
            for a, b in zip(spots, spots[1:]):
                tube("gold", (a[0], 0, a[1]), (b[0], 0, b[1]), 0.036, 0.036, 8)
        else:
            tube("gold", (0, 0, 0.05), (0, 0, top - 0.1), 0.04, 0.036, 8)
        lathe("gold", [(0.03, -0.08), (0.12, 0.0), (0.13, 0.03)], (x, 0, top - 0.06), n=12)
        lathe("wax", [(0.06, 0), (0.055, 0.17), (0.02, 0.16)], (x, 0, top - 0.04), n=10)
        flame((x, 0, top + 0.12), 1.05 if k else 1.4)


def ice_core():
    """A heart of ice in an iron claw."""
    crystal("ice", (0, 0, 0.12), 0.26, 1.05)
    for i in range(5):
        a = i * 2 * PI / 5 + 0.3
        crystal("ice_pale" if i % 2 else "ice", (0.2 * math.cos(a), 0.2 * math.sin(a), 0.0), 0.11, 0.6, (-0.45 * math.sin(a), 0.45 * math.cos(a), 0))
    lathe("dark_steel", [(0.3, -0.6), (0.26, -0.52), (0.1, -0.46), (0.2, -0.32), (0.24, -0.26)], n=12)
    for i in range(4):
        a = i * PI / 2 + PI / 4
        c, s = math.cos(a), math.sin(a)
        tube("dark_steel", (0.2 * c, 0.2 * s, -0.32), (0.37 * c, 0.37 * s, -0.08), 0.04, 0.035, 7)
        tube("dark_steel", (0.37 * c, 0.37 * s, -0.08), (0.27 * c, 0.27 * s, 0.14), 0.035, 0.004, 7)


def ember_seed():
    """An acorn that burns inside."""
    ball("ember", (0, 0, -0.12), (0.33, 0.33, 0.42), n=16)
    for i in range(7):
        a = 2 * PI * i / 7

        def husk(u, v, a=a):
            b = a + (u - 0.5) * 0.72 * math.sin(PI * min(1, v * 0.9 + 0.12)) ** 0.5
            tall = -PI / 2 + v * PI * 0.62
            return 0.37 * math.cos(tall) * math.cos(b), 0.37 * math.cos(tall) * math.sin(b), -0.12 + 0.47 * math.sin(tall)

        sheet("wood_dark", husk, 4, 8, 0.03)
    lathe("wood", [(0.40, 0.08), (0.43, 0.14), (0.38, 0.28), (0.2, 0.39), (0.06, 0.42)], n=16)
    for row, r in ((0.17, 0.41), (0.27, 0.36), (0.35, 0.25)):
        for i in range(12):
            a = 2 * PI * (i + row * 5) / 12
            ball("wood", (r * math.cos(a), r * math.sin(a), row), 0.055, n=6)
    tube("wood_dark", (0, 0, 0.4), (0.09, 0, 0.62), 0.045, 0.035, 8)
    lathe("ember", [(0.05, -0.61), (0.0005, -0.7)], n=6)


def long_horizon():
    """A brass spyglass."""
    turn = (0, 1.05, 0)
    way = Vector((math.sin(1.05), 0, math.cos(1.05)))
    lathe("dark_leather", [(0.2, 0), (0.2, 0.55)], -way * 0.05, turn, n=18)
    for d, r in ((-0.05, 0.215), (0.5, 0.225)):
        lathe("gold", [(r, -0.05), (r + 0.02, 0), (r, 0.05)], way * d, turn, n=18)
    lathe("gold", [(0.15, 0), (0.15, 0.4)], -way * 0.45, turn, n=18)
    lathe("gold", [(0.105, 0), (0.105, 0.36)], -way * 0.78, turn, n=16)
    for d, r in ((-0.45, 0.16), (-0.78, 0.125)):
        lathe("silver", [(r, -0.035), (r + 0.015, 0), (r, 0.035)], way * d, turn, n=16)
    lathe("light", [(0.185, 0), (0.0005, 0.05)], way * 0.55, turn, n=18)
    plate("light", star(4, 0.2, 0.045), 0.03, way * 0.7 + Vector((0.02, -0.16, 0.17)))


def ward_seal():
    """A knight's shield with a sun on it."""

    def shape(grow):
        def point(u, v):
            z = 0.55 - 1.2 * v
            half = 0.5 if v < 0.45 else 0.5 * math.sqrt(max(0.0, 1 - ((v - 0.45) / 0.55) ** 2)) ** 0.9
            x = (u - 0.5) * 2 * max(0.002, half + (grow if grow else 0))
            return x, 0.22 * x * x - (0.0 if grow else 0.035), z + (grow if v == 0 else -grow * 1.4 if v == 1 else 0)

        return point

    sheet("silver", shape(0.07), 12, 16, 0.05)
    sheet("navy", shape(0), 12, 16, 0.05)
    plate("gold", star(12, 0.34, 0.2), 0.05, (0, -0.08, 0.08))
    ball("sunlight", (0, -0.1, 0.08), (0.14, 0.06, 0.14), n=14)
    for x, z in ((-0.44, 0.5), (0.44, 0.5), (0, -0.58)):
        ball("gold", (x, -0.03 + 0.2 * x * x, z), 0.05, n=8)


def crescent():
    """A sickle of light on its way, with streaks behind it."""

    def sickle(u, v):
        a = (u - 0.5) * 2.5
        thick = 0.3 * max(0.02, math.cos(a * 1.25)) ** 0.8
        r = 0.72 - v * thick
        return r * math.cos(a) - 0.28, 0.0, r * math.sin(a)

    def edge(u, v):
        a = (u - 0.5) * 2.46
        r = 0.75 - v * 0.05
        return r * math.cos(a) - 0.28, -0.04, r * math.sin(a)

    sheet("light", sickle, 28, 4, 0.08)
    sheet("ice_pale", edge, 28, 2, 0.05)
    for z, long in ((0.3, 0.34), (0.1, 0.52), (-0.12, 0.44), (-0.32, 0.26)):
        tube("light", (0.02, 0, z), (0.02 - long, 0, z), 0.035, 0.002, 7)


def wind_boots():
    """A boot with wings."""
    lathe("leather", [(0.2, -0.32), (0.18, -0.1), (0.21, 0.25)], (0.14, 0, 0), n=14)
    ball("leather", (0.13, 0, -0.36), (0.22, 0.19, 0.17), n=12)
    ball("leather", (-0.17, 0, -0.42), (0.28, 0.16, 0.13), n=12)
    box("dark_leather", (-0.04, 0, -0.55), (0.78, 0.32, 0.07), bevel=0.03)
    box("dark_leather", (0.24, 0, -0.62), (0.2, 0.3, 0.1), bevel=0.02)
    lathe("fur_pale", [(0.21, 0.2), (0.27, 0.25), (0.26, 0.36), (0.18, 0.38), (0.15, 0.3)], (0.14, 0, 0), n=14)
    for z in (-0.02, -0.22):
        ring("gold", (0.14, 0, z), 0.195, 0.025, n=16, sides=5)
    for i, (long, lift) in enumerate(((0.75, 0.95), (0.68, 0.62), (0.56, 0.28), (0.42, -0.05))):
        c, s = math.cos(lift), math.sin(lift)
        outline = [(0, -0.05), (long * 0.5, -0.09), (long * 0.9, -0.04), (long, 0.02), (long * 0.55, 0.07), (0, 0.05)]
        plate("ice_pale" if i % 2 else "silver", [(0.28 + x * c - z * s, 0.02 - i * 0.055 + x * s + z * c) for x, z in outline], 0.035, (0, -0.2 - 0.012 * i, 0))
    ball("light", (0.24, -0.23, -0.05), 0.06, n=10)


def light_trail():
    """A lantern that leaves its light behind."""
    for k in (0, 1):
        z = -0.42 + 0.74 * k
        lathe("dark_steel", [(0.3, z - 0.04), (0.32, z), (0.29, z + 0.05)], n=6)
    for i in range(6):
        a = i * PI / 3
        tube("dark_steel", (0.28 * math.cos(a), 0.28 * math.sin(a), -0.4), (0.27 * math.cos(a), 0.27 * math.sin(a), 0.32), 0.022, 0.022, 6)
    lathe("dark_steel", [(0.34, 0.36), (0.18, 0.5), (0.06, 0.58), (0.05, 0.62)], n=6, sharp=20)
    ring("gold", (0, 0, 0.72), 0.1, 0.022, (PI / 2, 0, 0), n=14, sides=5)
    crystal("light", (0, 0, -0.12), 0.15, 0.6)
    # The light it has left on its way: a thin ribbon that breaks up into sparks.
    spots = []
    for i in range(25):
        a = 0.2 - 4.4 * i / 24
        r = 0.4 + 0.24 * i / 24
        spots.append((r * math.cos(a), r * math.sin(a), -0.05 - 0.5 * i / 24))
    for i, (a, b) in enumerate(zip(spots, spots[1:])):
        tube("light", a, b, 0.034 * (1 - i / 26), 0.034 * (1 - (i + 1) / 26), 6)
    for x, z, size in ((0.62, -0.3, 0.11), (-0.6, -0.1, 0.08), (0.52, 0.12, 0.07), (-0.62, -0.62, 0.09)):
        plate("light", star(4, size, size * 0.28), 0.02, (x, -0.3, z))


def chain_spark():
    """Three links with lightning running through them."""
    way = Vector((0.75, 0, 0.62)).normalized()
    for i in (-1, 0, 1):
        spin = (way.to_track_quat("X", "Z") @ Quaternion((1, 0, 0), PI / 2 if i else 0.25)).to_euler()
        ring("steel" if i else "dark_steel", way * 0.42 * i, 0.2, 0.06, spin, (1.45, 1, 1), n=18, sides=6)
    bolt((-0.27, -0.3, 0.3), 0.75, (0, -0.35, 0))
    bolt((0.32, -0.3, -0.32), 0.6, (0, -0.3, 0))


def echo():
    """A bell and the rings of its sound."""
    lathe("gold", [(0.4, -0.42), (0.38, -0.36), (0.27, -0.16), (0.23, 0.12), (0.16, 0.26), (0.04, 0.3)], n=20)
    lathe("black", [(0.34, -0.425), (0.0005, -0.4)], n=20)
    ring("gold", (0, 0, -0.38), 0.385, 0.035, n=20, sides=5)
    ring("dark_steel", (0, 0, 0.02), 0.25, 0.014, n=20, sides=4)
    ring("gold", (0, 0, 0.38), 0.08, 0.03, (PI / 2, 0, 0), n=12, sides=5)
    ball("dark_steel", (0, 0, -0.46), 0.09, n=10)
    for i, r in enumerate((0.55, 0.7)):
        for k in (-1, 1):
            spots = [(k * r * math.cos(a), -0.05, -0.1 + r * math.sin(a)) for a in (-0.55 + 1.1 * j / 7 for j in range(8))]
            for a, b in zip(spots, spots[1:]):
                tube("light", a, b, 0.026 - 0.006 * i, 0.026 - 0.006 * i, 6)


def black_hole():
    """A star globe with nothing in the middle."""
    ball("black", (0, 0, 0.06), 0.27, n=20)
    ring("void", (0, 0, 0.06), 0.34, 0.035, (0.35, 0.25, 0), n=28, sides=6)
    ring("void", (0, 0, 0.06), 0.43, 0.016, (0.35, 0.25, 0), n=28, sides=5)
    ring("gold", (0, 0, 0.06), 0.54, 0.028, (PI / 2, 0, 0.5), n=28, sides=6)
    ring("gold", (0, 0, 0.06), 0.5, 0.022, (PI / 2, 0, -0.75), n=28, sides=6)
    lathe("gold", [(0.27, -0.72), (0.24, -0.66), (0.08, -0.6), (0.05, -0.48)], n=16)
    for i in range(5):
        a = i * 1.3 + 0.4
        ball("glass_pale", (0.44 * math.cos(a), 0.4 * math.sin(a), 0.06 + 0.12 * math.sin(a * 2)), 0.025, n=6)


def brittle_ice():
    """Ice that a pick has just split."""
    for x, z, w, h, turn in ((-0.3, -0.22, 0.44, 0.62, -0.13), (0.2, -0.3, 0.42, 0.5, 0.16), (-0.02, -0.52, 0.5, 0.24, 0.03)):
        box("ice", (x, 0, z), (w, 0.44, h), (0, turn, 0.1), 0.05)
    for x, z, s, turn in ((-0.62, -0.5, 0.17, 0.5), (0.55, -0.55, 0.15, 0.9), (0.5, 0.02, 0.1, 0.4), (-0.44, 0.26, 0.09, 0.7)):
        box("ice_pale", (x, -0.18, z), (s, s, s), (turn, turn, 0.4), 0.02)
    for a, b in (((-0.42, 0.05), (-0.3, -0.12)), ((-0.3, -0.12), (-0.37, -0.32)), ((0.3, -0.12), (0.18, -0.28)), ((0.18, -0.28), (0.26, -0.45))):
        tube("ice_pale", (a[0], -0.235, a[1]), (b[0], -0.235, b[1]), 0.012, 0.012, 4)
    tube("wood", (0.02, -0.02, 0.4), (0.62, -0.02, 0.68), 0.04, 0.045, 8)
    lathe("steel", [(0.06, 0), (0.055, 0.12), (0.0005, 0.5)], (0.03, -0.02, 0.46), (PI, 0.12, 0), n=6, sharp=20)
    lathe("dark_steel", [(0.075, 0), (0.075, 0.14), (0.05, 0.22)], (0.03, -0.02, 0.38), n=8)


def greedy_light():
    """A cup that is too full."""
    lathe("gold", [(0.27, -0.66), (0.24, -0.6), (0.07, -0.52), (0.05, -0.36), (0.08, -0.3), (0.05, -0.24), (0.2, -0.12), (0.34, 0.08), (0.37, 0.24)], n=20)
    ring("gold", (0, 0, 0.24), 0.37, 0.03, n=20, sides=6)
    lathe("sunlight", [(0.34, 0.2), (0.28, 0.27), (0.0005, 0.32)], n=20)
    for i in range(6):
        a = i * PI / 3
        ball("ruby" if i % 2 else "navy", (0.29 * math.cos(a), 0.29 * math.sin(a), 0.03), 0.05, n=8)
    for x, y, z, tx, ty in ((-0.14, -0.12, 0.38, 0.5, 0.3), (0.12, -0.1, 0.42, 0.9, -0.4), (0.0, 0.08, 0.5, 0.3, 0.6), (0.3, -0.12, 0.36, 1.1, 0.5), (-0.42, -0.25, -0.62, 0.1, 0.0), (0.42, -0.2, -0.62, 0.15, 0.1), (0.46, -0.1, 0.04, 1.2, 0.6)):
        coin((x, y, z), (tx, ty, 0))


def coin(at, turn, radius=0.13):
    lathe("gold", [(radius, -0.018), (radius, 0.018)], at, turn, n=14)
    place = Vector(at)
    up = Matrix.Rotation(turn[1], 3, "Y") @ Matrix.Rotation(turn[0], 3, "X") @ Vector((0, 0, 1))
    ring("gold", place + up * 0.018, radius * 0.86, 0.012, turn, n=14, sides=4)


def last_breath():
    """The last bit of a candle, on a skull."""
    skull((0, 0, -0.22), 1.45)
    lathe("wax", [(0.2, 0.08), (0.17, 0.13), (0.1, 0.15), (0.095, 0.32), (0.04, 0.3)], n=12)
    for a, long in ((-1.9, 0.2), (-0.9, 0.28), (-2.8, 0.15), (0.3, 0.2)):
        x, y = 0.2 * math.cos(a), 0.2 * math.sin(a)
        tube("wax", (x * 0.6, y * 0.6, 0.13), (x * 1.35, y * 1.35, 0.1 - long * 0.5), 0.045, 0.03, 7)
    tube("black", (0, 0, 0.3), (0.01, 0, 0.38), 0.012, 0.01, 5)
    flame((0.01, 0, 0.34), 1.15, "sunlight")


def trap_master():
    """A trap with iron teeth, wide open."""
    lathe("dark_steel", [(0.17, -0.3), (0.17, -0.26), (0.13, -0.24)], n=14)
    for k in (-1, 1):
        box("dark_steel", (k * 0.5, 0, -0.32), (0.5, 0.13, 0.05), bevel=0.015)
        ball("rust", (k * 0.68, 0, -0.27), 0.07, n=8)
        spots = []
        for i in range(13):
            a = PI * i / 12
            x, h = 0.6 * math.cos(a), 0.6 * math.sin(a)
            spots.append(Vector((x, k * h * math.cos(0.75), -0.28 + h * math.sin(0.75))))
        for a, b in zip(spots, spots[1:]):
            tube("steel", a, b, 0.04, 0.04, 6)
        for spot in spots[1:-1]:
            inward = Vector((-spot.x * 0.5, -k * 0.35, 0.75)).normalized()
            lathe("silver", [(0.045, 0), (0.0005, 0.2)], spot, inward.to_track_quat("Z", "Y").to_euler(), n=5, sharp=20)
    for i in range(3):
        ring("dark_steel", (0.82 + 0.13 * i, -0.02, -0.33), 0.06, 0.02, (PI / 2 * (i % 2), 0, 0), (1.4, 1, 1), n=10, sides=4)


def sharp_light():
    """A blade of light on a whetstone."""
    slab = [(-0.62, -0.2), (0.62, -0.2), (0.56, 0.06), (-0.56, 0.06)]
    plate("stone_pale", [(x, z - 0.34) for x, z in slab], 0.44, bevel=0.04)
    for k in (-1, 1):
        box("gold", (k * 0.5, 0, -0.41), (0.09, 0.5, 0.3), bevel=0.02)
    plate("sunlight", [(-0.5, -0.17), (0.42, 0.42), (0.66, 0.68), (0.34, 0.56), (-0.58, -0.05)], 0.05, (0, -0.02, 0))
    plate("steel", [(-0.56, -0.24), (-0.44, -0.12), (-0.52, 0.02), (-0.66, -0.1)], 0.13, (0, -0.02, 0), bevel=0.02)
    for x, z, size in ((0.05, 0.42, 0.1), (-0.2, 0.3, 0.07), (0.3, 0.12, 0.08)):
        plate("sunlight", [(a * size + x, b * size + z) for a, b in star(4, 1.0, 0.25)], 0.02, (0, -0.2, 0))


def rising_light():
    """Three candles, each taller and brighter than the one before."""
    lathe("gold", [(0.0005, -0.66), (0.6, -0.66), (0.62, -0.6), (0.5, -0.54), (0.0005, -0.54)], scale=(1.15, 0.6, 1), n=24)
    for i, (x, tall) in enumerate(((-0.42, 0.24), (0.0, 0.56), (0.42, 0.9))):
        lathe("gold", [(0.17, -0.54), (0.19, -0.49), (0.12, -0.45)], (x, 0, 0), n=14)
        lathe("bone", [(0.105, -0.5), (0.1, -0.5 + tall), (0.05, -0.51 + tall)], (x, 0, 0), n=12)
        tube("bone", (x - 0.08, -0.06, -0.52 + tall), (x - 0.09, -0.07, -0.62 + tall * 0.8), 0.03, 0.02, 6)
        flame((x, 0, -0.51 + tall), 0.7 + 0.32 * i, "sunlight")


def blind_spot():
    """An eye that is covered, and the light that comes from where it does not look."""
    eye = [(0.68 * math.cos(a), 0.36 * math.sin(a) * abs(math.sin(a)) ** 0.25) for a in (2 * PI * i / 28 for i in range(28))]
    plate("gold", eye, 0.1, bevel=0.02)
    plate("black", [(x * 0.86, z * 0.8) for x, z in eye], 0.13)
    ball("glass_lilac", (0, -0.03, 0), (0.23, 0.12, 0.23), n=16)
    ball("black", (0, -0.13, 0), (0.09, 0.05, 0.14), n=12)
    # A forged band over the eye, and a thin blade of light behind its back.
    band = lambda along, up: (along * 0.77 + up * 0.64, -along * 0.64 + up * 0.77)
    plate("dark_steel", [band(x, z) for x, z in ((-0.8, -0.1), (-0.72, 0.1), (0.72, 0.1), (0.8, -0.1))], 0.07, (0, -0.24, 0), bevel=0.02)
    for z in (-0.1, 0.1):
        tube("gold", (*band(-0.76, z)[:1], -0.28, band(-0.76, z)[1]), (*band(0.76, z)[:1], -0.28, band(0.76, z)[1]), 0.022, 0.022, 6)
    for along in (-0.62, -0.31, 0.0, 0.31, 0.62):
        x, z = band(along, 0)
        ball("gold", (x, -0.29, z), 0.045, n=8)
    plate("light", [(-0.6, -0.76), (0.0, 0.1), (0.6, 0.76), (0.06, -0.06)], 0.04, (0, 0.12, 0))


def glare():
    """A small sun that bursts out of its golden ring."""
    ball("sunlight", (0, 0, 0), 0.24, n=18)
    ring("gold", (0, 0, 0), 0.38, 0.04, (PI / 2, 0, 0), n=32, sides=6)
    for i in range(12):
        a, long = 2 * PI * i / 12, 0.76 if i % 2 == 0 else 0.6
        side = Vector((-math.sin(a), math.cos(a))) * (0.075 if i % 2 == 0 else 0.05)
        way = Vector((math.cos(a), math.sin(a)))
        points = [way * 0.42 + side, way * long, way * 0.42 - side]
        plate("sunlight" if i % 2 == 0 else "gold", [tuple(p) for p in points], 0.05)


def heart():
    """A ruby in a golden setting."""

    def side_of(k):
        def shape(u, v):
            t, r = 2 * PI * u, math.sin(PI * v / 2)
            x = 16 * math.sin(t) ** 3
            z = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
            return x * r * 0.034, k * 0.24 * math.cos(PI * v / 2), z * r * 0.034 + 0.05

        return shape

    for k in (-1, 1):
        sheet("ruby", side_of(k), 28, 6, 0.004)
    edge = [(16 * math.sin(t) ** 3 * 0.036, 0, (13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)) * 0.036 + 0.05) for t in (2 * PI * i / 32 for i in range(33))]
    for a, b in zip(edge, edge[1:]):
        tube("gold", a, b, 0.036, 0.036, 6)
    ball("ice_pale", (-0.26, -0.19, 0.29), (0.09, 0.03, 0.055), (0, 0.6, 0), 8)
    ring("gold", (0, 0, 0.36), 0.08, 0.025, (PI / 2, 0, 0), n=12, sides=5)


def points():
    """A purse with coins of light."""
    lathe("leather", [(0.2, -0.55), (0.42, -0.42), (0.45, -0.15), (0.3, 0.12), (0.14, 0.24), (0.24, 0.38), (0.2, 0.37)], n=16)
    ring("gold", (0, 0, 0.23), 0.155, 0.032, n=16, sides=5)
    plate("gold", star(8, 0.2, 0.12), 0.04, (0, -0.43, -0.2), (0.12, 0, 0))
    ball("sunlight", (0, -0.45, -0.2), (0.08, 0.04, 0.08), n=10)
    for x, y, z, tx, ty in ((-0.42, -0.35, -0.5, 0.1, 0.1), (0.4, -0.34, -0.5, 0.2, -0.1), (0.46, -0.3, -0.45, 0.1, 0.1), (0.62, -0.15, -0.42, 1.1, 0.4), (-0.6, -0.2, -0.45, 1.0, -0.4)):
        coin((x, y, z), (tx, ty, 0), 0.14)


def ice_wave():
    """Crystals that burst outwards."""
    for i in range(9):
        a = 2 * PI * i / 9
        near = i % 2
        r, tall = (0.36, 0.62) if near else (0.52, 0.82)
        c, s = math.cos(a), math.sin(a)
        crystal("ice_pale" if near else "ice", (r * c, r * s, -0.1), 0.12, tall, (-0.6 * s, 0.6 * c, 0))
    crystal("ice_pale", (0, 0, 0.1), 0.2, 1.05)
    ring("ice", (0, 0, -0.32), 0.62, 0.035, (0, 0, 0), n=30, sides=6)


def flame_wave():
    """Tongues of light fire in a fan."""
    def tongue(colour, k, size, y, lean):
        def skin(u, v):
            a, r = u * 2 * PI, 0.17 * math.sin(PI * min(1, v ** 0.62)) * (1 - v * 0.35) + 0.004
            sway = 0.1 * math.sin(v * 4.2 + k) * v
            x, z = r * math.cos(a) + sway, v
            return size * (x * math.cos(lean) + z * math.sin(lean)) + k * 0.2, y + size * r * math.sin(a) * 0.6, size * (z * math.cos(lean) - x * math.sin(lean)) - 0.6

        sheet(colour, skin, 14, 14, 0.004)

    for k, size in ((-2, 0.8), (2, 0.75), (-1, 1.1), (1, 1.05), (0, 1.4)):
        tongue("candle", k, size, 0.05 * abs(k), k * 0.28)
        tongue("sunlight", k, size * 0.55, -0.16 + 0.05 * abs(k), k * 0.28)


# --- drawing -------------------------------------------------------------------------------------


def spear():
    slanted(swords.spear)


def hammer():
    slanted(swords.hammer)


def daggers():
    """The pair, crossed."""
    for k in (-1, 1):
        before = len(parts())
        swords.dagger()
        lie = Matrix.Translation((-0.17 * k, 0.035 * k, 0)) @ Matrix.Rotation(k * 0.72, 4, "Y")
        for part in parts()[before:]:
            part.data.transform(lie)


def whip():
    """The lash lies in coils around its own grip."""
    swords.whip_grip()
    lean = Matrix.Rotation(0.65, 4, "Y")
    for part in parts():
        part.data.transform(Matrix.Translation((-0.1, -0.12, -0.06)) @ lean @ Matrix.Scale(1.35, 4))
    leaves = Vector((-0.1, -0.12, -0.06)) + lean @ Vector((0, 0, 0.21))

    def coil(share):
        a = 0.95 - 2 * PI * 2.2 * share
        r = 0.36 + 0.2 * share
        lies = Vector((r * math.cos(a), -0.1 + 0.2 * share, r * 0.92 * math.sin(a)))
        lies = leaves.lerp(lies, ease(share / 0.07))
        return lies + Vector((0.34, 0, 0.16)) * ease((share - 0.9) / 0.1)

    swords.lash(coil, 40, 0.056)


# The chapters


def pointed_arch(half, straight, tall, grow=0.0):
    """(x, z) points of a gothic opening that stands on z = 0."""
    half, tall = half + grow, tall + grow
    curve = [(half * math.cos(a * PI / 12) ** 0.8, straight + (tall - straight) * math.sin(a * PI / 12)) for a in range(6)]
    return [(half, 0)] + curve + [(0, tall)] + [(-x, z) for x, z in reversed(curve)] + [(-half, 0)]


def spire(at, half, tall, colour="dark_steel"):
    lathe(colour, [(half * 1.45, 0), (0.0005, tall)], at, (0, 0, PI / 4), n=4, sharp=10)


def fading_cathedral():
    """A cathedral front whose rose window still burns, above the last candles."""
    box("stone", (0, 0, -0.18), (0.72, 0.4, 0.98), bevel=0.01)
    plate("stone_pale", [(-0.4, 0), (0.4, 0), (0, 0.42)], 0.42, (0, 0, 0.29))
    plate("stone", [(-0.29, 0), (0.29, 0), (0, 0.3)], 0.03, (0, -0.215, 0.325), bevel=0)
    for k in (-1, 1):
        box("stone_pale", (0.47 * k, 0, -0.09), (0.25, 0.46, 1.16), bevel=0.012)
        for z in (-0.28, 0.16, 0.5):
            box("stone_pale", (0.47 * k, 0, z), (0.3, 0.5, 0.05), bevel=0.012)
        spire((0.47 * k, 0, 0.52), 0.125, 0.5)
        for x in (-0.11, 0.11):
            spire((0.47 * k + x, -0.2, 0.52), 0.032, 0.2, "stone_pale")
        plate("black", pointed_arch(0.055, 0.17, 0.27, 0.018), 0.02, (0.47 * k, -0.232, -0.2), bevel=0)
        plate("candle", pointed_arch(0.05, 0.17, 0.26), 0.02, (0.47 * k, -0.24, -0.195), bevel=0)
    # The rose.
    middle = Vector((0, -0.21, 0.16))
    upright = (PI / 2, 0, 0)
    lathe("sunlight", [(0.255, -0.012), (0.255, 0.012)], middle, upright, n=28)
    ring("stone_pale", middle, 0.275, 0.04, upright, n=28, sides=6)
    ring("basalt", middle + Vector((0, -0.02, 0)), 0.085, 0.016, upright, n=16, sides=5)
    for i in range(8):
        a = i * PI / 4
        out = Vector((math.cos(a), 0, math.sin(a)))
        tube("basalt", middle + out * 0.085 + Vector((0, -0.02, 0)), middle + out * 0.26 + Vector((0, -0.02, 0)), 0.013, 0.013, 5)
        b = a + PI / 8
        ring("basalt", middle + Vector((math.cos(b) * 0.19, -0.02, math.sin(b) * 0.19)), 0.052, 0.011, upright, n=12, sides=5)
    # The door.
    for i, colour in enumerate(("stone_pale", "basalt", "window_glow")):
        plate(colour, pointed_arch(0.13, 0.2, 0.38, 0.07 - 0.035 * i), 0.03, (0, -0.215 - 0.014 * i, -0.64), bevel=0)
    for i in range(3):
        box("stone_pale", (0, -0.34 - 0.06 * i, -0.655 - 0.055 * i), (1.0 + 0.1 * i, 0.3, 0.055), bevel=0.01)
    for x, tall in ((-0.46, 0.2), (-0.33, 0.12), (0.34, 0.16), (0.47, 0.1)):
        lathe("wax", [(0.045, 0), (0.04, tall), (0.015, tall - 0.01)], (x, -0.42, -0.63), n=9)
        flame((x, -0.42, -0.64 + tall), 0.42, "sunlight")


def frozen_ramparts():
    """A battlement tower under snow, with ice hanging from its crown."""
    lathe("rampart", [(0.40, -0.72), (0.355, -0.5), (0.335, 0.12)], n=14, sharp=20)
    for row in range(5):
        for i in range(7):
            a = 2 * PI * (i + 0.5 * (row % 2)) / 7 - 0.2
            r = 0.385 - 0.012 * row
            box("rampart_pale" if (i + row) % 3 else "rampart", (r * math.cos(a) * 0.93, r * math.sin(a) * 0.93, -0.55 + 0.145 * row), (0.05, 0.19, 0.095), (0, 0, a), 0.014)
    lathe("rampart_pale", [(0.33, 0.06), (0.45, 0.2), (0.46, 0.34), (0.38, 0.34), (0.37, 0.29), (0.0005, 0.29)], n=16, sharp=20)
    lathe("snow", [(0.375, 0.29), (0.3, 0.335), (0.0005, 0.35)], n=16)
    for i in range(8):
        a = 2 * PI * i / 8 - PI / 2 + 0.2
        x, y = 0.42 * math.cos(a), 0.42 * math.sin(a)
        box("rampart_pale", (x, y, 0.42), (0.1, 0.2, 0.22), (0, 0, a), 0.012)
        ball("snow", (x, y, 0.535), (0.075, 0.125, 0.045), (0, 0, a), 9)
    for i in range(18):
        a = 2 * PI * i / 18
        long = (0.3, 0.14, 0.22, 0.1, 0.26, 0.17)[i % 6]
        lathe("ice_pale", [(0.034, 0.02), (0.022, -long * 0.45), (0.0005, -long)], (0.445 * math.cos(a), 0.445 * math.sin(a), 0.19), n=6)
    # A narrow window with cold light, and a banner stiff with frost.
    plate("black", pointed_arch(0.055, 0.2, 0.3, 0.02), 0.03, (0.1, -0.36, -0.36), (0, 0, 0.27), 0)
    plate("light", pointed_arch(0.036, 0.2, 0.28), 0.03, (0.104, -0.372, -0.35), (0, 0, 0.27), 0)
    tube("wood_dark", (0, 0.05, 0.3), (0, 0.05, 1.02), 0.018, 0.014, 6)
    sheet("navy", lambda u, v: (0.015 + 0.42 * u, 0.05 + 0.05 * math.sin(u * 6), 0.98 - (0.24 - 0.09 * (round(u * 8) % 2) * (u > 0.4)) * v - 0.05 * u), 8, 3, 0.014)
    # The wall goes on to both sides, lower than the tower.
    for k in (-1, 1):
        box("rampart", (0.52 * k, 0.06, -0.42), (0.46, 0.24, 0.6), bevel=0.012)
        for i in range(2):
            x = (0.44 + 0.22 * i) * k
            box("rampart_pale", (x, 0.0, -0.06), (0.13, 0.12, 0.15), bevel=0.01)
            ball("snow", (x, 0.0, 0.02), (0.085, 0.08, 0.035), n=8)
        for x, long in ((0.42, 0.16), (0.52, 0.24), (0.63, 0.13), (0.71, 0.19)):
            lathe("ice_pale", [(0.026, 0.02), (0.0005, -long)], (x * k, -0.07, -0.14), n=6)
        box("snow", (0.53 * k, -0.01, -0.13), (0.47, 0.16, 0.03), bevel=0.012)
    ball("snow", (0, -0.05, -0.74), (0.82, 0.5, 0.1), n=18)


def sunken_library():
    """A bookcase under a pointed arch, half drowned, with one candle that still burns."""
    plate("basalt", pointed_arch(0.62, 0.62, 1.42), 0.1, (0, 0.2, -0.62), bevel=0.01)
    plate("stone_pale", pointed_arch(0.62, 0.62, 1.42), 0.16, (0, 0.12, -0.62), bevel=0.012)
    plate("library_wood" if "library_wood" in PALETTE else "wood_dark", pointed_arch(0.5, 0.6, 1.26), 0.2, (0, 0.06, -0.6), bevel=0)
    colours = ("wine", "navy", "leather", "drowned", "dead_gold", "wine_dark", "glass_deep")
    for row, (z, half) in enumerate(((-0.42, 0.46), (-0.1, 0.46), (0.22, 0.38))):
        box("wood_dark", (0, -0.13, z - 0.02), (2 * half + 0.06, 0.24, 0.035), bevel=0.008)
        x, i = -half + 0.03, row * 3
        while x < half - 0.05:
            wide = 0.05 + 0.012 * ((i * 5) % 4)
            tall = 0.2 + 0.018 * ((i * 7) % 4)
            lean = 0.16 if i % 6 == 4 else 0
            box(colours[i % len(colours)], (x + wide / 2, -0.15, z + tall / 2), (wide * 0.92, 0.19, tall), (0, lean, 0), 0.008)
            box("dead_gold", (x + wide / 2, -0.25, z + tall * 0.72), (wide * 0.8, 0.012, 0.014), (0, lean, 0), 0)
            x, i = x + wide + 0.05 * bool(lean), i + 1
    for k in (-1, 1):
        lathe("stone_pale", [(0.1, -0.72), (0.1, -0.6), (0.068, -0.56), (0.062, 0.02), (0.1, 0.07), (0.1, 0.12)], (0.62 * k, -0.02, 0), n=12, sharp=20)
        spire((0.62 * k, -0.02, 0.12), 0.06, 0.34)
    # The water has risen over the lowest shelf, and pages drift on it.
    lathe("glass_deep", [(0.86, -0.04), (0.88, 0), (0.0005, 0.004)], (0, -0.12, -0.5), n=36)
    ring("glass_jade", (0, -0.12, -0.495), 0.86, 0.014, n=36, sides=5)
    for x, y, turn in ((-0.42, -0.52, 0.4), (0.12, -0.72, -0.3), (0.52, -0.42, 0.9), (-0.1, -0.44, 1.3)):
        box("page", (x, y, -0.487), (0.17, 0.12, 0.008), (0.06, 0.05, turn), 0)
    lathe("dead_gold", [(0.1, 0), (0.035, 0.03), (0.026, 0.2), (0.075, 0.24), (0.075, 0.26), (0.0005, 0.26)], (0.3, -0.62, -0.5), n=14)
    lathe("wax", [(0.045, 0), (0.042, 0.19), (0.015, 0.18)], (0.3, -0.62, -0.24), n=10)
    flame((0.3, -0.62, -0.06), 0.62, "sunlight")


def broken_palace():
    """A piece of the palace that hangs in the sky: an empty throne under a broken arch, before a full moon."""
    lathe("sunlight", [(0.56, -0.012), (0.56, 0.012)], (0.02, 0.62, 0.42), (PI / 2, 0, 0), n=40)
    # The torn rock and what is left of the floor.
    lathe("basalt", [(0.0005, -0.86), (0.1, -0.7), (0.2, -0.56), (0.42, -0.44), (0.66, -0.3), (0.74, -0.2), (0.0005, -0.19)], n=9, sharp=5)
    for i, (x, y, z, size) in enumerate(((-0.62, -0.3, -0.62, 0.075), (0.58, -0.34, -0.66, 0.095), (0.36, -0.42, -0.84, 0.05), (-0.3, -0.36, -0.86, 0.045))):
        lathe("basalt", [(0.0005, -size * 1.6), (size, 0), (size * 0.8, size * 0.45), (0.0005, size * 0.5)], (x, y, z), (0.1, 0.1, i), n=6, sharp=5)
    lathe("marble_pale", [(0.76, -0.2), (0.78, -0.17), (0.76, -0.13), (0.0005, -0.13)], n=9, sharp=5)
    for i in range(3):
        lathe("marble_pale", [(0.44 - 0.08 * i, 0), (0.44 - 0.08 * i, 0.055), (0.0005, 0.055)], (0, 0.04, -0.13 + 0.055 * i), n=20, sharp=20)
    # Two pillars; the arch between them has lost its other half.
    for k, tall in ((-1, 0.72), (1, 0.5)):
        lathe("marble_pale", [(0.12, 0), (0.12, 0.05), (0.08, 0.09), (0.074, tall - 0.08), (0.11, tall - 0.03), (0.11, tall)], (0.55 * k, 0.16, -0.13), n=12, sharp=20)
    for i in range(6):
        a, b = PI - i * 0.21, PI - (i + 0.86) * 0.21
        at = lambda turn: Vector((0.55 * math.cos(turn), 0.16, 0.59 + 0.5 * math.sin(turn)))
        tube("marble_pale", at(a), at(b), 0.075, 0.075, 6)
    # The throne, and nobody on it.
    box("marble", (0, 0.02, 0.17), (0.34, 0.3, 0.09), bevel=0.012)
    box("bordeaux", (0, -0.01, 0.225), (0.28, 0.24, 0.03), bevel=0.012)
    plate("marble", pointed_arch(0.17, 0.42, 0.66), 0.07, (0, 0.17, 0.12), bevel=0.012)
    plate("bordeaux", pointed_arch(0.115, 0.38, 0.56), 0.03, (0, 0.125, 0.17), bevel=0)
    for k in (-1, 1):
        box("dead_gold", (0.175 * k, 0.0, 0.33), (0.045, 0.28, 0.035), bevel=0.01)
        tube("dead_gold", (0.175 * k, -0.12, 0.33), (0.175 * k, -0.12, 0.12), 0.02, 0.026, 8)
        tube("dead_gold", (0.15 * k, -0.1, 0.14), (0.19 * k, -0.17, 0.05), 0.03, 0.038, 8)
        spire((0.17 * k, 0.17, 0.52), 0.022, 0.2, "dead_gold")
    # A banner in the wind, and a stairway that leads nowhere.
    sheet("bordeaux", lambda u, v: (-0.56 - 0.3 * u, 0.06 + 0.05 * math.sin(u * 6), 0.46 - 0.26 * v - 0.1 * u + 0.03 * math.sin(u * 5)), 8, 3, 0.012)
    for i in range(3):
        box("marble_pale", (0.2 + 0.1 * i, -0.72 - 0.07 * i, -0.3 - 0.075 * i), (0.36, 0.15, 0.055), (0, 0, 0.15 * i), 0.01)


def frame(model, view):
    """Looks at the middle of the model, close enough to fill the picture."""
    scene = bpy.context.scene
    turn = view.to_track_quat("Z", "Y")
    right, up = turn @ Vector((1, 0, 0)), turn @ Vector((0, 1, 0))
    across = [v.co.dot(right) for v in model.data.vertices]
    tall = [v.co.dot(up) for v in model.data.vertices]
    camera = bpy.data.cameras.new("c")
    camera.type = "ORTHO"
    camera.ortho_scale = max(max(across) - min(across), max(tall) - min(tall)) * 1.2
    eye = bpy.data.objects.new("c", camera)
    scene.collection.objects.link(eye)
    eye.location = right * (max(across) + min(across)) / 2 + up * (max(tall) + min(tall)) / 2 + view * 6
    eye.rotation_euler = turn.to_euler()
    scene.camera = eye


def draw(name, halo, view):
    model = whole()
    dress()
    for material in bpy.data.materials:
        if material.name == "glow":
            # Bright enough to shine, weak enough to keep its colour.
            surface = next(n for n in material.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
            surface.inputs["Emission Strength"].default_value = GLOW
    light_up()
    frame(model, view)
    scene = bpy.context.scene
    scene.render.engine, scene.cycles.device, scene.cycles.samples = "CYCLES", "CPU", 32
    scene.cycles.use_denoising, scene.cycles.max_bounces = True, 3
    scene.view_settings.view_transform = "Standard"
    scene.render.film_transparent = True
    scene.render.resolution_x = scene.render.resolution_y = SIZE
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.filepath = target = os.path.join(ICONS, name + ".png")
    bpy.ops.render.render(write_still=True)
    # A soft halo keeps dark things readable on a dark card.
    image = bpy.data.images.load(target)
    pixels = numpy.empty(SIZE * SIZE * 4, dtype=numpy.float32)
    image.pixels.foreach_get(pixels)
    pixels = pixels.reshape(SIZE, SIZE, 4)
    solid = pixels[..., 3:4]
    glow = blurred(pixels[..., 3], 11)[..., None] * 0.55 * (1 - solid)
    alpha = solid + glow
    colour = (pixels[..., :3] * solid + numpy.array(halo, dtype=numpy.float32) * glow) / numpy.maximum(alpha, 1e-4)
    image.pixels.foreach_set(numpy.concatenate([colour, alpha], axis=2).astype(numpy.float32).ravel())
    image.filepath_raw, image.file_format = target, "PNG"
    image.save()
    print(f"ICON {name}")


os.makedirs(ICONS, exist_ok=True)
for make, halo in (
    (mirror_shard, COLD), (forked_light, COLD), (ice_core, COLD), (ember_seed, WARM), (long_horizon, WARM), (ward_seal, WARM),
    (crescent, COLD), (wind_boots, COLD), (light_trail, COLD), (chain_spark, COLD), (echo, WARM), (black_hole, VIOLET), (brittle_ice, COLD),
    (greedy_light, WARM), (last_breath, WARM), (trap_master, COLD), (sharp_light, WARM), (rising_light, WARM), (blind_spot, VIOLET), (glare, WARM), (heart, (1.0, 0.25, 0.4)), (points, WARM),
    (ice_wave, COLD), (flame_wave, WARM), (spear, COLD), (hammer, WARM), (daggers, COLD), (whip, COLD),
    (fading_cathedral, WARM), (frozen_ramparts, COLD), (sunken_library, WARM), (broken_palace, VIOLET),
):
    if ONLY and make.__name__ not in ONLY:
        continue
    start()
    make()
    draw(make.__name__, halo, FROM_ABOVE if make is trap_master else VIEW)
