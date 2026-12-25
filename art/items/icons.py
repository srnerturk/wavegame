"""Pictures for the cards: every item, the heart, the points and the chapters. Drawn here, never in the game."""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import *  # noqa: E402,F403
from forge import LILY, moved  # noqa: E402
from studio import blurred, light_up  # noqa: E402
from items import pistol, swords  # noqa: E402

import numpy  # noqa: E402
from mathutils import Euler, noise  # noqa: E402

# Names after "--" draw only those cards.
ONLY = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ICONS = os.path.join(ROOT, "content", "icons")
SIZE = 256
VIEW = Vector((0.9, -3.0, 1.25)).normalized()
FROM_ABOVE = Vector((0.7, -2.0, 2.3)).normalized()
GLOW = 1.15
COLD, WARM, VIOLET, JADE = (0.25, 0.6, 1.0), (1.0, 0.62, 0.2), (0.5, 0.25, 1.0), (0.2, 0.8, 0.55)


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


def antique_pistol():
    """The lock towards the eye, rolled a little, so that the light in the barrel shows."""
    pistol.antique_pistol()
    lie = Matrix.Rotation(1.02, 4, "Y") @ Matrix.Rotation(-0.42, 4, "Z")
    for part in parts():
        part.data.transform(lie)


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


# --- light boons: the shape tells the move, the matter tells the element ---------------------------

PALETTE.update({
    "fire_edge": ("glow", (0.70, 0.22, 0.03)),
    "fire_core": ("glow", (1.0, 0.74, 0.30)),
    "frost_edge": ("metal", (0.16, 0.42, 0.88)),
    "spark_edge": ("glow", (0.17, 0.05, 0.80)),
    "spark_core": ("glow", (0.66, 0.58, 1.0)),
    "night": ("matte", (0.012, 0.016, 0.040)),
    "horn_glow": ("glow", (0.72, 0.62, 0.36)),
    "coal": ("matte", (0.055, 0.040, 0.042)),
    "marble_white": ("matte", (0.56, 0.53, 0.50)),
    "ember_steel": ("metal", (0.200, 0.160, 0.155)),
    "frost_steel": ("metal", (0.42, 0.59, 0.80)),
    "frost_trim": ("metal", (0.46, 0.52, 0.62)),
    "ink_steel": ("metal", (0.125, 0.140, 0.240)),
    "marble_steel": ("metal", (0.66, 0.63, 0.58)),
    "dawn_steel": ("metal", (0.60, 0.42, 0.44)),
    "dawn_trim": ("metal", (0.90, 0.52, 0.28)),
    "candle_steel": ("metal", (0.29, 0.25, 0.22)),
    "ember_tabard": ("matte", (0.050, 0.034, 0.034)),
    "flame_gold": ("glow", (0.95, 0.40, 0.09)),
    "flame_heart": ("glow", (1.0, 0.74, 0.32)),
    "forged_iron": ("metal", (0.060, 0.056, 0.064)),
    "wax_pale": ("matte", (0.80, 0.64, 0.38)),
    "warm_wax": ("matte", (0.74, 0.52, 0.25)),
    "slate": ("matte", (0.10, 0.115, 0.15)),
    "dusk": ("matte", (0.045, 0.028, 0.14)),
    "moon": ("glow", (0.40, 0.24, 0.82)),
})


def shifted(first, matrix):
    """Moves every part made since `first`."""
    for part in parts()[first:]:
        part.data.transform(matrix)


def faded(part, colour, share):
    """Mixes in a second colour. share(place) runs from 0 to 1."""
    other = PALETTE[colour][1]
    colours = part.data.color_attributes["Color"].data
    for vertex in part.data.vertices:
        s = min(1, max(0, share(vertex.co)))
        colours[vertex.index].color = (*(mix(c, w, s) for c, w in zip(colours[vertex.index].color, other)), 1)
    return part


def tongue(root, angle, long, wide, bend=0.25):
    """A flame along an angle of the picture: ember outside, pale gold inside."""
    root = Vector(root)
    way = Vector((math.cos(angle), 0, math.sin(angle)))
    aside = Vector((-way.z, 0, way.x))

    def skin(size, ahead):
        def shape(u, v):
            a = 2 * PI * u
            r = wide * size * math.sin(PI * min(1, v ** 0.6)) * (1 - 0.3 * v) + 0.003
            middle = root + way * long * size * v + aside * bend * long * (v * v * size * size - 0.35 * v * size)
            return middle + aside * r * math.cos(a) + Vector((0, r * 0.55 * math.sin(a) - ahead, 0))

        return shape

    outer = sheet("fire_edge", skin(1, 0), 12, 12, 0.004)
    faded(outer, "fire_core", lambda p: 0.55 - 0.9 * (p - root).length / long)
    sheet("fire_core", skin(0.66, wide * 0.42), 12, 10, 0.004)


def zigzag(root, angle, long, wide):
    """A stroke of lightning along an angle of the picture: violet outside, white inside."""
    c, s = math.cos(angle), math.sin(angle)
    # (along, aside), from the broad end to the tip.
    stroke = [(0.0, -0.12), (0.0, 0.12), (0.36, 0.0), (0.38, 0.95), (1.0, -0.35), (0.52, -0.15), (0.5, -1.0)]
    for colour, size, ahead in (("spark_edge", 1.0, 0.0), ("spark_core", 0.6, 0.045)):
        outline = [((0.45 + (x - 0.45) * mix(1, size, 0.7)) * long, (0.05 + (z - 0.05) * size) * wide) for x, z in stroke]
        plate(colour, [(x * c - z * s, x * s + z * c) for x, z in outline], 0.05, (root[0], root[1] - ahead, root[2]), bevel=0)


def matter(element, root, angle, long, wide, bend=0.25):
    """What an element is made of, growing from a point along an angle of the picture."""
    if element == "fire":
        tongue(root, angle, long, wide, bend)
    elif element == "ice":
        way = Vector((math.cos(angle), 0, math.sin(angle)))
        shard = Vector(root) + way * long * 0.3
        crystal("ice", shard, wide * 0.78, long, (0, PI / 2 - angle, 0))
        faded(parts()[-1], "ice_pale", lambda p: ((p - Vector(root)).dot(way) / long - 0.45) * 1.6)
    else:
        zigzag(root, angle, long * 1.05, wide * 1.15)


BODY = {"fire": ("fire_edge", "fire_core"), "ice": ("frost_edge", "ice_pale"), "spark": ("spark_edge", "spark_core")}


def finisher(element):
    """The third cut: a broad sword driven into the ground, which bursts open."""
    edge, core = BODY[element]
    lathe("dark_leather", [(0.052, 0.36), (0.06, 0.5), (0.052, 0.64)], n=12)
    for z in (0.43, 0.5, 0.57):
        ring("gold", (0, 0, z), 0.056, 0.011, n=12, sides=5)
    ball("gold", (0, 0, 0.72), (0.1, 0.07, 0.1), n=14)
    for k in (-1, 1):
        tube("gold", (0, 0, 0.32), (0.3 * k, 0, 0.27), 0.062, 0.045, 10)
        ball("gold", (0.33 * k, 0, 0.265), 0.066, n=10)
    ball(core, (0, -0.04, 0.32), (0.085, 0.075, 0.085), n=14)
    first = len(parts())
    blade(edge, [(0.15, 0), (0.17, 0.12), (0.215, 0.55), (0.001, 1.0)], 0.05)
    blade(core, [(0.075, 0), (0.095, 0.12), (0.13, 0.56), (0.001, 0.86)], 0.075)
    blade("steel", [(0.17, -0.02), (0.13, 0.12), (0.001, 0.3)], 0.09)
    shifted(first, Matrix.Translation((0, 0, 0.28)) @ Matrix.Rotation(PI, 4, "Y"))
    shifted(0, Matrix.Rotation(0.3, 4, "Y"))
    tip = Vector((-0.2, 0, -0.62))
    for angle, long, y in ((0.2, 0.62, -0.1), (0.75, 0.6, 0.12), (2.3, 0.56, 0.12), (2.85, 0.5, -0.1)):
        matter(element, tip + Vector((0.09 * math.cos(angle), y, 0)), angle, long, 0.11, 0.3 if angle < 1.5 else -0.3)


def armoured_foot(steel, ridge, lining, trim="gold"):
    """A greave and a long gothic toe under plates that overlap. The foot points to the right."""
    lathe(steel, [(0.125, -0.24), (0.135, -0.1), (0.17, 0.1), (0.205, 0.32), (0.19, 0.44)], (-0.05, 0, 0), n=24)
    lathe(lining, [(0.175, 0.4), (0.15, 0.47), (0.0005, 0.49)], (-0.05, 0, 0), n=20)
    sheet(ridge, lambda u, v: (-0.05 + (0.15 + 0.062 * v) * math.cos((u - 0.5) * 1.9), (0.15 + 0.062 * v) * math.sin((u - 0.5) * 1.9), -0.12 + (0.44 + 0.07 * math.cos((u - 0.5) * 3)) * v), 10, 6, 0.02)
    ball(steel, (-0.1, 0, -0.33), (0.16, 0.145, 0.17), n=18)
    # (where it begins and ends, how high and how wide it is there)
    spots = ((-0.04, 0.31, 0.165), (0.1, 0.235, 0.17), (0.22, 0.18, 0.165), (0.34, 0.135, 0.145), (0.46, 0.095, 0.115), (0.86, 0.012, 0.004))

    def arched(a, b, grow):
        def shape(u, v):
            turn, share = (u - 0.5) * PI, v if b[0] < 0.8 else math.sin(v * PI / 2)
            x, high, wide = mix(a[0], b[0], v), mix(a[1], b[1], share if b[0] < 0.8 else v ** 1.25), mix(a[2], b[2], v ** 1.6 if b[0] > 0.8 else v)
            lip = grow + 0.012 * v
            return x + 0.02 * v, (wide + lip) * math.sin(turn), -0.5 + (high + lip) * math.cos(turn)

        return shape

    for i, (a, b) in enumerate(zip(spots, spots[1:])):
        plate_ = arched(a, b, 0.024 - 0.005 * i)
        sheet(ridge if i % 2 else steel, plate_, 16, 6, 0.012)
        if i < 4:
            edge = [plate_(u / 16, 1.0) for u in range(17)]
            for p, q in zip(edge, edge[1:]):
                tube(trim, p, q, 0.011, 0.011, 5)
    plate("dark_leather" if trim == "gold" and steel != "black" else steel, [(-0.25, -0.48), (0.5, -0.48), (0.88, -0.48), (0.5, -0.53), (0.04, -0.55), (0.0, -0.62), (-0.25, -0.62)], 0.3, bevel=0.015)


def dash(element):
    """An armoured foot on its way, with a wing of the element at its ankle."""
    core = BODY[element][1]
    armoured_foot("steel", "silver", "mail")
    ring("gold", (-0.05, 0, 0.43), 0.2, 0.03, n=24, sides=7)
    ring("gold", (-0.05, 0, -0.15), 0.148, 0.024, n=24, sides=7)
    for angle, long in ((2.15, 0.62), (2.55, 0.8), (2.92, 0.78), (3.28, 0.6)):
        matter(element, (-0.12, -0.2 - 0.03 * (3.3 - angle), -0.06), angle, long, 0.105, -0.22)
    lathe("gold", [(0.1, 0), (0.09, 0.04), (0.05, 0.06)], (-0.08, -0.17, -0.09), (PI / 2, 0, 0), n=16)
    ball(core, (-0.08, -0.24, -0.09), (0.06, 0.04, 0.06), n=12)
    shifted(0, Matrix.Rotation(0.22, 4, "Y"))


def throw(element):
    """A crescent of the element in flight, which leaves some of itself behind."""
    edge, core = BODY[element]
    facets = 9 if element == "ice" else 30

    def moon(outer, inner, reach, y):
        def shape(u, v):
            a = (u - 0.5) * 2 * reach
            thick = (outer - inner) * max(0.03, math.cos(a / reach * PI / 2)) ** 0.75
            r = outer - v * thick
            # The middle is thick and the edges are sharp, like a blade.
            return r * math.cos(a) - 0.25, y - 0.09 * math.sin(PI * v), r * math.sin(a)

        return shape

    sharp = sheet(edge, moon(0.8, 0.4, 1.35, 0.0), facets, 2 if element == "ice" else 6, 0.02)
    if element == "ice":
        sharp.data.shade_flat()
    sheet(core, moon(0.82, 0.68, 1.3, -0.05), facets, 2, 0.03)
    for z, long, wide in ((0.36, 0.42, 0.085), (0.13, 0.68, 0.11), (-0.13, 0.62, 0.11), (-0.36, 0.4, 0.085)):
        matter(element, (0.22 - 0.4 * z * z, 0.02, z), PI, long, wide, 0.16 if z > 0 else -0.16)
    shifted(0, Matrix.Rotation(-0.42, 4, "Y"))


def special(element):
    """The seal of the great spell: a sun whose rays are the element."""
    core = BODY[element][1]
    upright = (PI / 2, 0, 0)
    n = {"fire": 10, "ice": 10, "spark": 7}[element]
    for i in range(n):
        a = PI / 2 + 2 * PI * i / n
        long = 0.44 if element == "spark" or i % 2 == 0 else 0.3
        matter(element, (0.36 * math.cos(a), 0.05, 0.36 * math.sin(a)), a, long, 0.12, 0.35)
    lathe("night", [(0.38, -0.03), (0.38, 0.05), (0.0005, 0.05)], (0, 0, 0), upright, n=40)
    ring("gold", (0, -0.05, 0), 0.38, 0.05, upright, n=40, sides=8)
    ring("dead_gold", (0, -0.06, 0), 0.3, 0.014, upright, n=36, sides=5)
    plate("gold", star(8, 0.27, 0.15), 0.05, (0, -0.08, 0), bevel=0.012)
    ball(core, (0, -0.1, 0), (0.135, 0.09, 0.135), n=20)


def boon(move, element):
    def make():
        move(element)

    make.__name__ = f"{move.__name__}_{element}"
    return make


# --- rare boons: a crowned medal that can hardly hold what it carries --------------------------------


def little_crown(at, size):
    x, y, z = at
    points = [(-0.5, 0), (-0.62, 0.62), (-0.3, 0.32), (0, 0.85), (0.3, 0.32), (0.62, 0.62), (0.5, 0)]
    plate("gold", [(a * size, b * size) for a, b in points], 0.09, at, bevel=0.012)
    for a, b in ((-0.62, 0.66), (0, 0.9), (0.62, 0.66)):
        ball("gold", (x + a * size, y, z + b * size), 0.13 * size, n=10)
    box("gold", (x, y - 0.02, z + 0.04 * size), (1.08 * size, 0.12, 0.2 * size), bevel=0.012)
    ball("sunlight", (x, y - 0.09, z + 0.32 * size), 0.1 * size, n=10)


def medal(colour="night"):
    upright = (PI / 2, 0, 0)
    lathe(colour, [(0.62, -0.02), (0.62, 0.02), (0.0005, 0.02)], (0, 0.12, 0), upright, n=56)
    ring("gold", (0, 0.08, 0), 0.64, 0.055, upright, n=56, sides=8)
    ring("dead_gold", (0, 0.07, 0), 0.545, 0.014, upright, n=48, sides=5)
    for i in range(16):
        a = 2 * PI * (i + 0.5) / 16
        ball("gold", (0.64 * math.cos(a), 0.02, 0.64 * math.sin(a)), 0.034, n=8)
    little_crown((0, 0.04, 0.66), 0.24)


def heart_skin(size, deep, k, rough=None):
    def shape(u, v):
        t, r = 2 * PI * u, math.sin(PI * v / 2)
        x = 16 * math.sin(t) ** 3
        z = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
        grow = 1 + (rough(u, v) if rough else 0)
        return x * r * size * grow, k * deep * math.cos(PI * v / 2) * grow, z * r * size * grow

    return shape


def ember_heart():
    """A heart of amber glass that never stops burning."""
    medal()
    for x, angle, long in ((-0.26, 1.95, 0.42), (-0.11, 1.7, 0.6), (0.06, 1.5, 0.72), (0.2, 1.3, 0.54), (0.32, 1.1, 0.4)):
        tongue((x, -0.05, 0.16), angle, long, 0.12, 0.2 if x < 0 else -0.2)
    for k in (-1, 1):
        skin = sheet("fire_edge", heart_skin(0.0255, 0.2, k), 32, 8, 0.004)
        skin.data.transform(Matrix.Translation((0, -0.14, -0.06)))
        faded(skin, "fire_core", lambda p: 0.95 - math.hypot(p.x, p.z - 0.02) / 0.24)
    edge = [Vector(heart_skin(0.0268, 0, 1)(i / 36, 1)) + Vector((0, -0.14, -0.06)) for i in range(37)]
    for a, b in zip(edge, edge[1:]):
        tube("gold", a, b, 0.03, 0.03, 7)
    # A crown of forged thorns holds it.
    spots = [Vector((0.385 * math.cos(a), -0.15 + 0.225 * math.sin(a), 0.0 - 0.05 * math.cos(a) + 0.11 * math.sin(a) + 0.012 * math.sin(a * 9))) for a in (PI + PI * i / 20 for i in range(21))]
    for i, (p, q) in enumerate(zip(spots, spots[1:])):
        tube("black_steel", p, q, 0.027, 0.027, 7)
        if i % 3 == 1:
            up = 1 if i % 2 else -1
            lathe("black_steel", [(0.024, 0), (0.0005, 0.1)], p, (PI / 2 - 0.9 * up, 0, 0.3), n=6)


def snowflake(size, y):
    for i in range(6):
        a = PI / 2 + i * PI / 3
        way, aside = Vector((math.cos(a), 0, math.sin(a))), Vector((-math.sin(a), 0, math.cos(a)))
        crystal("ice_pale", way * size * 0.5 + Vector((0, y, 0)), size * 0.085, size * 0.98, (0, PI / 2 - a, 0))
        for at, long in ((0.42, 0.3), (0.66, 0.24)):
            for k in (-1, 1):
                out = (way * 0.62 + aside * k * 0.78).normalized()
                turn = (0, PI / 2 - math.atan2(out.z, out.x), 0)
                crystal("ice", way * size * at + out * size * long * 0.42 + Vector((0, y, 0)), size * 0.06, size * long, turn)
    lathe("ice_pale", [(size * 0.2, 0), (size * 0.14, size * 0.12), (0.0005, size * 0.16)], (0, y - 0.03, 0), (PI / 2, PI / 6, 0), n=6, sharp=5)


def still_snow():
    """A snowflake that has stopped in the air, on the dial of a clock without hands."""
    medal("navy")
    for i in range(12):
        a = i * PI / 6
        if i % 3 == 1 or i % 3 == 2:
            box("silver", (0.475 * math.cos(a), 0.07, 0.475 * math.sin(a)), (0.09, 0.03, 0.028), (0, -a, 0), 0.006)
    snowflake(0.62, -0.1)


def shadow_step():
    """A step that nobody has seen, before a violet moon."""
    medal("moon")
    first = len(parts())
    armoured_foot("black", "black", "black")
    ring("gold", (-0.05, 0, 0.43), 0.2, 0.022, n=24, sides=7)
    ring("gold", (-0.05, 0, -0.15), 0.148, 0.018, n=24, sides=7)
    for angle, long in ((2.35, 0.5), (2.72, 0.66), (3.05, 0.68), (3.4, 0.5)):
        smoke((-0.12, -0.16, -0.05), angle, long, 0.09, -0.4)
    ball("glass_lilac", (-0.09, -0.17, -0.06), (0.06, 0.04, 0.06), n=12)
    shifted(first, Matrix.Translation((0.0, -0.2, 0.05)) @ Matrix.Rotation(0.2, 4, "Y") @ Matrix.Scale(0.96, 4))


def smoke(root, angle, long, wide, bend):
    """A tatter of shadow that thins out."""
    root = Vector(root)
    way = Vector((math.cos(angle), 0, math.sin(angle)))
    aside = Vector((-way.z, 0, way.x))

    def shape(u, v):
        a, r = 2 * PI * u, wide * math.sin(PI * min(1, v ** 0.6)) + 0.003
        middle = root + way * long * v + aside * (bend * long * v * v + 0.05 * math.sin(v * 7))
        return middle + aside * r * math.cos(a) + Vector((0, r * 0.5 * math.sin(a), 0))

    faded(sheet("black", shape, 10, 12, 0.004), "violet", lambda p: (p - root).length / long * 1.3)


def forged_crown(radius, tall, colour="gold", arc=None, points=8, gems=("navy", "wine"), light=None):
    """A king's crown that stands on z = 0. An arc leaves the rest of the circle out."""
    begin, end = arc or (0, 2 * PI)
    r = radius
    band = [(r - 0.02, 0), (r + 0.025, 0), (r + 0.035, 0.03), (r + 0.01, 0.05), (r + 0.01, 0.15), (r + 0.035, 0.17), (r + 0.025, 0.2), (r - 0.02, 0.2), (r - 0.02, 0)]
    lathe(colour, band, n=48, arc=(begin, end))
    for i in range(points):
        a = -PI / 2 + 2 * PI * i / points
        if arc and not any(begin + 0.12 < a + turn < end - 0.12 for turn in (0, 2 * PI, -2 * PI)):
            continue
        high, wide = (tall, 0.0) if i % 2 == 0 else (tall * 0.62, 0.09)
        root = Vector((r * math.cos(a), r * math.sin(a), 0.18))
        turn = (-0.16, 0, a + PI / 2)
        if i % 2 == 0:
            outline = moved(LILY + [(-x, z) for x, z in reversed(LILY[1:-1])], 0, 0.2 * high, 0, 0.8 * high)
        else:
            outline = [(-wide, 0), (wide, 0), (wide * 0.3, high * 0.5), (0, high), (-wide * 0.3, high * 0.5)]
        plate(colour, outline, 0.05, root, turn, 0.012)
        top = root + Euler(turn).to_matrix() @ Vector((0, 0, high))
        if i % 2 or light:
            ball(light or colour, top, 0.042, n=10)
        out = Vector((math.cos(a), math.sin(a), 0))
        ball(light if light and i % 2 == 0 else gems[i % 2], out * (r + 0.02) + Vector((0, 0, 0.1)), (0.05, 0.05, 0.055), n=10)


def crown_light():
    """A crown that is worn by the light itself."""
    medal("navy")
    for i in range(7):
        a = PI / 2 + (i - 3) * 0.44
        long = 0.6 if i % 2 else 0.5
        side_, way = Vector((-math.sin(a), math.cos(a))) * 0.075, Vector((math.cos(a), math.sin(a)))
        plate("sunlight", [tuple(way * 0.1 + side_), tuple(way * long), tuple(way * 0.1 - side_)], 0.03, (0, 0.03, -0.08), bevel=0)
    first = len(parts())
    ball("sunlight", (0, 0, 0.12), (0.3, 0.3, 0.16), n=20)
    forged_crown(0.42, 0.48, points=8, light="light")
    shifted(first, Matrix.Translation((0, -0.42, -0.4)) @ Matrix.Rotation(-0.05, 4, "X"))


# --- what the levels give ------------------------------------------------------------------------


def scribe_quill():
    """The quill of a drowned scribe, still wet with light, in its inkwell."""
    lathe("drowned", [(0.3, -0.72), (0.33, -0.66), (0.33, -0.44), (0.24, -0.34), (0.13, -0.3)], n=8, sharp=20)
    for r, z in ((0.33, -0.68), (0.14, -0.29), (0.335, -0.44)):
        ring("gold", (0, 0, z), r, 0.028, (0, 0, PI / 8), n=24 if r < 0.2 else 8, sides=6)
    plate("gold", star(8, 0.13, 0.07), 0.03, (0.03, -0.32, -0.55), (0.0, 0, 0.1), 0.006)
    ball("mirror_edge", (0.03, -0.345, -0.55), (0.045, 0.03, 0.045), n=10)
    lathe("mirror_edge", [(0.115, -0.292), (0.0005, -0.28)], n=16)

    def spine(t):
        return Vector((0.02 + 0.62 * t * t * 0.75 + 0.1 * t, 0, -0.32 + 1.24 * t - 0.12 * t * t))

    def vane(k):
        def shape(u, v):
            t = mix(0.3, 1.0, v)
            here, ahead = spine(t), spine(t + 0.01)
            way = (ahead - here).normalized()
            aside = Vector((-way.z, 0, way.x)) * k
            full = (0.21 if k > 0 else 0.15) * math.sin(PI * min(1, (v * 0.93 + 0.03)) ** 0.62) ** 0.8
            notch = 0.62 if round(v * 24) in ((6, 13) if k > 0 else (9, 17)) else 1.0
            return here + (aside * full * notch - way * 0.13 * u) * u + Vector((0, -0.05 * math.sin(u * 2.2), 0))

        return shape

    for k in (-1, 1):
        half = sheet("paper", vane(k), 5, 24, 0.012)
        faded(half, "drowned", lambda p: 1.03 - math.exp(-3.4 * max(0.0, p.z - 0.12)))
    for i in range(14):
        a, b = spine(i / 14), spine((i + 1) / 14)
        tube("gold" if i < 3 else "bone", a + Vector((0, -0.02, 0)), b + Vector((0, -0.02, 0)), 0.03 - 0.0016 * i, 0.03 - 0.0016 * (i + 1), 8)
    for x, z, size in ((-0.34, -0.12, 0.1), (-0.2, 0.2, 0.07), (-0.46, 0.22, 0.05)):
        plate("mirror_edge", star(4, size, size * 0.26), 0.02, (x, -0.1, z), bevel=0)


def cracked_crown():
    """A crown that has split over the brow, and the light that waited in it."""
    gap = -PI / 2 + 0.22
    for begin, end, lean, away in ((gap + 0.09, gap + PI, 0.15, 0.03), (gap + PI, gap + 2 * PI - 0.09, -0.17, -0.03)):
        first = len(parts())
        forged_crown(0.52, 0.52, arc=(begin, end), points=8)
        shifted(first, Matrix.Translation((away, 0, 0)) @ Matrix.Rotation(lean, 4, "Y"))
    # The crack itself, and the lily that fell when it opened.
    right = [(0.05, 0.62), (0.0, 0.4), (0.07, 0.36), (0.03, 0.14), (0.09, 0.1), (0.0, -0.22)]
    left = [(-0.03, 0.08), (0.02, 0.12), (-0.05, 0.3), (0.01, 0.34), (-0.02, 0.42)]
    plate("sunlight", [(0.11 + x * 1.15, z) for x, z in right + left], 0.03, (0, -0.47, 0), bevel=0)
    plate("gold", moved(LILY + [(-x, z) for x, z in reversed(LILY[1:-1])], 0, 0, 1.9, 0.36), 0.06, (-0.06, -0.72, -0.26), (0.5, 0, 0), 0.012)
    for x, z, size, turn in ((0.34, -0.3, 0.05, 1.0), (0.24, 0.55, 0.04, 0.2)):
        plate("gold", [(-size, -size * 0.6), (size, -size * 0.3), (size * 0.2, size)], 0.05, (x, -0.55, z), (0.2, turn, 0.2), 0.01)
    for x, z, size in ((0.24, 0.78, 0.12), (-0.02, 0.66, 0.07)):
        plate("sunlight", star(4, size, size * 0.26), 0.02, (x, -0.4, z), bevel=0)


def front_of(things):
    """Tells where the eye meets these parts at (x, z). None where there is nothing."""
    trees = [BVHTree.FromPolygons([v.co for v in thing.data.vertices], [tuple(f.vertices) for f in thing.data.polygons]) for thing in things]

    def meet(x, z):
        hits = [tree.ray_cast(Vector((x, -2, z)), Vector((0, 1, 0)))[0] for tree in trees]
        return min((hit for hit in hits if hit), key=lambda hit: hit.y, default=None)

    return meet


def golem_heart():
    """The golem's heart: rough stone with fire in its cracks, still in its iron."""
    rough = lambda u, v: 0.07 * math.sin(u * 47) * math.sin(v * 9 + 1) + 0.04 * math.sin(u * 23 + v * 17)
    for k in (-1, 1):
        rock = sheet("stone_pale", heart_skin(0.038, 0.3, k, rough), 18, 5, 0.004)
        rock.data.shade_flat()
        faded(rock, "coal", lambda p: 0.55 - p.z)

    on_stone = front_of(parts()[:])

    def crack(spots, thick):
        line = [Vector(a).lerp(Vector(b), i / 4) for a, b in zip(spots, spots[1:]) for i in range(4)] + [Vector(spots[-1])]
        line = [spot for spot in (on_stone(*p) for p in line) if spot]
        for i, (a, b) in enumerate(zip(line, line[1:])):
            r1, r2 = (thick * (1 - 0.85 * k / (len(line) - 1)) for k in (i, i + 1))
            tube("fire_edge", a, b, r1, r2, 6)
            tube("fire_core", a + Vector((0, -r1 * 0.75, 0)), b + Vector((0, -r2 * 0.75, 0)), r1 * 0.5, r2 * 0.5, 6)

    crack([(0, 0.02), (0.1, 0.14), (0.08, 0.24), (0.2, 0.36), (0.19, 0.46)], 0.042)
    crack([(0.08, 0.24), (0.28, 0.2), (0.36, 0.26)], 0.026)
    crack([(0, 0.02), (-0.12, 0.1), (-0.16, 0.24), (-0.3, 0.28), (-0.36, 0.4)], 0.042)
    crack([(-0.16, 0.24), (-0.1, 0.36), (-0.14, 0.44)], 0.024)
    crack([(0, 0.02), (0.06, -0.14), (0.0, -0.24), (0.05, -0.4), (0.0, -0.52)], 0.042)
    crack([(0, 0.02), (-0.16, -0.04), (-0.24, 0.02), (-0.42, -0.04)], 0.032)
    ball("fire_core", on_stone(0, 0.02), (0.07, 0.04, 0.07), n=12)
    # One iron band is left, with a broken link at each end.
    first = len(parts())
    for i in range(16):
        a, b = (PI + PI * (i + s) / 16 for s in (0, 1))
        p, q = (Vector((0.6 * math.cos(t), 0.37 * math.sin(t), 0)) for t in (a, b))
        way = (q - p).to_track_quat("X", "Z").to_euler()
        box("dark_steel", (p + q) / 2, ((q - p).length * 1.1, 0.045, 0.12), way, 0.008)
        if i % 3 == 1:
            ball("steel", (p + q) / 2 + Vector((0, -0.03, 0)), 0.03, n=8)
    for k in (-1, 1):
        ring("dark_steel", (0.68 * k, 0, -0.04), 0.08, 0.026, (PI / 2, 0, 0), (1, 1, 1.3), n=14, sides=6)
    shifted(first, Matrix.Translation((0, 0, -0.2)) @ Matrix.Rotation(-0.3, 4, "Y") @ Matrix.Scale(0.9, 4))


def horn(colour, line, thick, n=16, steps=18):
    """Something round that follows a line and changes its thickness. Both take a share from 0 to 1."""

    def shape(u, v):
        here = Vector(line(v))
        way = (Vector(line(v + 0.01)) - Vector(line(v - 0.01))).normalized()
        aside = way.cross(Vector((0, 1, 0))).normalized()
        a, r = 2 * PI * u, max(0.002, thick(v))
        return here + aside * r * math.cos(a) + aside.cross(way) * r * math.sin(a)

    return sheet(colour, shape, n, steps, 0.004)


def wolf_fang():
    """A wolf's fang in a silver cap, on a cord with beads."""

    def fang(at, size, lean, front):
        first = len(parts())
        tooth = horn("bone", lambda t: (0.34 * t * t - 0.1 * t, 0, 0.1 - 0.98 * t), lambda t: 0.185 * (1 - t ** 1.7) + 0.02 * math.sin(PI * t), 18, 20)
        faded(tooth, "root", lambda p: math.exp((p.z - 0.05) * 2.6))
        lathe("silver" if front else "dark_steel", [(0.205, -0.03), (0.225, 0.0), (0.2, 0.03), (0.2, 0.16), (0.215, 0.2), (0.13, 0.28), (0.05, 0.31)], n=20)
        for i in range(8):
            a = 2 * PI * i / 8
            lathe("silver" if front else "dark_steel", [(0.045, 0), (0.0005, 0.14)], (0.2 * math.cos(a), 0.2 * math.sin(a), 0.0), (PI, 0, 0), n=5)
        ring("gold", (0, 0, 0.1), 0.205, 0.022, n=24, sides=6)
        ring("gold", (0, 0, 0.36), 0.06, 0.022, (PI / 2, 0, 0), n=16, sides=6)
        if front:
            ball("eye_frost", (0.03, -0.21, 0.1), (0.05, 0.035, 0.05), n=12)
        shifted(first, Matrix.Translation(at) @ Matrix.Rotation(lean, 4, "Y") @ Matrix.Scale(size, 4))

    fang((-0.08, -0.05, 0.05), 1.0, 0.12, True)
    fang((0.38, 0.12, 0.12), 0.62, -0.22, False)
    fang((-0.46, 0.12, 0.14), 0.55, 0.36, False)
    spots = [Vector((-0.78 + 1.5 * t, 0.06, 0.62 - 1.0 * math.sin(PI * t) * 0.26 + 0.12 * math.sin(t * 9) * 0.2)) for t in (i / 18 for i in range(19))]
    for a, b in zip(spots, spots[1:]):
        tube("leather", a, b, 0.03, 0.03, 7)
    for i, colour in ((3, "ice"), (4, "gold"), (13, "gold"), (12, "ice"), (17, "gold"), (1, "gold")):
        ball(colour, spots[i], 0.062 if colour == "ice" else 0.05, n=10)


def twin_shadow():
    """A pale mask and its shadow, which has a face of its own."""

    def face(ahead):
        def shape(u, v):
            x = (u - 0.5) * 2
            half = 0.36 * (1 - 0.1 * (1 - v) ** 2) * math.sqrt(max(0.0, 1 - max(0.0, (v - 0.34) / 0.67) ** 2.4)) if v > 0.34 else 0.36 * (0.72 + 0.28 * math.sin(v / 0.34 * PI / 2))
            nose = 0.12 * math.exp(-(x / 0.16) ** 2) * math.exp(-((v - 0.56) / 0.13) ** 2) + 0.05 * math.exp(-(x / 0.12) ** 2) * math.exp(-((v - 0.4) / 0.12) ** 2)
            brow = 0.035 * math.exp(-((v - 0.33 + 0.06 * x * x) / 0.05) ** 2)
            chin = 0.04 * math.exp(-(x / 0.35) ** 2) * math.exp(-((v - 0.93) / 0.08) ** 2)
            return x * half, -0.26 * math.sqrt(max(0.0, 1 - 0.92 * x * x)) - nose - brow - chin - ahead, 0.52 - 1.08 * v

        return shape

    def mask(skin, trim, inside, place, smiles):
        first = len(parts())
        sheet(skin, face(0), 26, 30, 0.03)
        on_face = face(0.022)
        for k in (-1, 1):
            def eye(u, v, k=k):
                a, r = 2 * PI * u, v
                x = 0.45 + 0.25 * r * math.cos(a)
                z = 0.44 + 0.058 * r * math.sin(a) * (0.55 if math.sin(a) < 0 else 1) - 0.16 * (x - 0.45)
                return on_face(0.5 + k * x / 2, z)

            sheet(inside, eye, 18, 3, 0.004)
        def mouth(u, v):
            x = (u - 0.5) * 2 * 0.42
            bend = (0.018 if smiles else -0.045) * (1 - (x / 0.42) ** 2)
            return on_face(0.5 + x / 2, 0.765 + bend + (v - 0.5) * 0.042 * (1 - (x / 0.42) ** 2) ** 0.5)

        sheet(inside, mouth, 14, 2, 0.004)
        edge = [Vector(face(0)(0.003, i / 24)) for i in range(25)]
        rim = edge + [Vector(face(0)(0.997, i / 24)) for i in range(24, -1, -1)]
        top = [Vector(face(0)(1 - i / 12, 0)) for i in range(13)]
        for line in (rim, top):
            for a, b in zip(line, line[1:]):
                if (b - a).length > 0.002:
                    tube(trim, a, b, 0.024, 0.024, 6)
        # Rays on the brow, as on the old kings' masks.
        for i in range(5):
            a = PI / 2 + (i - 2) * 0.34
            lathe(trim, [(0.045, 0), (0.0005, 0.26 if i % 2 == 0 else 0.17)], (0.42 * math.cos(a) * 0.8, -0.1, 0.5 + 0.03 * math.sin(a)), (0, PI / 2 - a, 0), n=5, sharp=10)
        shifted(first, place)

    mask("violet_dark", "void", "eye_hollow", Matrix.Translation((0.27, 0.22, 0.1)) @ Matrix.Rotation(0.24, 4, "Y") @ Matrix.Rotation(0.3, 4, "Z"), False)
    mask("marble_white", "gold", "black", Matrix.Translation((-0.2, -0.2, -0.08)) @ Matrix.Rotation(-0.16, 4, "Y") @ Matrix.Rotation(-0.1, 4, "Z"), True)


def kings_seal():
    """The king's stamp, and his crown in wax."""
    wax_edge = [((0.5 + 0.035 * math.sin(a * 5 + 1) + 0.025 * math.sin(a * 8)) * math.cos(a), (0.5 + 0.035 * math.sin(a * 5 + 1) + 0.025 * math.sin(a * 8)) * math.sin(a)) for a in (2 * PI * i / 48 for i in range(48))]
    middle = (-0.1, -0.2, -0.14)
    for x, turn in ((-0.3, 0.3), (0.12, -0.25)):
        c, s = math.cos(turn), math.sin(turn)
        tail = [(-0.12, 0), (0.12, 0), (0.12, -0.72), (0, -0.6), (-0.12, -0.72)]
        plate("navy", [(a * c + b * s, -a * s + b * c) for a, b in tail], 0.03, (x, -0.1, -0.35), bevel=0.006)
        for k in (-1, 1):
            plate("gold", [(a * c + b * s, -a * s + b * c) for a, b in ((k * 0.12 - 0.015, 0), (k * 0.12 + 0.015, 0), (k * 0.12 + 0.015, -0.71), (k * 0.12 - 0.015, -0.71))], 0.04, (x, -0.1, -0.35), bevel=0)
    plate("wine", wax_edge, 0.12, middle, bevel=0.035)
    upright = (PI / 2, 0, 0)
    ring("wine", (middle[0], -0.27, middle[2]), 0.38, 0.035, upright, n=40, sides=8)
    crown_line = [(-0.24, -0.16), (-0.29, 0.13), (-0.14, 0.0), (0, 0.24), (0.14, 0.0), (0.29, 0.13), (0.24, -0.16)]
    plate("gold", crown_line, 0.06, (middle[0], -0.28, middle[2] - 0.02), bevel=0.012)
    for x, z in ((-0.29, 0.15), (0, 0.26), (0.29, 0.15)):
        ball("gold", (middle[0] + x, -0.29, middle[2] - 0.02 + z), 0.04, n=10)
    for x in (-0.13, 0, 0.13):
        ball("sunlight", (middle[0] + x, -0.32, middle[2] - 0.12), (0.03, 0.02, 0.03), n=8)
    # The stamp behind it.
    first = len(parts())
    lathe("gold", [(0.27, 0), (0.28, 0.05), (0.25, 0.1), (0.1, 0.17), (0.065, 0.25)], n=24)
    lathe("wood_dark", [(0.065, 0.24), (0.11, 0.36), (0.1, 0.5), (0.06, 0.6)], n=20)
    ring("gold", (0, 0, 0.6), 0.065, 0.025, n=20, sides=6)
    ball("gold", (0, 0, 0.7), 0.1, n=16)
    shifted(first, Matrix.Translation((0.14, 0.16, 0.18)) @ Matrix.Rotation(0.62, 4, "Y") @ Matrix.Scale(1.12, 4))


# --- the four parts of the antique pistol ----------------------------------------------------------


def pistol_barrel():
    """Eight sides of dark iron with gold let into them, and a pale light in the bore."""
    turn8 = (0, 0, PI / 8)
    lathe("dark_steel", [(0.19, -0.8), (0.19, -0.35), (0.165, -0.33), (0.145, 0.5), (0.145, 0.66)], (0, 0, 0), turn8, n=8, sharp=5)
    lathe("dark_steel", [(0.145, 0.64), (0.2, 0.74), (0.2, 0.86), (0.13, 0.86), (0.12, 0.7)], (0, 0, 0), turn8, n=8, sharp=5)
    lathe("horn_glow", [(0.08, 0.76), (0.0005, 0.765)], n=20)
    ring("gold", (0, 0, 0.86), 0.185, 0.026, turn8, n=8, sides=6)
    for i in range(8):
        a = i * PI / 4
        spike = Vector((math.cos(a), math.sin(a), 0.9)).normalized()
        lathe("gold", [(0.045, 0), (0.0005, 0.2)], (0.185 * math.cos(a), 0.185 * math.sin(a), 0.76), spike.to_track_quat("Z", "Y").to_euler(), n=4, sharp=10)
    for z, r in ((-0.8, 0.2), (-0.34, 0.19), (0.18, 0.163), (0.64, 0.158)):
        lathe("gold", [(r, -0.028), (r + 0.018, 0), (r, 0.028)], (0, 0, z), turn8, n=8, sharp=5)
    for i in range(8):
        a = i * PI / 4
        out = Vector((math.cos(a), math.sin(a), 0))
        spin = (0, 0, a + PI / 2)
        # Long rays in the breech, a vine of lozenges further on.
        plate("gold", [(-0.035, -0.74), (0.035, -0.74), (0.0, -0.42)], 0.02, out * 0.176, spin, 0)
        for z, size in ((-0.2, 0.05), (-0.05, 0.036), (0.07, 0.026), (0.3, 0.036), (0.42, 0.05), (0.54, 0.036)):
            plate("gold", [(-size * 0.55, z), (0, z - size), (size * 0.55, z), (0, z + size)], 0.02, out * mix(0.156, 0.134, (z + 0.35) / 0.9), spin, 0)
    # The rod under the barrel.
    under = Vector((0.24, 0, 0))
    lathe("wood_dark", [(0.036, -0.6), (0.036, 0.62)], under, n=10)
    lathe("gold", [(0.036, 0.6), (0.058, 0.68), (0.058, 0.76), (0.0005, 0.78)], under, n=12)
    for z in (-0.12, 0.42):
        lathe("dead_gold", [(0.06, -0.05), (0.06, 0.05)], under * 0.95 + Vector((0, 0, z)), n=12)
    plate("gold", [(0, 0), (-0.09, 0.02), (0, 0.13)], 0.04, (-0.18, 0, 0.72))
    shifted(0, Matrix.Rotation(PI / 4, 4, "Y") @ Matrix.Rotation(-0.35, 4, "Z"))


def pistol_lock():
    """The lock: a sun on its plate, a flint in the jaws of the cock, and a pan of pale powder."""
    shell = [(-0.78, 0.02), (-0.62, -0.14), (-0.2, -0.24), (0.3, -0.24), (0.66, -0.16), (0.78, 0.0), (0.68, 0.12), (0.2, 0.16), (-0.4, 0.16), (-0.66, 0.12)]
    down = lambda points, size=1.0: [(x * size, z * size - 0.32) for x, z in points]
    plate("gold", [(x * 1.05, z * 1.13 - 0.316) for x, z in shell], 0.1, bevel=0.015)
    plate("black_steel", down(shell), 0.16, bevel=0.02)
    for k in (-1, 1):
        plate("gold", moved(LILY + [(-x, z) for x, z in reversed(LILY[1:-1])], 0.02 + k * 0.32, -0.36, -k * PI / 2, 0.17), 0.03, (0, -0.085, 0), bevel=0.004)
    # The sun.
    plate("gold", [(x * 1.0 + 0.0, z - 0.35) for x, z in star(12, 0.19, 0.11)], 0.05, (0.02, -0.09, 0), bevel=0.008)
    ball("sunlight", (0.02, -0.12, -0.35), (0.075, 0.045, 0.075), n=14)
    for x in (-0.6, 0.6):
        lathe("steel", [(0.05, 0), (0.045, 0.03), (0.0005, 0.035)], (x, -0.08, -0.33), (PI / 2, 0, 0), n=12)
        box("black", (x, -0.115, -0.33), (0.07, 0.01, 0.014), (0, 0.5, 0), 0)
    # The cock: a swan's neck with two jaws.
    horn("steel", lambda t: (-0.33 - 0.17 * math.sin(PI * min(1, t * 1.15)) + 0.12 * t ** 3, -0.14, -0.32 + 0.72 * t), lambda t: 0.1 - 0.035 * t, 14, 18)
    lathe("gold", [(0.1, 0), (0.09, 0.05), (0.0005, 0.07)], (-0.33, -0.17, -0.3), (PI / 2, 0, 0), n=16)
    for z, tall in ((0.34, 0.07), (0.54, 0.07)):
        box("steel", (-0.12, -0.14, z), (0.36, 0.2, tall), (0, 0.12, 0), 0.02)
    plate("light", [(-0.22, 0.38), (0.06, 0.37), (0.17, 0.43), (0.05, 0.5), (-0.22, 0.5)], 0.17, (0, -0.14, 0), bevel=0.015)
    tube("gold", (-0.19, -0.14, 0.5), (-0.19, -0.14, 0.7), 0.035, 0.035, 10)
    ring("gold", (-0.19, -0.14, 0.76), 0.055, 0.024, (PI / 2, 0, 0), n=16, sides=6)
    # The steel that the flint strikes, over the pan.
    plate("steel", [(0.3, -0.1), (0.42, -0.1), (0.44, 0.1), (0.4, 0.34), (0.3, 0.52), (0.24, 0.5), (0.31, 0.3), (0.33, 0.1)], 0.2, (0, -0.13, 0), bevel=0.015)
    plate("steel", [(0.14, -0.1), (0.62, -0.1), (0.7, -0.03), (0.6, -0.02), (0.14, -0.04)], 0.22, (0, -0.13, 0), bevel=0.012)
    lathe("gold", [(0.13, -0.1), (0.09, -0.17), (0.0005, -0.19)], (0.14, -0.15, -0.0), scale=(1.2, 0.9, 1), n=16)
    ball("horn_glow", (0.13, -0.17, -0.08), (0.13, 0.09, 0.06), n=14)
    for x, z, size in ((0.17, 0.2, 0.12), (0.1, 0.62, 0.075), (0.2, 0.02, 0.06)):
        plate("horn_glow", star(4, size, size * 0.27), 0.02, (x, -0.26, z), bevel=0)


def pistol_grip():
    """Dark wood and gold wire, and a knight's helmet that ends it."""

    def line(t):
        a = 1.3 * t
        return -0.72 + 0.86 * math.sin(a), 0, -0.6 + 0.92 * (1 - math.cos(a))

    thick = lambda t: 0.155 + 0.03 * math.sin(PI * t) - 0.035 * t
    wood = horn("wood_dark", line, thick, 24, 40)
    faded(wood, "wood", lambda p: 0.45 + 0.4 * math.sin(p.x * 21 - p.z * 14))
    for t, r in ((0.0, 0.03), (0.09, 0.008), (0.5, 0.0), (0.54, 0.0), (0.84, 0.0), (0.88, 0.0), (0.98, 0.022)):
        way = Vector(line(t + 0.01)) - Vector(line(t - 0.01))
        ring("gold", line(t), thick(t) + 0.002, 0.01 + r, way.to_track_quat("Z", "Y").to_euler(), n=28, sides=7)
    lathe("dark_steel", [(0.13, 0), (0.13, 0.12), (0.09, 0.13)], (-0.72, 0, -0.6), (0, -PI / 2, 0), n=8, sharp=5)
    # Rays let into the side, and the trigger in its guard.
    for a in range(12):
        turn = 2 * PI * a / 12
        plate("gold", [(0.06 * math.cos(turn - 0.16), 0.06 * math.sin(turn - 0.16)), (0.125 * math.cos(turn), 0.125 * math.sin(turn)), (0.06 * math.cos(turn + 0.16), 0.06 * math.sin(turn + 0.16))], 0.03, Vector(line(0.3)) + Vector((0, -0.185, 0)), bevel=0)
    ball("sunlight", Vector(line(0.3)) + Vector((0, -0.19, 0)), (0.045, 0.03, 0.045), n=12)
    first = len(parts())
    helmet("steel", "gold", "light", WINE)
    shifted(first, Matrix.Translation(Vector(line(1.0))) @ Matrix.Rotation(0.2, 4, "Y") @ Matrix.Rotation(0.4, 4, "Z") @ Matrix.Scale(0.98, 4) @ Matrix.Translation((0, 0, -1.19)))
    # Lilies of gold let into the wood between the wires.
    middle, ahead = Vector(line(0.69)), Vector(line(0.7))
    lies = math.atan2(-(ahead - middle).x, (ahead - middle).z)
    plate("gold", moved(LILY + [(-x, z) for x, z in reversed(LILY[1:-1])], 0, 0, lies, 0.13), 0.03, middle + Vector((0.04, -0.17, -0.02)), (0, 0, 0.2), 0.004)
    guard = [Vector((-0.52 + 0.6 * t, 0, mix(-0.7, -0.2, t ** 2) - 0.4 * math.sin(PI * t) ** 0.8)) for t in (i / 18 for i in range(19))]
    for a, b in zip(guard, guard[1:]):
        tube("gold", a, b, 0.03, 0.03, 7)
    tube("steel", (-0.2, 0, -0.66), (-0.16, 0, -0.84), 0.036, 0.024, 8)


def pistol_powder():
    """A powder horn whose load shines through its iron lattice."""

    def line(t):
        a = 2.95 + 2.75 * t
        r = 0.6 - 0.02 * t
        return r * math.cos(a), 0, r * math.sin(a) * 0.92 + 0.2

    thick = lambda t: 0.235 * (1 - t) ** 0.72 + 0.045
    glow_ = horn("horn_glow", line, thick, 24, 34)
    faded(glow_, "fire_core", lambda p: (p.x - 0.1) * 1.2)

    def band(t, wide, colour="dark_steel", lift=0.012):
        horn(colour, lambda s: line(t + (s - 0.5) * wide), lambda s: thick(t + (s - 0.5) * wide) + lift, 24, 3)

    # Iron bands and two iron spirals that cross each other.
    for t in (0.2, 0.44, 0.66, 0.84):
        band(t, 0.035)
    for k in (-1, 1):
        for begin in (0, 2 * PI / 3, 4 * PI / 3):
            spots = []
            for i in range(49):
                t = mix(0.06, 0.88, i / 48)
                here, way = Vector(line(t)), (Vector(line(t + 0.01)) - Vector(line(t - 0.01))).normalized()
                aside = way.cross(Vector((0, 1, 0))).normalized()
                a = begin + k * t * 6
                spots.append(here + (aside * math.cos(a) + aside.cross(way) * math.sin(a)) * (thick(t) + 0.004))
            for a, b in zip(spots, spots[1:]):
                tube("dark_steel", a, b, 0.02, 0.02, 5)
    band(0.03, 0.09, "gold", 0.028)
    band(0.92, 0.1, "gold", 0.018)
    # The cap with a sun, and the spout.
    start_, way = Vector(line(0)), (Vector(line(0)) - Vector(line(0.02))).normalized()
    spin = way.to_track_quat("Z", "Y").to_euler()
    lathe("gold", [(0.305, -0.03), (0.31, 0.02), (0.25, 0.07), (0.1, 0.1), (0.05, 0.16), (0.0005, 0.18)], start_, spin, n=28)
    end, way = Vector(line(1.0)), (Vector(line(1.0)) - Vector(line(0.98))).normalized()
    lathe("gold", [(0.06, -0.06), (0.05, 0.08), (0.08, 0.14), (0.06, 0.15)], end, way.to_track_quat("Z", "Y").to_euler(), n=16)
    for reach, x, size in ((0.26, 0.0, 0.13), (0.4, -0.13, 0.07), (0.38, 0.12, 0.055)):
        spot = end + way * reach
        plate("fire_core", star(4, size, size * 0.27), 0.02, (spot.x + x, -0.1, spot.z), bevel=0)
    # The strap.
    hooks = [Vector(line(0.2)) + Vector((0.02, 0, 0.0)), Vector(line(0.84))]
    strap = [hooks[0].lerp(hooks[1], t) + Vector((0, 0.12, 0.62 * math.sin(PI * t) ** 0.7)) for t in (i / 20 for i in range(21))]
    for a, b in zip(strap, strap[1:]):
        tube("leather", a, b, 0.026, 0.026, 7)


# --- the looks of the knight -----------------------------------------------------------------------


def helmet(steel, trim, light, dye):
    """The knight's own helmet, finer than in the game. The numbers are those of characters/knight.py."""
    lathe("dark_steel", [(0.13, 1.17), (0.15, 1.25)], n=20)
    lathe(steel, [(0.2, 1.22), (0.208, 1.33), (0.212, 1.46), (0.2, 1.57), (0.15, 1.69), (0.07, 1.78), (0.0005, 1.82)], scale=(1, 1.06, 1), n=36, sharp=50)
    ring(trim, (0, 0, 1.225), 0.2, 0.02, scale=(1, 1.06, 1), n=32, sides=6)

    def front(grow, low, high, wide, beak=0.0):
        def shape(u, v):
            a = (u - 0.5) * 2 * wide
            r = grow + beak * max(0, math.cos(a)) ** 5 * (1 - abs(2 * v - 1) * 0.7)
            return r * math.sin(a), -r * 1.06 * math.cos(a), mix(low, high, v)

        return shape

    sheet(steel, front(0.225, 1.235, 1.435, 1.25, 0.075), 28, 8, 0.016)
    sheet(steel, front(0.23, 1.515, 1.57, 1.25, 0.03), 24, 2, 0.016)
    sheet("black", front(0.216, 1.42, 1.53, 1.15), 20, 1, 0.006)
    sheet(trim, front(0.243, 1.505, 1.53, 1.3, 0.03), 24, 1, 0.012)
    box(trim, (0, -0.213, 1.61), (0.03, 0.024, 0.19), (-0.4, 0, 0), 0.006)
    for k in (-1, 1):
        def eye(u, v, k=k):
            a = k * mix(0.13, 0.62, u)
            z = 1.475 + (v - 0.5) * 0.044 * (1 - 0.45 * u) + 0.014 * u
            return 0.226 * math.sin(a), -0.24 * math.cos(a), z

        sheet(light, eye, 8, 1, 0.008)
        lathe(trim, [(0.045, 0), (0.038, 0.022), (0.0005, 0.032)], (k * 0.215, -0.01, 1.47), (0, k * PI / 2, 0), n=16)
        for i in range(3):
            for j in range(2):
                a = k * (0.34 + 0.17 * i)
                r = 0.236 + 0.075 * math.cos(a) ** 5 * 0.75
                ball("black", (r * math.sin(a), -r * 1.06 * math.cos(a), 1.3 + 0.055 * j), 0.0125, n=8)
    lathe(trim, [(0.034, 0), (0.026, 0.05)], (0, 0.01, 1.79), n=14)
    if dye:
        # Locks of horsehair that fall back and to his side.
        for i in range(9):
            a = 2 * PI * i / 9
            out = Vector((math.cos(a), 0.4 * math.sin(a), 0.7 * math.sin(a))) * (0.045 if i else 0)
            lock = lambda t, out=out: Vector((0.30 * t, 0.03 + 0.24 * t, 1.83 + 0.17 * math.sin(t * 2.7) - 0.40 * t * t)) + out * math.sin(PI * min(1, t + 0.15))
            hair = horn("wine", lock, lambda t: 0.05 * math.sin(PI * min(1, t * 0.9 + 0.12)) ** 0.8, 8, 20)
            if dye is not WINE:
                dyed(hair, lambda p, i=i: dye(i * 0.7, min(1, math.hypot(p.x, p.y) / 0.38)))


def rolled(a, down):
    """A steady number between 0 and 1 for a place on the cape."""
    return min(1, max(0, 0.5 + 0.8 * noise.noise(Vector((a, down, 0.0)))))


class Cape:
    """The cape around his shoulders. A place on it is (along the hem, down), both from 0 to 1."""

    WIDE = 0.62  # How much of the front it leaves open, in radians to each side.

    def at(self, u, v, out=0.0):
        a = mix(-PI / 2 + self.WIDE, 3 * PI / 2 - self.WIDE, u)
        r = 0.17 + 0.27 * math.sin(min(1, v * 2.6) * PI / 2) + 0.13 * v * v + out
        r += 0.026 * math.cos(a * 9) * min(1, v * 1.6)
        z = 1.2 - 0.10 * min(1, v * 2.6) - 0.55 * max(0, v - 0.18)
        return Vector((r * math.cos(a), r * math.sin(a) * 0.82, z + out * 0.4))

    def sew(self, trim, dye):
        cloak = sheet("wine", lambda u, v: self.at(u, v), 220, 70, 0.018)
        dyed(cloak, lambda p: dye(math.atan2(p.y / 0.82, p.x), min(1, max(0, (1.2 - p.z) / 0.55))))
        for line in ([(0, i / 14) for i in range(15)], [(1, i / 14) for i in range(15)], [(i / 72, 1) for i in range(73)]):
            for a, b in zip(line, line[1:]):
                tube(trim, self.at(*a), self.at(*b), 0.014, 0.014, 6)

    def seams(self, colour, begins, seed, thick, inner=None):
        """Cracks that wander up from the hem and fork."""
        chance = random.Random(seed)
        open_ = [(u, 1.0, steps, thick) for u, steps in begins]
        while open_:
            u, v, steps, r = open_.pop()
            side = chance.choice((-1, 1))
            for i in range(steps):
                side = -side
                u2, v2 = min(0.99, max(0.01, u + side * chance.uniform(0.006, 0.026))), v - chance.uniform(0.05, 0.1)
                if v2 < 0.1:
                    break
                r2 = r * 0.84
                tube(colour, self.at(u, v, 0.004), self.at(u2, v2, 0.004), r, r2, 5)
                if inner:
                    tube(inner, self.at(u, v, 0.004 + r * 0.6), self.at(u2, v2, 0.004 + r2 * 0.6), r * 0.5, r2 * 0.5, 5)
                if steps > 3 and i % 2 == 1:
                    open_.append((u2, v2, steps // 2, r2 * 0.7))
                u, v, r = u2, v2, r2


def dyed(part, colour_at):
    colours = part.data.color_attributes["Color"].data
    for vertex in part.data.vertices:
        colours[vertex.index].color = (*colour_at(vertex.co), 1)
    return part


def WINE(_a, _down):
    return PALETTE["wine"][1]


def bust(steel, trim, tabard, dye):
    """The knight down to his chest. dye(angle, down) is the colour of his cape and his plume.
    The colours are those of game/characters/knight_look.gdshader, which dresses him in the game."""
    lathe(steel, [(0.25, 0.66), (0.275, 0.9), (0.285, 1.02), (0.24, 1.12), (0.12, 1.19)], scale=(1, 0.8, 1), n=32)

    def front(u, v):
        x, z = (u - 0.5) * 0.3, 1.11 - 0.45 * v
        return x, -math.sqrt(0.27 ** 2 - x * x) * 0.88 - 0.012, z

    sheet(tabard, front, 10, 6, 0.014)
    lathe(trim, [(0.05, 0), (0.045, 0.02), (0.0005, 0.028)], (0, -0.262, 0.9), (PI / 2, 0, 0), n=20)
    plate(trim, star(8, 0.12, 0.055), 0.014, (0, -0.262, 0.9), bevel=0.003)
    helmet(steel, trim, "light", dye)
    cape = Cape()
    cape.sew(trim, dye)
    dyed(ring("wine", (0, 0.02, 1.185), 0.165, 0.055, scale=(1, 0.95, 0.9), n=28, sides=8), lambda p: dye(math.atan2(p.y, p.x), 0.05))
    for u in (0, 1):
        lathe(trim, [(0.05, 0), (0.042, 0.022), (0.0005, 0.035)], cape.at(u, 0.24) + Vector((0, -0.02, 0)), (PI / 2, 0, 0), n=16)
    return cape


def seen():
    """He looks a little past us, and stands in the middle of the card."""
    shifted(0, Matrix.Rotation(0.42, 4, "Z") @ Matrix.Translation((0, 0, -1.25)))


def candle_at(x, y, floor, tall, wide=0.055):
    lathe("warm_wax", [(wide * 1.7, floor), (wide * 1.35, floor + 0.03), (wide, floor + 0.05), (wide * 0.95, floor + tall), (wide * 0.4, floor + tall - 0.012)], (x, y, 0), n=14)
    flame((x, y, floor + tall - 0.02), 0.52, "sunlight")


def look_usual():
    """The knight as everybody knows him."""
    bust("steel", "gold", "navy", WINE)
    seen()


def look_ember():
    """Charred cloth that still glows in its cracks, and dark steel."""
    def dye(a, down):
        burnt = 0.6 + 0.9 * rolled(a * 5, down * 5)
        coal = tuple(c * burnt for c in (0.045, 0.036, 0.038))
        return through([(0, coal), (0.70 + 0.14 * rolled(a * 4, 3), coal), (1.0, (0.80, 0.30, 0.05))], down)

    cape = bust("ember_steel", "gold", "ember_tabard", dye)
    cape.seams("fire_edge", [(0.05, 7), (0.17, 6), (0.27, 5), (0.96, 7), (0.85, 6), (0.75, 5)], 4, 0.0145, "fire_core")
    seen()
    for x, z, size in ((-0.5, 0.2, 0.05), (0.47, 0.3, 0.06), (-0.36, 0.44, 0.035), (0.56, 0.05, 0.035), (-0.58, -0.06, 0.03), (0.34, 0.5, 0.03)):
        plate("fire_core", star(4, size, size * 0.45), 0.02, (x, -0.2, z), bevel=0)


def look_frost():
    """Bright cold steel, and window frost that has grown up a deep blue cape."""
    def dye(a, down):
        grown = down + 0.42 * (rolled(a * 7, down * 2) - 0.5) + 0.1 * (rolled(a * 26, down * 9) - 0.5)
        return through([(0.2, (0.020, 0.065, 0.20)), (0.52, (0.05, 0.19, 0.42)), (0.66, (0.42, 0.66, 0.84)), (1.0, (0.70, 0.88, 0.98))], max(0.2, grown))

    cape = bust("frost_steel", "frost_trim", "navy", dye)
    for i in range(30):
        u = (i + 0.5) / 30
        long = (0.13, 0.07, 0.10, 0.05)[i % 4]
        lathe("ice_pale", [(0.018, 0.01), (0.0005, -long)], cape.at(u, 1.0), n=6)
    seen()
    for x, z, size in ((-0.5, 0.22, 0.09), (0.5, 0.36, 0.075), (-0.34, 0.5, 0.05), (0.58, 0.08, 0.05)):
        for i in range(3):
            a = i * PI / 3
            tube("ice_pale", (x - size * math.cos(a), -0.2, z - size * math.sin(a)), (x + size * math.cos(a), -0.2, z + size * math.sin(a)), 0.011, 0.011, 5)


def look_ink():
    """Pages of old writing for a cape, and ink that runs down over them."""
    def dye(a, down):
        column = a * 3.6 + 0.3
        index = math.floor(column)
        aside = abs(column - index - 0.5) * 2
        long = 0.42 + 0.5 * ((index * 37 + 11) % 17) / 17
        wide = 0.95 - 0.55 * ease((down - 0.18) / 0.3)
        if down < 0.24 or (aside < wide and down < long + 0.05 * (1 - aside * 3)):
            return (0.013, 0.014, 0.036)
        page = 0.75 + 0.35 * rolled(a * 4, down * 4)
        if (down * 15) % 1 < 0.36 and rolled(a * 21, math.floor(down * 15) * 3.7) > 0.42:
            page *= 0.28
        return tuple(c * page for c in (0.66, 0.53, 0.33))

    cape = bust("ink_steel", "dead_gold", "ink", dye)
    for u, long in ((0.03, 0.10), (0.14, 0.17), (0.22, 0.08), (0.97, 0.16), (0.90, 0.09), (0.81, 0.13)):
        place = cape.at(u, 1.0)
        lathe("ink_steel", [(0.020, 0.03), (0.014, -long * 0.5), (0.026, -long * 0.85), (0.0005, -long)], place, n=10)
    seen()


def look_marble():
    """A statue that has stepped off its tomb: white stone, broken once and joined again with gold."""
    def dye(a, down):
        run = noise.noise(Vector((a * 1.9 + down * 2.2, down * 1.3 - a * 0.5, 4.0))) + 0.25 * noise.noise(Vector((a * 7, down * 7, 1.0)))
        vein = max(0.0, 1 - abs(run) / 0.10)
        return tuple(mix(c, w, 0.7 * vein) for c, w in zip((0.60, 0.57, 0.53), (0.20, 0.20, 0.24)))

    cape = bust("marble_steel", "gold", "slate", dye)
    cape.seams("gold", [(0.04, 6), (0.16, 9), (0.97, 8), (0.86, 6)], 11, 0.0125)

    def vein(spots):
        points = []
        for a, z in spots:
            r = through([(1.2, 0.2), (1.46, 0.216), (1.57, 0.204), (1.69, 0.154), (1.78, 0.074)], z) + 0.001
            points.append(Vector((r * math.sin(a), -r * 1.06 * math.cos(a), z)))
        for a, b in zip(points, points[1:]):
            tube("gold", a, b, 0.008, 0.006, 5)

    vein([(0.62, 1.575), (0.46, 1.62), (0.56, 1.655), (0.3, 1.71), (0.36, 1.74), (0.0, 1.79)])
    vein([(0.56, 1.655), (0.95, 1.69)])
    seen()


def look_dawn():
    """The sky before the sun: night and stars at the shoulders, the first light at the hem."""
    def dye(a, down):
        sky = down + 0.12 * (rolled(a * 2.5, down * 7) - 0.5)
        return through([(0.12, (0.014, 0.020, 0.095)), (0.42, (0.11, 0.045, 0.24)), (0.68, (0.56, 0.15, 0.25)), (0.92, (0.98, 0.62, 0.28))], max(0.12, sky))

    cape = bust("dawn_steel", "dawn_trim", "dusk", dye)
    chance = random.Random(8)
    for _ in range(46):
        ball("ice_pale", cape.at(chance.random(), chance.uniform(0.12, 0.5), 0.006), chance.uniform(0.006, 0.013), n=6)
    seen()
    # The sun stands straight behind his head for the eye that looks at the card.
    first, middle = len(parts()), Vector()
    ring("gold", middle, 0.44, 0.026, (PI / 2, 0, 0), n=48, sides=7)
    for i in range(16):
        a = PI / 2 + 2 * PI * i / 16
        way = Vector((math.cos(a), math.sin(a)))
        long, half = (0.74, 0.05) if i % 2 == 0 else (0.62, 0.035)
        aside = Vector((-way.y, way.x)) * half
        plate("sunlight" if i % 2 == 0 else "gold", [tuple(way * 0.48 + aside), tuple(way * long), tuple(way * 0.48 - aside)], 0.03, middle, bevel=0)
    facing = VIEW.to_track_quat("Z", "Y").to_matrix().to_4x4() @ Matrix.Rotation(-PI / 2, 4, "X")
    shifted(first, Matrix.Translation(Vector((0, 0, 0.2)) - VIEW * 0.45) @ facing)


def look_candle():
    """Wax has run down over his shoulders, and small flames stand along the hem."""
    def dye(a, down):
        return through([(0, (0.17, 0.10, 0.055)), (0.55, (0.22, 0.13, 0.065)), (1.0, (0.86, 0.50, 0.17))], down)

    cape = bust("candle_steel", "gold", "earth", dye)
    dyed(ring("warm_wax", (0, 0.02, 1.19), 0.17, 0.062, scale=(1, 0.95, 0.9), n=28, sides=8), lambda _p: PALETTE["warm_wax"][1])
    for i in range(26):
        u, long, thick = (i + 0.5) / 26, 0.34 + 0.42 * ((i * 11) % 7) / 7, 0.030 + 0.006 * (i % 3)
        steps = [mix(0.0, long, k / 9) for k in range(10)]
        for a, b in zip(steps, steps[1:]):
            tube("warm_wax", cape.at(u, a), cape.at(u, b), thick, thick, 8)
        ball("warm_wax", cape.at(u, long), thick * 1.35, n=10)
    for i in range(22):
        flame(cape.at((i + 0.5) / 22, 0.98, 0.01) - Vector((0, 0, 0.01)), 0.40 + 0.14 * (i % 3), "sunlight")
    seen()
    for x, y, tall in ((-0.68, 0.0, 0.34), (-0.56, -0.18, 0.16), (0.72, 0.0, 0.46), (0.60, -0.18, 0.22)):
        candle_at(x, y, -0.58, tall)


# --- the lasting candles of the candle maker: carved wax in one forged holder ------------------------

FLOOR = -0.40  # Where the wax begins.


def holder():
    """An iron dish with a gold rim on three clawed feet, a ring to carry it, and wax that ran over the edge."""
    lathe("forged_iron", [(0.22, -0.54), (0.26, -0.52), (0.38, -0.49), (0.46, -0.42), (0.44, -0.41), (0.0005, -0.46)], n=36)
    ring("gold", (0, 0, -0.415), 0.455, 0.026, n=48, sides=7)
    ring("dead_gold", (0, 0, -0.53), 0.25, 0.022, n=28, sides=6)
    for i in range(3):
        a = -PI / 2 + 0.29 + PI / 3 + 2 * PI * i / 3
        way = Vector((math.cos(a), math.sin(a), 0))
        horn("forged_iron", lambda t, way=way: way * (0.24 + 0.18 * t) + Vector((0, 0, -0.52 + 0.03 * math.sin(PI * t) - 0.08 * t * t)), lambda t: 0.045 - 0.012 * t, 10, 10)
        ball("gold", way * 0.42 + Vector((0, -0.01, -0.61)), (0.055, 0.055, 0.045), n=12)
    for i in range(8):
        a = -PI / 2 + 2 * PI * (i + 0.5) / 8
        plate("gold", moved(LILY + [(-x, z) for x, z in reversed(LILY[1:-1])], 0, 0, 0, 0.07), 0.03, (0.425 * math.cos(a), 0.425 * math.sin(a), -0.475), (-0.6, 0, a + PI / 2), 0.004)
    ring("forged_iron", (0.56, 0, -0.44), 0.10, 0.026, (PI / 2, 0, 0), n=20, sides=7)
    lathe("warm_wax", [(0.33, -0.46), (0.30, FLOOR - 0.01), (0.0005, FLOOR + 0.02)], n=28)


def pale_flame(at, size, lean=0.0):
    """A pale gold flame on a black wick. lean blows it to the right."""
    at = Vector(at)
    tube("black", at - Vector((0, 0, 0.05)), at + Vector((0.02 * lean, 0, 0.07 * size)), 0.013, 0.011, 6)
    for colour, share, ahead in (("flame_gold", 1.0, 0.0), ("flame_heart", 0.6, 0.07)):
        line = lambda t, share=share, ahead=ahead: at + Vector((lean * size * share * max(0.0, t) ** 1.5 * 0.5, -ahead * size, size * (0.03 + 0.52 * share * t * (1 - 0.25 * abs(lean) * t))))
        horn(colour, line, lambda t, share=share: 0.125 * size * share * math.sin(PI * min(1, (t + 0.02) ** 0.55)) + 0.001, 16, 16)


def candle_heart():
    """A heart of wax that beats as long as its flame burns."""
    holder()
    lathe("warm_wax", [(0.17, FLOOR - 0.02), (0.11, FLOOR + 0.05), (0.10, FLOOR + 0.16)], n=20)
    first = len(parts())
    for k in (-1, 1):
        sheet("warm_wax", heart_skin(0.0265, 0.21, k), 40, 10, 0.004)
        # Carved lines that follow its edge.
        for size, v in ((0.0272, 0.72),):
            line = [Vector(heart_skin(size, 0.216, k)(i / 40, v)) for i in range(41)]
            for a, b in zip(line, line[1:]):
                tube("gold", a, b, 0.013, 0.013, 6)
    plate("gold", star(8, 0.10, 0.045), 0.03, (0, -0.215, 0.01), bevel=0.005)
    ball("flame_heart", (0, -0.24, 0.01), (0.035, 0.02, 0.035), n=10)
    shifted(first, Matrix.Translation((0, 0, 0.13)))
    # The first wax that ran over its shoulders.
    skin = front_of(parts()[first:first + 1])
    for x, top, long in ((-0.30, 0.38, 0.17), (-0.19, 0.42, 0.27), (-0.09, 0.36, 0.13), (0.10, 0.36, 0.20), (0.21, 0.42, 0.12), (0.31, 0.37, 0.24)):
        spots = [spot for spot in (skin(x, top - long * i / 8) for i in range(9)) if spot]
        horn("wax_pale", lambda t: spots[0].lerp(spots[-1], t) + Vector((0, 0.7 * (spots[len(spots) // 2].y - (spots[0].y + spots[-1].y) / 2) * math.sin(PI * min(1, max(0, t))), 0)), lambda t: 0.020 + 0.010 * t, 10, 10)
        ball("wax_pale", spots[-1], (0.036, 0.034, 0.044), n=12)
    pale_flame((0, 0, 0.30), 0.95)


def candle_blade():
    """A candle for a hilt, and a flame that has been honed to a sword."""
    holder()
    lathe("warm_wax", [(0.17, FLOOR - 0.02), (0.13, FLOOR + 0.04), (0.12, FLOOR + 0.42), (0.05, FLOOR + 0.41)], n=24)
    for i in range(4):
        ring("gold", (0, 0, FLOOR + 0.10 + 0.085 * i), 0.128, 0.015, (0.22, 0, 0), n=24, sides=6)
    first = len(parts())
    for k in (-1, 1):
        horn("gold", lambda t, k=k: (k * 0.36 * t, 0, 0.09 * t * t), lambda t: 0.055 - 0.02 * t, 12, 10)
        ball("gold", (k * 0.375, 0, 0.10), 0.05, n=12)
    ball("gold", (0, 0, 0), (0.12, 0.10, 0.075), n=16)
    ball("ruby", (0, -0.10, 0), (0.04, 0.03, 0.04), n=10)
    shifted(first, Matrix.Translation((0, 0, FLOOR + 0.46)))
    blade("flame_gold", [(0.10, 0.10), (0.155, 0.22), (0.13, 0.66), (0.001, 1.06)], 0.045)
    blade("flame_heart", [(0.045, 0.12), (0.075, 0.24), (0.06, 0.64), (0.001, 0.92)], 0.066)
    # The fire still licks at its edges.
    for k, z, long in ((1, 0.18, 0.26), (-1, 0.30, 0.28), (1, 0.46, 0.24)):
        horn("flame_gold", lambda t, k=k, z=z, long=long: (k * (0.10 + 0.13 * math.sin(PI * t * 0.75)), 0.01, z + long * t), lambda t: 0.042 * math.sin(PI * min(1, (t + 0.03) ** 0.6)) + 0.001, 10, 10)


def candle_breath():
    """A burnt-down stub between two wings of wax, whose flame rises once more."""
    holder()
    lathe("warm_wax", [(0.17, FLOOR - 0.02), (0.135, FLOOR + 0.04), (0.125, FLOOR + 0.30), (0.05, FLOOR + 0.27)], n=24)
    ring("gold", (0, 0, FLOOR + 0.10), 0.135, 0.018, n=28, sides=6)
    for k in (-1, 1):
        for row, (count, reach, y) in enumerate(((6, 0.80, 0.02), (5, 0.52, -0.05), (4, 0.30, -0.10))):
            for i in range(count):
                share = i / (count - 1)
                a = mix(1.36, 0.12, share)
                long = reach * mix(1.0, 0.55, share)
                feather = [(-0.03, 0), (0.035, 0), (0.062, long * 0.7), (0.03, long * 0.95), (0, long), (-0.045, long * 0.8)]
                c, s = math.cos(a - PI / 2), math.sin(a - PI / 2)
                flat = [((x * c - z * s) * k, x * s + z * c) for x, z in feather]
                plate("warm_wax" if (i + row) % 2 else "wax_pale", flat, 0.035, (k * (0.11 + 0.02 * i), y - 0.01 * i, FLOOR + 0.17 - 0.012 * i), (0, 0, k * 0.12), 0.01)
    pale_flame((0, -0.02, FLOOR + 0.32), 1.5)
    for x, z, size in ((-0.13, 0.62, 0.06), (0.13, 0.50, 0.045), (0.03, 0.80, 0.05)):
        plate("flame_heart", star(4, size, size * 0.3), 0.02, (x, -0.1, z), bevel=0)


def candle_purse():
    """A purse carved from wax, full of coins, with a flame where it is tied."""
    holder()
    folds = lambda u, v: 1 + 0.055 * math.cos(u * 2 * PI * 9) * math.sin(PI * min(1, v * 1.05)) ** 0.7
    outline = [(0, 0.14), (0.12, 0.29), (0.38, 0.345), (0.62, 0.25), (0.78, 0.115), (0.86, 0.12), (1, 0.20)]

    def purse(u, v):
        r, a = through(outline, v) * folds(u, v), 2 * PI * u
        return r * math.cos(a), r * math.sin(a) * 0.92, FLOOR + 0.0 + 0.72 * v

    sheet("warm_wax", purse, 72, 24, 0.02)
    ring("gold", (0, 0, FLOOR + 0.585), 0.12, 0.030, n=24, sides=7)
    for k, long in ((1, 0.20), (-1, 0.15)):
        horn("gold", lambda t, k=k, long=long: (k * 0.05 + k * 0.10 * t, -0.13 - 0.14 * math.sin(t * PI / 2), FLOOR + 0.58 - long * t), lambda t: 0.016, 7, 8)
        ball("gold", (k * 0.15, -0.28, FLOOR + 0.56 - long), 0.034, n=10)
    # A coin pressed into the wax, others on the dish.
    lathe("gold", [(0.135, -0.02), (0.135, 0.02), (0.11, 0.022), (0.105, 0.012), (0.0005, 0.012)], (0, -0.325, FLOOR + 0.25), (PI / 2, 0, 0), n=30)
    plate("gold", star(8, 0.085, 0.04), 0.02, (0, -0.345, FLOOR + 0.25), bevel=0.003)
    for x, y, z, tx, ty in ((-0.34, -0.30, -0.36, 0.25, -0.2), (-0.22, -0.40, -0.37, 0.1, 0.15), (0.33, -0.30, -0.37, 0.15, 0.2), (0.24, -0.38, -0.33, 0.35, 0.1), (0.45, -0.16, -0.32, 0.5, 0.6), (-0.46, -0.12, -0.33, 0.4, -0.5)):
        coin((x, y, z), (tx, ty, 0), 0.115)
    lathe("warm_wax", [(0.17, FLOOR + 0.66), (0.09, FLOOR + 0.72), (0.05, FLOOR + 0.75)], n=16)
    pale_flame((0, 0, FLOOR + 0.76), 1.05)


def candle_sun():
    """A sun of wax. The flames have come round a part of it, and the rest still waits."""
    holder()
    lathe("warm_wax", [(0.18, FLOOR - 0.02), (0.12, FLOOR + 0.05), (0.10, FLOOR + 0.34)], n=20)
    upright, middle = (PI / 2, 0, 0), Vector((0, 0, 0.17))
    lathe("warm_wax", [(0.27, -0.09), (0.31, -0.03), (0.31, 0.03), (0.27, 0.09), (0.2, 0.115), (0.0005, 0.13)], middle, upright, n=44)
    ring("gold", middle + Vector((0, -0.095, 0)), 0.262, 0.017, upright, n=44, sides=6)
    # A calm face, as on an old church clock.
    ahead = middle + Vector((0, -0.125, 0))
    for k in (-1, 1):
        lid = [ahead + Vector((k * 0.09 + 0.05 * math.cos(a), 0, 0.045 + 0.028 * math.sin(a))) for a in (PI + PI * i / 8 for i in range(9))]
        for a, b in zip(lid, lid[1:]):
            tube("wood_dark", a, b, 0.0095, 0.0095, 5)
        ball("warm_wax", ahead + Vector((k * 0.115, 0.0, -0.05)), (0.045, 0.02, 0.035), n=10)
    horn("warm_wax", lambda t: ahead + Vector((0, -0.028 * t, 0.075 - 0.13 * t)), lambda t: 0.017 + 0.012 * t, 9, 8)
    smile = [ahead + Vector((0.055 * math.cos(a), 0, -0.088 + 0.010 * math.sin(a))) for a in (PI + PI * i / 8 for i in range(9))]
    for a, b in zip(smile, smile[1:]):
        tube("wood_dark", a, b, 0.0095, 0.0095, 5)
    for i in range(12):
        a = PI / 2 + 2 * PI * i / 12
        way, turn = Vector((math.cos(a), 0, math.sin(a))), (0, PI / 2 - a, 0)
        burns = i in (0, 1, 2, 10, 11)
        if burns:
            for colour, share, near in (("flame_gold", 1.0, 0.0), ("flame_heart", 0.6, 0.07)):
                aside = Vector((-way.z, 0, way.x))
                long = (0.40 if i % 2 == 0 else 0.31) * share
                horn(colour, lambda t, way=way, aside=aside, long=long, near=near: middle + way * (0.33 + long * t) + aside * 0.05 * math.sin(t * 5) * t - Vector((0, near, 0)), lambda t, share=share: 0.072 * share * math.sin(PI * min(1, (t + 0.03) ** 0.6)) + 0.001, 12, 12)
        elif i != 6:
            long = 0.21 if i % 2 == 0 else 0.15
            lathe("warm_wax", [(0.062, 0), (0.05, long * 0.4), (0.0005, long)], middle + way * 0.29, turn, (1, 0.7, 1), n=8, sharp=20)


def candle_wind():
    """A twisted candle in a wind that only it can feel."""
    holder()
    tall = 0.62
    lathe("warm_wax", [(0.17, FLOOR - 0.02), (0.13, FLOOR + 0.05)], n=20)
    middle = lambda t: Vector((0.10 * t * t, 0, FLOOR + tall * t))

    def twisted(u, v):
        a = 2 * PI * u
        r = (0.125 - 0.02 * v) * (1.08 + 0.22 * math.cos(3 * a - v * 11))
        return tuple(middle(v) + Vector((r * math.cos(a), r * math.sin(a), 0)))

    candle = sheet("warm_wax", twisted, 60, 60, 0.004)
    faded(candle, "wood", lambda p: 0.75 - 6.5 * (math.hypot(p.x - 0.10 * ((p.z - FLOOR) / tall) ** 2, p.y) / (0.125 - 0.02 * (p.z - FLOOR) / tall) - 0.80))
    lathe("warm_wax", [(0.115, -0.02), (0.10, 0.02), (0.0005, 0.03)], middle(1.0), n=20)
    ring("gold", middle(0.06), 0.15, 0.022, n=28, sides=6)
    pale_flame(middle(1.0) + Vector((0, 0, 0.05)), 1.35, 1.25)
    # Two breaths of light around it, each ending in a curl.
    for z, long, y in ((0.30, 0.34, 0.16), (-0.10, 0.60, -0.24)):
        def gust(t, z=z, long=long, y=y):
            if t < 0.6:
                s = t / 0.6
                return Vector((-0.52 + (long + 0.24) * s, y, z + 0.05 * math.sin(s * PI)))
            s = (t - 0.6) / 0.4
            r = 0.10 * (1 - 0.6 * s)
            return Vector((-0.28 + long + r * math.sin(s * 5.2), y, z + 0.10 - r * math.cos(s * 5.2)))

        horn("flame_gold", gust, lambda t: 0.026 * math.sin(PI * min(1, t * 0.9 + 0.06)) ** 0.6 + 0.002, 8, 36)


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
    (ice_wave, COLD), (flame_wave, WARM), (spear, COLD), (hammer, WARM), (daggers, COLD), (whip, COLD), (antique_pistol, COLD),
    (fading_cathedral, WARM), (frozen_ramparts, COLD), (sunken_library, WARM), (broken_palace, VIOLET),
    *((boon(move, element), halo) for move in (finisher, dash, throw, special) for element, halo in (("fire", WARM), ("ice", COLD), ("spark", VIOLET))),
    (ember_heart, WARM), (still_snow, COLD), (shadow_step, VIOLET), (crown_light, WARM),
    (scribe_quill, JADE), (cracked_crown, WARM), (golem_heart, WARM), (wolf_fang, COLD), (twin_shadow, VIOLET), (kings_seal, WARM),
    (pistol_barrel, WARM), (pistol_lock, WARM), (pistol_grip, WARM), (pistol_powder, WARM),
    (look_usual, WARM), (look_ember, WARM), (look_frost, COLD), (look_ink, VIOLET), (look_marble, VIOLET), (look_dawn, WARM), (look_candle, WARM),
    *((make, WARM) for make in (candle_heart, candle_blade, candle_breath, candle_purse, candle_sun, candle_wind)),
):
    if ONLY and make.__name__ not in ONLY:
        continue
    start()
    make()
    draw(make.__name__, halo, FROM_ABOVE if make is trap_master else VIEW)
