"""Things in the way. Each fills exactly the space that its collision shape blocks."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from masonry import *  # noqa: E402,F403

chance = random.Random(4)


def around(r, n, z, turn=0.0):
    return [(r * math.cos(turn + 2 * PI * i / n), r * math.sin(turn + 2 * PI * i / n), z) for i in range(n)]


def broken_pillar():
    """The foot of a cathedral pillar whose upper half fell long ago."""
    trim = Stones("stone_pale", 21)
    turn = PI / 8
    trim.solid(around(0.84, 8, 0, turn), around(0.80, 8, 0.2, turn), 1.0)
    trim.solid(around(0.74, 8, 0.2, turn), around(0.62, 8, 0.36, turn), 1.15)
    trim.build()
    lathe("stone", [(0.46, 0.3), (0.46, 1.36), (0.0005, 1.42)], n=12)
    for i in range(8):
        a = i * PI / 4
        top = chance.uniform(1.18, 1.6)
        x, y = 0.47 * math.cos(a), 0.47 * math.sin(a)
        lathe("stone_pale" if i % 2 else "stone", [(0.17, 0.34), (0.14, 0.42), (0.14, top - 0.08), (0.05, top)], (x, y, 0), n=8)
    ring("stone_pale", (0, 0, 0.98), 0.56, 0.055, n=16, sides=4)
    core = Stones("stone", 22)
    for i in range(5):
        a = i * 1.3
        r, h = 0.2, chance.uniform(1.45, 1.66)
        core.solid(around(0.17, 5, 1.3, a), around(0.1, 5, h, a), 1.2)
        for j in range(-10, 0):
            x, y, z = core.verts[j]
            core.verts[j] = (x + r * math.cos(a), y + r * math.sin(a), z)
    core.build()


def post():
    """The iron-bound axle that a wheel of fire turns around."""
    trim = Stones("stone_pale", 23)
    turn = PI / 8
    trim.solid(around(0.48, 8, 0, turn), around(0.45, 8, 0.2, turn), 1.0)
    trim.solid(around(0.37, 8, 0.2, turn), around(0.33, 8, 0.95, turn), 0.85)
    trim.solid(around(0.42, 8, 0.95, turn), around(0.4, 8, 1.08, turn), 1.15)
    trim.build()
    for h in (0.42, 0.78):
        ring("dark_steel", (0, 0, h), 0.37, 0.045, n=12, sides=4)
    lathe("dark_steel", [(0.2, 1.06), (0.16, 1.14), (0.05, 1.18), (0.0005, 1.3)], n=8)


def tombs():
    """Two stone coffins, end to end. Knights sleep on their lids."""
    for middle in (-1.26, 1.26):
        trim = Stones("stone_pale", 24)
        stone = Stones("stone", 25)
        stone.block((-0.42, middle - 1.24, 0), (0.42, middle + 1.24, 0.14), 0.95)
        stone.block((-0.36, middle - 1.17, 0.14), (0.36, middle + 1.17, 0.72), 0.8, 0.0)
        trim.block((-0.42, middle - 1.24, 0.72), (0.42, middle + 1.24, 0.86), 0.9, 0.05)
        for k in (-1, 1):
            side_wall = Wall((k * 0.36, middle, 0.17), (0, 1, 0), (k, 0, 0))
            for i in range(4):
                u = (i - 1.5) * 0.56
                arch(trim, side_wall, (u, 0), pointed(0.19, 0.24, 0.24, 3), pointed(0.27, 0.24, 0.31, 3), -0.01, 0.05)
                pane("black", side_wall, shifted(pointed(0.19, 0.24, 0.24, 3), u), 0.0, 0.006)
        end = Wall((0, middle - 1.17, 0.17), (1, 0, 0), (0, -1, 0))
        plate_points = [(-0.05, 0), (0.05, 0), (0.05, 0.24), (0.17, 0.24), (0.17, 0.34), (0.05, 0.34), (0.05, 0.47), (-0.05, 0.47), (-0.05, 0.34), (-0.17, 0.34), (-0.17, 0.24), (-0.05, 0.24)]
        pane("stone_pale", end, plate_points, 0.0, 0.05)
        stone.build()
        trim.build()
        sleeper(middle)


def sleeper(middle):
    z = 0.86
    box("stone_pale", (0, middle + 0.86, z + 0.05), (0.42, 0.3, 0.12), bevel=0.04)
    lathe("stone_pale", [(0.12, 0), (0.125, 0.12), (0.09, 0.22), (0.0005, 0.26)], (0, middle + 0.7, z + 0.13), (-PI / 2, 0, 0), (1, 0.9, 1), n=9)
    ball("stone_pale", (0, middle + 0.38, z + 0.06), (0.24, 0.34, 0.14), n=9)
    ball("stone_pale", (0, middle - 0.35, z + 0.03), (0.2, 0.62, 0.12), n=8)
    box("stone", (0, middle - 0.1, z + 0.185), (0.055, 0.95, 0.025), bevel=0)
    box("stone", (0, middle + 0.22, z + 0.19), (0.26, 0.05, 0.035), bevel=0)
    for k in (-1, 1):
        ball("stone_pale", (k * 0.08, middle - 0.98, z + 0.08), (0.06, 0.09, 0.1), n=6)


for name, build in (("pillar", broken_pillar), ("post", post), ("divider", tombs)):
    start(has_stone=True)
    build()
    finish("dungeon/" + name)
